import os, uuid
from fastapi import FastAPI, Depends, HTTPException
from pydantic import BaseModel, Field
from sqlalchemy import text
from db import get_db, engine

from dotenv import load_dotenv

load_dotenv()
app = FastAPI(title="FraudGuard Demo API")

class TxnIn(BaseModel):
    user_email: str
    account_id: str
    merchant_id: str
    device_id: str
    ip_address: str
    ip_country: str
    geo_country: str
    amount: float
    currency: str = "INR"
    ml_score: float = Field(ge=0.0, le=1.0)
    model_version: str = "fraud_model_v1"

@app.post("/transactions")
def create_transaction(txn: TxnIn, db=Depends(get_db)):
    # resolve user_id from email
    user_id = db.execute(text("SELECT user_id FROM users WHERE email=:e"), {"e": txn.user_email}).scalar()
    if not user_id:
        raise HTTPException(404, "User not found")

    # insert transaction
    res = db.execute(text("""
        INSERT INTO transactions (user_id, account_id, merchant_id, device_id, ip_address, ip_country, geo_country, amount, currency)
        VALUES (:u, :a, :m, :d, :ip, :ipc, :geo, :amt, :cur)
        RETURNING txn_id
    """), dict(u=user_id, a=txn.account_id, m=txn.merchant_id, d=txn.device_id, ip=txn.ip_address,
               ipc=txn.ip_country, geo=txn.geo_country, amt=txn.amount, cur=txn.currency))
    txn_id = res.scalar()
    # store model score
    db.execute(text("""
        INSERT INTO ml_scores (txn_id, model_version, score, top_factors)
        VALUES (:t, :mv, :s, '{}'::jsonb)
    """), dict(t=str(txn_id), mv=txn.model_version, s=txn.ml_score))
    # call risk function
    r = db.execute(text("SELECT * FROM evaluate_risk_and_recommend(:t, :s)"),
                   dict(t=str(txn_id), s=txn.ml_score)).mappings().one()
    db.commit()
    return {"txn_id": str(txn_id), "risk": dict(r)}

class ChatIn(BaseModel):
    transaction_id: str
    audience: str = Field(description="agent|analyst|exec", default="agent")

@app.post("/chatbot")
def chatbot(chat: ChatIn, db=Depends(get_db)):
    r = db.execute(text("""
        SELECT r.*, t.amount, t.currency, u.full_name
        FROM risk_events r
        JOIN transactions t ON t.txn_id=r.txn_id
        LEFT JOIN users u ON u.user_id = t.user_id
        WHERE r.txn_id = :t
    """), {"t": chat.transaction_id}).mappings().first()
    if not r:
        raise HTTPException(404, "No risk info for this transaction")

    summary = f"{r['risk_tier']} risk ({r['confidence']}%). Amount {r['amount']} {r['currency']}. {r['explanation_short']} Recommended: {r['recommended_action']}."
    if chat.audience == "analyst":
        summary += f" Technical: {r['explanation_technical']}"
    if chat.audience == "exec":
        summary = f"Txn flagged {r['risk_tier']} risk; action={r['recommended_action']}; confidence={r['confidence']}%."

    return {
        "transaction_id": chat.transaction_id,
        "message": summary,
        "escalation_required": r["escalation_required"],
        "log_ref": r["log_ref"]
    }

import os
from dotenv import load_dotenv
from sqlalchemy import create_engine, text

load_dotenv()
engine = create_engine(os.getenv("DATABASE_URL"))

def ask(transaction_id: str, audience: str="agent"):
    with engine.begin() as conn:
        r = conn.execute(text("""
            SELECT r.*, t.amount, t.currency, u.full_name
            FROM risk_events r
            JOIN transactions t ON t.txn_id=r.txn_id
            LEFT JOIN users u ON u.user_id = t.user_id
            WHERE r.txn_id = :t
        """), {"t": transaction_id}).mappings().first()
        if not r:
            return "No risk information yet."
        msg = f"[{audience}] Txn {transaction_id}: {r['risk_tier']} risk ({r['confidence']}%). " \
              f"Action: {r['recommended_action']}. {r['explanation_short']}"
        if audience == "analyst":
            msg += f" Technical: {r['explanation_technical']}"
        return msg

if __name__ == "__main__":
    tid = input("Enter transaction_id: ").strip()
    print(ask(tid, "agent"))

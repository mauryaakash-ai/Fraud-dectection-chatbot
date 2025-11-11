from sqlalchemy import text
from .db import SessionLocal

db = SessionLocal()
# grab entities
user = db.execute(text("SELECT user_id FROM users WHERE email='akash@example.com'")).scalar()
acct = db.execute(text("SELECT account_id FROM accounts WHERE user_id=:u"), {"u": user}).scalar()
merch = db.execute(text("SELECT merchant_id FROM merchants WHERE name='ElectroKart'")).scalar()
dev = db.execute(text("SELECT device_id FROM devices LIMIT 1")).scalar()

print("user:", user, "\naccount:", acct, "\nmerchant:", merch, "\ndevice:", dev)
db.close()

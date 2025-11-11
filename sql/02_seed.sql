-- Seed minimal reference data
INSERT INTO users (full_name, email, country, kyc_status)
VALUES
 ('Priyanshi Goyal','priyanshi@example.com','IN','full'),
 ('Vansh Joshi','vansh@example.com','IN','partial'),
 ('Akash Maurya','akash@example.com','IN','partial')
ON CONFLICT DO NOTHING;

INSERT INTO merchants (name, mcc, country)
VALUES
 ('ElectroKart','5732','IN'),
 ('GlobalFashion','5651','US')
ON CONFLICT DO NOTHING;

-- Create one device
INSERT INTO devices (device_fingerprint) VALUES ('fp_abc123') ON CONFLICT DO NOTHING;

-- Create account for Akash
INSERT INTO accounts (user_id, previous_chargebacks, avg_txn_amount)
SELECT u.user_id, 1, 450.00 FROM users u WHERE u.email='akash@example.com'
ON CONFLICT DO NOTHING;

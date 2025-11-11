-- Create database objects for FraudGuard demo
-- Works cleanly on PostgreSQL ≥ 13

CREATE EXTENSION IF NOT EXISTS "uuid-ossp";

-- USERS
CREATE TABLE IF NOT EXISTS users (
  user_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  full_name TEXT NOT NULL,
  email TEXT UNIQUE NOT NULL,
  country CHAR(2),
  kyc_status TEXT CHECK (kyc_status IN ('none','partial','full')) DEFAULT 'none',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- MERCHANTS
CREATE TABLE IF NOT EXISTS merchants (
  merchant_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  name TEXT NOT NULL,
  mcc TEXT,
  country CHAR(2),
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- DEVICES
CREATE TABLE IF NOT EXISTS devices (
  device_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  device_fingerprint TEXT UNIQUE NOT NULL,
  first_seen TIMESTAMPTZ NOT NULL DEFAULT now(),
  last_seen TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- ACCOUNTS
CREATE TABLE IF NOT EXISTS accounts (
  account_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(user_id) ON DELETE CASCADE,
  previous_chargebacks INT NOT NULL DEFAULT 0,
  avg_txn_amount NUMERIC(14,2) NOT NULL DEFAULT 0,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
  -- Removed generated column using now(), we’ll compute age in queries instead
);

-- TRANSACTIONS
CREATE TABLE IF NOT EXISTS transactions (
  txn_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  user_id UUID REFERENCES users(user_id) ON DELETE SET NULL,
  account_id UUID REFERENCES accounts(account_id) ON DELETE SET NULL,
  merchant_id UUID REFERENCES merchants(merchant_id) ON DELETE SET NULL,
  device_id UUID REFERENCES devices(device_id) ON DELETE SET NULL,
  ip_address INET,
  ip_country CHAR(2),
  geo_country CHAR(2),
  amount NUMERIC(14,2) NOT NULL,
  currency CHAR(3) NOT NULL DEFAULT 'INR',
  status TEXT CHECK (status IN ('pending','allowed','blocked','challenged','held')) DEFAULT 'pending',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- MODEL SCORES
CREATE TABLE IF NOT EXISTS ml_scores (
  score_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  txn_id UUID REFERENCES transactions(txn_id) ON DELETE CASCADE,
  model_version TEXT NOT NULL,
  score NUMERIC(5,4) CHECK (score BETWEEN 0 AND 1) NOT NULL,
  top_factors JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- RISK EVENTS
CREATE TABLE IF NOT EXISTS risk_events (
  risk_id UUID PRIMARY KEY DEFAULT uuid_generate_v4(),
  txn_id UUID UNIQUE REFERENCES transactions(txn_id) ON DELETE CASCADE,
  risk_tier TEXT CHECK (risk_tier IN ('Low','Medium','High')) NOT NULL,
  recommended_action TEXT CHECK (recommended_action IN ('allow','challenge_2fa','hold_for_review','block')) NOT NULL,
  explanation_short TEXT NOT NULL,
  explanation_technical JSONB,
  confidence INT CHECK (confidence BETWEEN 0 AND 100) NOT NULL,
  escalation_required BOOLEAN NOT NULL DEFAULT FALSE,
  log_ref TEXT UNIQUE,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- AUDIT LOG
CREATE TABLE IF NOT EXISTS audit_log (
  id BIGSERIAL PRIMARY KEY,
  object_type TEXT,
  object_id UUID,
  action TEXT,
  details JSONB,
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

-- Helpful indexes
CREATE INDEX IF NOT EXISTS idx_txn_user_time ON transactions(user_id, created_at DESC);
CREATE INDEX IF NOT EXISTS idx_txn_ip ON transactions(ip_address);
CREATE INDEX IF NOT EXISTS idx_ml_txn ON ml_scores(txn_id);
CREATE INDEX IF NOT EXISTS idx_risk_tier ON risk_events(risk_tier);

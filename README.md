# Fraud-dectection-chatbot


---

## Folder Layout

```
fraudguard_demo/
│
├── backend/
│   ├── app.py
│   ├── db.py
│   ├── models.py
│   ├── seed.py
│   ├── __init__.py
│   ├── requirements.txt
│   └── .env
│
├── frontend/
│   ├── index.html
│   ├── app.js
│   └── style.css
│
├── sql/
│   ├── 01_schema.sql
│   ├── 02_seed.sql
│   └── 03_ops.sql
│
├── .gitignore
├── LICENSE
└── README.md
```

---



 FraudGuard — AI-Powered Fraud Detection Chatbot

**Author:** Akash Maurya  
**Tech:** Python (FastAPI), PostgreSQL, SQLAlchemy, HTML/JS Frontend  
**Goal:** Demonstration of real-time fraud detection & explanation chatbot

---

## 🚀 Features
- Detects suspicious transactions using rule + ML-score logic  
- Stores users, accounts, merchants, devices, and transactions  
- Chatbot API explains *why* a transaction is risky  
- Frontend form to simulate & test fraud events  
- Clean architecture (FastAPI + PostgreSQL + Vanilla JS)

---

## 🗂️ Project Structure
```

fraudguard_demo/
├── backend/   # FastAPI backend (API + DB models)
├── frontend/  # HTML/JS test interface
├── sql/       # Schema + seed + stored functions
└── README.md

````

---

## ⚙️ Installation (Anaconda / Windows)

### 1️⃣ Database setup
```bash
psql -U postgres -h localhost -c "CREATE DATABASE fraudguard;"
psql -U postgres -h localhost -d fraudguard -f .\sql\01_schema.sql
psql -U postgres -h localhost -d fraudguard -f .\sql\02_seed.sql
psql -U postgres -h localhost -d fraudguard -f .\sql\03_ops.sql
````

### 2️⃣ Configure `.env`

`backend/.env`

```
DATABASE_URL=postgresql://postgres:root%40123@localhost:5432/fraudguard
```

### 3️⃣ Install dependencies & run backend

```bash
cd backend
pip install -r requirements.txt
cd ..
python -m uvicorn backend.app:app --reload --host 0.0.0.0 --port 8000
```

👉 Open: [http://127.0.0.1:8000/docs](http://127.0.0.1:8000/docs)

### 4️⃣ Run frontend

```bash
cd frontend
python -m http.server 8080
```

👉 Open: [http://127.0.0.1:8080](http://127.0.0.1:8080)

---

##  How the Chatbot Checks Fraud

1. **Transaction submitted** → stored in DB.
2. **ML score** (0–1) and transaction info saved.
3. DB logic (`03_ops.sql`) compares:

   * Transaction amount vs. average user spend
   * IP vs. Geo location mismatch
   * Past chargeback history
   * ML risk score
4. Assigns **risk tier** (Low / Medium / High).
5. Chatbot endpoint `/chatbot` reads this info and returns a human-readable summary:

   ```
   “High risk (0.92). Amount ₹12,999 INR 5× above average, IP mismatch (EU vs IN). Action: hold_for_review.”
   ```

---

## 🧾 Example API Request

```bash
POST /transactions
{
  "user_email": "akash@example.com",
  "account_id": "uuid...",
  "merchant_id": "uuid...",
  "device_id": "uuid...",
  "ip_address": "145.23.88.10",
  "ip_country": "EU",
  "geo_country": "IN",
  "amount": 12999,
  "currency": "INR",
  "ml_score": 0.92,
  "model_version": "fraud_model_v2.1"
}
```

**Response**

```json
{
  "transaction_id": "f7b0e6f1-...",
  "risk_tier": "High",
  "recommended_action": "hold_for_review",
  "message": "High risk (92%). Amount ₹12,999 INR above user average ₹2,000. IP mismatch EU vs IN."
}
```

---

## 🧮 Database Tables

| Table          | Description                     |
| -------------- | ------------------------------- |
| `users`        | Registered users                |
| `accounts`     | Links user and avg spend data   |
| `transactions` | Stores all payment events       |
| `ml_scores`    | Model risk score per txn        |
| `risk_events`  | Risk analysis & recommendations |
| `audit_log`    | Change tracking                 |

---

## 🧰 Tech Stack

| Layer    | Tech                    |
| -------- | ----------------------- |
| Backend  | FastAPI + SQLAlchemy    |
| Database | PostgreSQL              |
| Frontend | HTML, JS                |
| ML Score | Simulated numeric field |
| Auth     | None (demo-only)        |

---

## 📄 License

MIT License © 2025 Akash Maurya

````

---

## 🧾 `.gitignore`


```gitignore
# Python
__pycache__/
*.py[cod]
*.pyo
*.pyd
env/
venv/
.venv/
*.egg-info/
dist/
build/

# VSCode
.vscode/

# Windows / Mac junk
Thumbs.db
.DS_Store

# Env + local files
backend/.env
.env

# Databases
*.db
````

---

## ⚖️ `LICENSE` (MIT License)

`C:\Users\Akash\Desktop\chatbot\fraudguard_demo\LICENSE`

```text
MIT License

Copyright (c) 2025 Akash Maurya

Permission is hereby granted, free of charge, to any person obtaining a copy
of this software and associated documentation files (the "Software"), to deal
in the Software without restriction, including without limitation the rights
to use, copy, modify, merge, publish, distribute, sublicense, and/or sell
copies of the Software, and to permit persons to whom the Software is furnished
to do so, subject to the following conditions:

[Standard MIT license text — use full version when pasting]
```

---

## 💻 GitHub Setup

Open Anaconda Prompt or PowerShell:

```bash
cd C:\Users\Akash\Desktop\chatbot\fraudguard_demo

git init
git add .
git commit -m "Initial commit - FraudGuard chatbot demo"
git branch -M main

# Create repo on GitHub first, then link:
git remote add origin https://github.com/<your-username>/fraudguard_demo.git
git push -u origin main
```

---

## 🏷️ Suggested GitHub Settings

**Repo Name:** `fraudguard_demo`
**Description:**

> FastAPI + PostgreSQL chatbot demo for fraud detection and transaction risk analysis.

**Topics/Tags:** `fastapi`, `fraud-detection`, `chatbot`, `postgresql`, `python`, `demo`

---

I can append the exact lines you should add.


from sqlalchemy.orm import Mapped, mapped_column, relationship
from sqlalchemy import String, Numeric, ForeignKey, Text, TIMESTAMP, Boolean
from sqlalchemy.dialects.postgresql import UUID, INET, JSONB
import uuid
from .db import Base

class User(Base):
    __tablename__ = "users"
    user_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    full_name: Mapped[str] = mapped_column(Text)
    email: Mapped[str] = mapped_column(Text, unique=True)
    country: Mapped[str] = mapped_column(String(2))
    kyc_status: Mapped[str] = mapped_column(Text)
    created_at: Mapped[str] = mapped_column(TIMESTAMP)

class Account(Base):
    __tablename__ = "accounts"
    account_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("users.user_id"))
    previous_chargebacks: Mapped[int]
    avg_txn_amount: Mapped[Numeric]

class Device(Base):
    __tablename__ = "devices"
    device_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    device_fingerprint: Mapped[str] = mapped_column(Text)

class Merchant(Base):
    __tablename__ = "merchants"
    merchant_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    name: Mapped[str] = mapped_column(Text)
    mcc: Mapped[str] = mapped_column(Text)
    country: Mapped[str] = mapped_column(String(2))

class Transaction(Base):
    __tablename__ = "transactions"
    txn_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    user_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("users.user_id"))
    account_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("accounts.account_id"))
    merchant_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("merchants.merchant_id"))
    device_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("devices.device_id"))
    ip_address: Mapped[str] = mapped_column(INET)
    ip_country: Mapped[str] = mapped_column(String(2))
    geo_country: Mapped[str] = mapped_column(String(2))
    amount: Mapped[Numeric]
    currency: Mapped[str] = mapped_column(String(3))
    status: Mapped[str] = mapped_column(Text)

class MLScore(Base):
    __tablename__ = "ml_scores"
    score_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), primary_key=True, default=uuid.uuid4)
    txn_id: Mapped[uuid.UUID] = mapped_column(UUID(as_uuid=True), ForeignKey("transactions.txn_id"))
    model_version: Mapped[str] = mapped_column(Text)
    score: Mapped[Numeric]
    top_factors: Mapped[dict] = mapped_column(JSONB)

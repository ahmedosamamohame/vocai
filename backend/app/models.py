import secrets
from datetime import datetime

from sqlalchemy import (
    Boolean,
    Column,
    DateTime,
    ForeignKey,
    Index,
    Integer,
    String,
    Text,
    UniqueConstraint,
)
from sqlalchemy.orm import relationship

from app.database import Base

# حروف وأرقام من غير اللي بتتلخبط (0/O و1/I) عشان العميل يكتب كود المتابعة بسهولة
_CODE_ALPHABET = "ABCDEFGHJKLMNPQRSTUVWXYZ23456789"

ENTITY_TYPES = ("branch", "product", "doctor", "staff", "department", "other")
USER_ROLES = ("owner", "manager")


def new_track_code() -> str:
    return "".join(secrets.choice(_CODE_ALPHABET) for _ in range(8))


def new_entity_code() -> str:
    return secrets.token_urlsafe(6)


class Tenant(Base):
    __tablename__ = "tenants"

    id = Column(Integer, primary_key=True, index=True)
    name = Column(String(200), nullable=False)
    industry = Column(String(200), default="")
    api_key = Column(String(100), unique=True, index=True, nullable=False)
    public_key = Column(String(100), unique=True, index=True, nullable=False)
    categories = Column(Text, default="")
    language = Column(String(10), default="ar")
    telegram_chat_id = Column(String(50), nullable=True)
    is_active = Column(Boolean, default=True, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    feedback = relationship("Feedback", back_populates="tenant")
    users = relationship("User", back_populates="tenant")
    entities = relationship("Entity", back_populates="tenant")


class User(Base):
    __tablename__ = "users"

    id = Column(Integer, primary_key=True, index=True)
    email = Column(String(255), unique=True, index=True, nullable=False)
    password_hash = Column(String(200), nullable=False)
    role = Column(String(20), default="owner", nullable=False)
    tenant_id = Column(Integer, ForeignKey("tenants.id"), index=True, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    tenant = relationship("Tenant", back_populates="users")
    entity_links = relationship("UserEntity", back_populates="user")


class Entity(Base):
    """كيان بيتقيّم: فرع، منتج، دكتور، موظف، قسم. كل كيان له QR ورابط فورم خاص."""

    __tablename__ = "entities"

    id = Column(Integer, primary_key=True, index=True)
    tenant_id = Column(Integer, ForeignKey("tenants.id"), index=True, nullable=False)
    type = Column(String(30), default="branch", nullable=False)
    name = Column(String(200), nullable=False)
    code = Column(String(30), unique=True, index=True, nullable=False, default=new_entity_code)
    is_active = Column(Boolean, default=True, nullable=False)
    created_at = Column(DateTime, default=datetime.utcnow)

    tenant = relationship("Tenant", back_populates="entities")
    user_links = relationship("UserEntity", back_populates="entity")


class UserEntity(Base):
    """ربط مدير الفرع بالكيانات اللي يشوفها."""

    __tablename__ = "user_entities"
    __table_args__ = (UniqueConstraint("user_id", "entity_id", name="uq_user_entity"),)

    id = Column(Integer, primary_key=True, index=True)
    user_id = Column(Integer, ForeignKey("users.id"), index=True, nullable=False)
    entity_id = Column(Integer, ForeignKey("entities.id"), index=True, nullable=False)

    user = relationship("User", back_populates="entity_links")
    entity = relationship("Entity", back_populates="user_links")


class Feedback(Base):
    __tablename__ = "feedback"
    __table_args__ = (
        Index("ix_feedback_tenant_created", "tenant_id", "created_at"),
        Index("ix_feedback_tenant_status", "tenant_id", "status"),
    )

    id = Column(Integer, primary_key=True, index=True)
    tenant_id = Column(Integer, ForeignKey("tenants.id"), index=True, nullable=False)
    text = Column(Text, nullable=False)
    type = Column(String(30), default="complaint")
    channel = Column(String(50), default="api")
    status = Column(String(30), default="new")
    assigned_to = Column(String(100), nullable=True)
    customer_name = Column(String(100), nullable=True)
    customer_phone = Column(String(50), nullable=True)
    product_ref = Column(String(200), nullable=True)
    entity_id = Column(Integer, ForeignKey("entities.id"), index=True, nullable=True)
    rating = Column(Integer, nullable=True)  # نجوم من 1 لـ5
    track_code = Column(String(20), unique=True, index=True, nullable=True, default=new_track_code)
    created_at = Column(DateTime, default=datetime.utcnow)

    tenant = relationship("Tenant", back_populates="feedback")
    analysis = relationship("Analysis", back_populates="feedback", uselist=False)
    entity = relationship("Entity")
    events = relationship(
        "TicketEvent", back_populates="feedback", order_by="TicketEvent.id"
    )


class TicketEvent(Base):
    """سجل التذكرة: تغيير حالة، تعيين، ملاحظة. is_public = العميل يشوفها في صفحة المتابعة."""

    __tablename__ = "ticket_events"

    id = Column(Integer, primary_key=True, index=True)
    feedback_id = Column(Integer, ForeignKey("feedback.id"), index=True, nullable=False)
    kind = Column(String(20), nullable=False)  # status | assign | note
    old_value = Column(String(100), nullable=True)
    new_value = Column(String(100), nullable=True)
    text = Column(Text, nullable=True)
    is_public = Column(Boolean, default=False, nullable=False)
    author = Column(String(100), nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    feedback = relationship("Feedback", back_populates="events")


class Analysis(Base):
    __tablename__ = "analysis"

    id = Column(Integer, primary_key=True, index=True)
    feedback_id = Column(Integer, ForeignKey("feedback.id"), unique=True, nullable=False)
    category = Column(String(100), nullable=True)
    sentiment = Column(String(20), nullable=True)
    sentiment_score = Column(Integer, nullable=True)
    priority = Column(String(20), nullable=True)
    summary = Column(Text, nullable=True)
    suggested_action = Column(Text, nullable=True)
    suggested_reply = Column(Text, nullable=True)
    customer_reply = Column(Text, nullable=True)
    aspects = Column(Text, nullable=True)
    mentioned_brands = Column(Text, nullable=True)
    status = Column(String(20), default="pending")
    error = Column(Text, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)

    feedback = relationship("Feedback", back_populates="analysis")


class Problem(Base):
    __tablename__ = "problems"

    id = Column(Integer, primary_key=True, index=True)
    tenant_id = Column(Integer, ForeignKey("tenants.id"), index=True, nullable=False)
    title = Column(String(200), nullable=False)
    summary = Column(Text, default="")
    priority = Column(String(20), default="low")
    score = Column(Integer, default=0)
    count = Column(Integer, default=0)
    last_at = Column(DateTime, nullable=True)
    created_at = Column(DateTime, default=datetime.utcnow)


class ProblemLink(Base):
    __tablename__ = "problem_links"

    id = Column(Integer, primary_key=True, index=True)
    problem_id = Column(Integer, ForeignKey("problems.id"), index=True, nullable=False)
    feedback_id = Column(Integer, ForeignKey("feedback.id"), index=True, nullable=False)


class FeedbackEmbedding(Base):
    __tablename__ = "feedback_embeddings"

    id = Column(Integer, primary_key=True, index=True)
    feedback_id = Column(Integer, ForeignKey("feedback.id"), unique=True, nullable=False)
    tenant_id = Column(Integer, ForeignKey("tenants.id"), index=True, nullable=False)
    model = Column(String(100), nullable=False)
    vector = Column(Text, nullable=False)

from typing import Literal, Optional
from pydantic import BaseModel, EmailStr, Field

from app.constants import (
    MAX_TEXT_LENGTH,
    FeedbackStatus,
    FeedbackType,
    Language,
)


class SignupIn(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=128)
    business_name: str = Field(min_length=1, max_length=200)
    industry: str = Field(default="", max_length=200)
    categories: str = Field(default="", max_length=1000)
    language: Language = "ar"


class LoginIn(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=128)


class TenantUpdate(BaseModel):
    name: Optional[str] = Field(default=None, min_length=1, max_length=200)
    industry: Optional[str] = Field(default=None, max_length=200)
    categories: Optional[str] = Field(default=None, max_length=1000)
    telegram_chat_id: Optional[str] = Field(default=None, max_length=50)
    language: Optional[Language] = None


class SuggestIn(BaseModel):
    industry: Optional[str] = Field(default=None, max_length=200)
    language: Optional[Language] = None


class FeedbackIn(BaseModel):
    text: str = Field(min_length=1, max_length=MAX_TEXT_LENGTH)
    type: FeedbackType = "complaint"
    channel: str = Field(default="api", max_length=50)
    entity: Optional[str] = Field(default=None, max_length=40)
    rating: Optional[int] = Field(default=None, ge=1, le=5)
    product_ref: Optional[str] = Field(default=None, max_length=200)


class ChangePasswordIn(BaseModel):
    current_password: str = Field(min_length=1, max_length=128)
    new_password: str = Field(min_length=8, max_length=128)


class DeleteAccountIn(BaseModel):
    password: str = Field(min_length=1, max_length=128)


class PublicFeedbackIn(BaseModel):
    # honeypot: حقل مخفي في الفورم، البوتات بتملاه والناس لأ
    website: Optional[str] = Field(default=None, max_length=200)
    text: str = Field(min_length=1, max_length=MAX_TEXT_LENGTH)
    type: FeedbackType = "complaint"
    customer_name: Optional[str] = Field(default=None, max_length=100)
    customer_phone: Optional[str] = Field(default=None, max_length=50)
    entity: Optional[str] = Field(default=None, max_length=40)
    rating: Optional[int] = Field(default=None, ge=1, le=5)
    product_ref: Optional[str] = Field(default=None, max_length=200)


class FeedbackUpdate(BaseModel):
    status: Optional[FeedbackStatus] = None
    assigned_to: Optional[str] = Field(default=None, max_length=100)


EntityType = Literal["branch", "product", "doctor", "staff", "department", "other"]


class EntityIn(BaseModel):
    type: EntityType = "branch"
    name: str = Field(min_length=1, max_length=200)


class EntityUpdate(BaseModel):
    name: Optional[str] = Field(default=None, min_length=1, max_length=200)
    is_active: Optional[bool] = None


class NoteIn(BaseModel):
    text: str = Field(min_length=1, max_length=1000)
    is_public: bool = False


class ImportIn(BaseModel):
    csv_text: str = Field(min_length=1, max_length=500000)
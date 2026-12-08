from datetime import datetime

from pydantic import BaseModel, EmailStr, Field, field_validator


class SignupData(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=72)
    fullname: str = Field(min_length=1, max_length=200)
    address: str = Field(min_length=1, max_length=500)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()

    @field_validator("fullname", "address")
    @classmethod
    def strip_required_text(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("must not be blank")
        return cleaned

    @field_validator("password")
    @classmethod
    def password_within_bcrypt_limit(cls, value: str) -> str:
        if len(value.encode("utf-8")) > 72:
            raise ValueError("must be at most 72 bytes")
        return value


class LoginRequest(BaseModel):
    email: EmailStr
    password: str = Field(min_length=1, max_length=72)

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str) -> str:
        return value.strip().lower()


class TokenResponse(BaseModel):
    access_token: str
    token_type: str = "bearer"
    session_duration_minutes: int
    user_id: str
    email: EmailStr
    fullname: str


class UserResponse(BaseModel):
    id: str
    email: EmailStr
    fullname: str
    address: str
    image_url: str
    created_at: datetime


class HandoffResponse(BaseModel):
    handoff_code: str
    expires_in_seconds: int
    handoff_url: str
    web_base: str

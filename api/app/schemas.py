from datetime import datetime

from pydantic import BaseModel, ConfigDict, EmailStr, Field, field_validator


class SignupData(BaseModel):
    email: EmailStr
    password: str = Field(min_length=8, max_length=72)
    address: str = Field(min_length=1, max_length=500)
    fullname: str = Field(min_length=1, max_length=200)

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


class RefreshRequest(BaseModel):
    refresh_token: str = Field(min_length=1)


class PartnerLoginRequest(BaseModel):
    partner_user_id: str = Field(min_length=1, max_length=128)
    email: EmailStr | None = None
    fullname: str | None = Field(default=None, max_length=200)
    address: str | None = Field(default=None, max_length=500)
    include_tokens: bool = False

    @field_validator("partner_user_id")
    @classmethod
    def normalize_partner_id(cls, value: str) -> str:
        cleaned = value.strip()
        if not cleaned:
            raise ValueError("must not be blank")
        return cleaned

    @field_validator("email")
    @classmethod
    def normalize_email(cls, value: str | None) -> str | None:
        return value.strip().lower() if value else None

    @field_validator("fullname", "address")
    @classmethod
    def strip_optional_text(cls, value: str | None) -> str | None:
        if value is None:
            return None
        cleaned = value.strip()
        return cleaned or None


class HandoffRequest(BaseModel):
    code: str = Field(min_length=1, max_length=200)


class TokenResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "bearer"
    session_duration_minutes: int = Field(
        description="How long the access token stays valid, in minutes."
    )


class PartnerHandoffResponse(BaseModel):
    handoff_code: str
    expires_in_seconds: int
    access_token: str | None = None
    refresh_token: str | None = None
    token_type: str | None = None
    session_duration_minutes: int | None = None


class UserResponse(BaseModel):
    id: str
    email: EmailStr
    fullname: str
    address: str
    image_url: str
    created_at: datetime


class VideoCard(BaseModel):
    model_config = ConfigDict(from_attributes=True)

    id: str
    title: str
    caption: str
    category: str
    duration_seconds: int
    view_count: int
    video_url: str
    thumbnail_url: str
    is_new: bool


class VideoDetail(VideoCard):
    description: str


class VideoListResponse(BaseModel):
    categories: list[str]
    videos: list[VideoCard]
    page: int
    page_size: int
    total: int
    pages: int


class PlaybackResponse(VideoDetail):
    stop_on_access_token_expiry: bool
    access_token_expire_minutes: int

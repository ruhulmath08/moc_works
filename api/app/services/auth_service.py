import re
import secrets
from datetime import datetime, timedelta, timezone

from sqlalchemy import inspect, select, text
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.config import settings
from app.database import engine
from app.images import delete_profile_image, ensure_partner_avatar
from app.models import HandoffCode, RefreshToken, User
from app.schemas import PartnerLoginRequest, PartnerHandoffResponse, SignupData, TokenResponse
from app.security import (
    create_access_token,
    create_refresh_token,
    dummy_password_hash,
    hash_password,
    hash_token,
    verify_password,
)


class EmailAlreadyRegistered(Exception):
    pass


class InvalidRefreshToken(Exception):
    pass


class InvalidHandoffCode(Exception):
    pass


class PartnerEmailConflict(Exception):
    pass


def register_user(db: Session, data: SignupData, image_filename: str) -> User:
    existing = db.scalar(select(User).where(User.email == data.email))
    if existing is not None:
        delete_profile_image(image_filename)
        raise EmailAlreadyRegistered

    user = User(
        email=data.email,
        password_hash=hash_password(data.password),
        fullname=data.fullname,
        address=data.address,
        image_filename=image_filename,
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        delete_profile_image(image_filename)
        raise EmailAlreadyRegistered from None
    except Exception:
        db.rollback()
        delete_profile_image(image_filename)
        raise
    return user


def authenticate_user(db: Session, email: str, password: str) -> User | None:
    user = db.scalar(select(User).where(User.email == email))
    password_hash = user.password_hash if user is not None else dummy_password_hash()
    if user is None or not verify_password(password, password_hash):
        return None
    return user


def issue_tokens(db: Session, user: User) -> TokenResponse:
    raw_refresh = create_refresh_token()
    db.add(
        RefreshToken(
            user_id=user.id,
            token_hash=hash_token(raw_refresh),
            expires_at=datetime.now(timezone.utc)
            + timedelta(days=settings.refresh_token_expire_days),
        )
    )
    db.commit()
    return TokenResponse(
        access_token=create_access_token(user_id=user.id, email=user.email),
        refresh_token=raw_refresh,
        session_duration_minutes=settings.access_token_expire_minutes,
    )


def rotate_refresh_token(db: Session, raw_token: str) -> TokenResponse:
    record = db.scalar(
        select(RefreshToken).where(RefreshToken.token_hash == hash_token(raw_token))
    )
    now = datetime.now(timezone.utc)
    if (
        record is None
        or record.revoked
        or _as_utc(record.expires_at) <= now
    ):
        raise InvalidRefreshToken

    user = db.get(User, record.user_id)
    if user is None:
        raise InvalidRefreshToken

    record.revoked = True
    return issue_tokens(db, user)


def ensure_partner_schema() -> None:
    columns = {column["name"] for column in inspect(engine).get_columns("users")}
    if "partner_user_id" not in columns:
        with engine.begin() as connection:
            connection.execute(text("ALTER TABLE users ADD COLUMN partner_user_id VARCHAR(128)"))
            connection.execute(
                text(
                    "CREATE UNIQUE INDEX IF NOT EXISTS ix_users_partner_user_id "
                    "ON users (partner_user_id)"
                )
            )


def issue_partner_handoff(db: Session, body: PartnerLoginRequest) -> PartnerHandoffResponse:
    ensure_partner_schema()
    user = _find_or_create_partner_user(db, body)
    raw_code = secrets.token_urlsafe(24)
    db.add(
        HandoffCode(
            code_hash=hash_token(raw_code),
            user_id=user.id,
            expires_at=datetime.now(timezone.utc)
            + timedelta(seconds=settings.handoff_code_expire_seconds),
        )
    )
    db.commit()

    response = PartnerHandoffResponse(
        handoff_code=raw_code,
        expires_in_seconds=settings.handoff_code_expire_seconds,
    )
    if body.include_tokens:
        tokens = issue_tokens(db, user)
        response.access_token = tokens.access_token
        response.refresh_token = tokens.refresh_token
        response.token_type = tokens.token_type
        response.session_duration_minutes = tokens.session_duration_minutes
    return response


def exchange_handoff_code(db: Session, raw_code: str) -> TokenResponse:
    record = db.scalar(select(HandoffCode).where(HandoffCode.code_hash == hash_token(raw_code)))
    now = datetime.now(timezone.utc)
    if record is None or record.used_at is not None or _as_utc(record.expires_at) <= now:
        raise InvalidHandoffCode

    user = db.get(User, record.user_id)
    if user is None:
        raise InvalidHandoffCode

    record.used_at = now
    db.commit()
    return issue_tokens(db, user)


def _find_or_create_partner_user(db: Session, body: PartnerLoginRequest) -> User:
    user = db.scalar(select(User).where(User.partner_user_id == body.partner_user_id))
    if user is not None:
        if body.fullname:
            user.fullname = body.fullname
        if body.address:
            user.address = body.address
        db.commit()
        return user

    email = body.email or _partner_email(body.partner_user_id)
    existing_email = db.scalar(select(User).where(User.email == email))
    if existing_email is not None:
        if existing_email.partner_user_id and existing_email.partner_user_id != body.partner_user_id:
            raise PartnerEmailConflict
        existing_email.partner_user_id = body.partner_user_id
        if body.fullname:
            existing_email.fullname = body.fullname
        if body.address:
            existing_email.address = body.address
        db.commit()
        return existing_email

    user = User(
        email=email,
        password_hash=hash_password(secrets.token_urlsafe(32)),
        fullname=body.fullname or f"Partner {body.partner_user_id}",
        address=body.address or "Partner account",
        image_filename=ensure_partner_avatar(),
        partner_user_id=body.partner_user_id,
    )
    db.add(user)
    try:
        db.commit()
    except IntegrityError:
        db.rollback()
        raise PartnerEmailConflict from None
    return user


def _partner_email(partner_user_id: str) -> str:
    safe = re.sub(r"[^a-zA-Z0-9._-]+", "-", partner_user_id).strip("-._").lower() or "user"
    return f"partner+{safe}@partners.moc.works"


def _as_utc(value: datetime) -> datetime:
    if value.tzinfo is None:
        return value.replace(tzinfo=timezone.utc)
    return value.astimezone(timezone.utc)

from sqlalchemy import select
from sqlalchemy.exc import IntegrityError
from sqlalchemy.orm import Session

from app.config import settings
from app.images import delete_profile_image
from app.models import AppUser
from app.schemas import SignupData, TokenResponse
from app.security import (
    create_access_token,
    dummy_password_hash,
    hash_password,
    verify_password,
)


class EmailAlreadyRegistered(Exception):
    pass


def register_user(db: Session, data: SignupData, image_filename: str) -> AppUser:
    existing = db.scalar(select(AppUser).where(AppUser.email == data.email))
    if existing is not None:
        delete_profile_image(image_filename)
        raise EmailAlreadyRegistered

    user = AppUser(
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
    return user


def authenticate_user(db: Session, email: str, password: str) -> AppUser | None:
    user = db.scalar(select(AppUser).where(AppUser.email == email))
    password_hash = user.password_hash if user is not None else dummy_password_hash()
    if user is None or not verify_password(password, password_hash):
        return None
    return user


def issue_tokens(user: AppUser) -> TokenResponse:
    return TokenResponse(
        access_token=create_access_token(user_id=user.id, email=user.email),
        session_duration_minutes=settings.access_token_expire_minutes,
        user_id=user.id,
        email=user.email,
        fullname=user.fullname,
    )

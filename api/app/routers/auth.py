import secrets
from typing import Annotated

from fastapi import APIRouter, Depends, File, Form, Header, HTTPException, Request, UploadFile, status
from fastapi.exceptions import RequestValidationError
from pydantic import EmailStr, ValidationError
from sqlalchemy.orm import Session

from app.config import settings
from app.database import get_db
from app.deps import get_current_user
from app.images import InvalidImage, save_profile_image
from app.models import User
from app.schemas import (
    HandoffRequest,
    LoginRequest,
    PartnerHandoffResponse,
    PartnerLoginRequest,
    RefreshRequest,
    SignupData,
    TokenResponse,
    UserResponse,
)
from app.services.auth_service import (
    EmailAlreadyRegistered,
    InvalidHandoffCode,
    InvalidRefreshToken,
    PartnerEmailConflict,
    authenticate_user,
    exchange_handoff_code,
    issue_partner_handoff,
    issue_tokens,
    register_user,
    rotate_refresh_token,
)

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


@router.post(
    "/signup",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create an account",
    responses={409: {"description": "Email is already registered"}},
)
def signup(
    request: Request,
    email: Annotated[EmailStr, Form()],
    password: Annotated[str, Form(min_length=8, max_length=72)],
    address: Annotated[str, Form(min_length=1, max_length=500)],
    fullname: Annotated[str, Form(min_length=1, max_length=200)],
    image: Annotated[UploadFile, File()],
    db: Annotated[Session, Depends(get_db)],
) -> UserResponse:
    try:
        data = SignupData(
            email=email,
            password=password,
            address=address,
            fullname=fullname,
        )
    except ValidationError as exc:
        raise RequestValidationError(exc.errors()) from exc

    try:
        image_filename = save_profile_image(image)
    except InvalidImage as exc:
        raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail=exc.message) from exc

    try:
        user = register_user(db, data, image_filename)
    except EmailAlreadyRegistered:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="An account with this email already exists",
        ) from None

    return _user_response(user, request)


@router.post(
    "/login",
    response_model=TokenResponse,
    summary="Log in with email and password",
    responses={401: {"description": "Email or password is incorrect"}},
)
def login(
    body: LoginRequest,
    db: Annotated[Session, Depends(get_db)],
) -> TokenResponse:
    user = authenticate_user(db, body.email, body.password)
    if user is None:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid email or password",
        )
    return issue_tokens(db, user)


@router.post(
    "/refresh",
    response_model=TokenResponse,
    summary="Exchange a refresh token for a new session",
    responses={401: {"description": "Refresh token is invalid or expired"}},
)
def refresh(
    body: RefreshRequest,
    db: Annotated[Session, Depends(get_db)],
) -> TokenResponse:
    try:
        return rotate_refresh_token(db, body.refresh_token)
    except InvalidRefreshToken:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired refresh token",
        ) from None


@router.post(
    "/partner",
    response_model=PartnerHandoffResponse,
    response_model_exclude_none=True,
    summary="Silent login for a trusted partner app",
    responses={
        401: {"description": "Partner key is missing or wrong"},
        409: {"description": "Email already belongs to another partner user"},
    },
)
def partner_login(
    body: PartnerLoginRequest,
    db: Annotated[Session, Depends(get_db)],
    x_partner_key: Annotated[str | None, Header()] = None,
) -> PartnerHandoffResponse:
    if not _partner_key_ok(x_partner_key):
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid partner key",
        )
    try:
        return issue_partner_handoff(db, body)
    except PartnerEmailConflict:
        raise HTTPException(
            status_code=status.HTTP_409_CONFLICT,
            detail="That email is already linked to another account",
        ) from None


@router.post(
    "/handoff",
    response_model=TokenResponse,
    summary="Exchange a one-time handoff code for a session",
    responses={401: {"description": "Handoff code is invalid, used, or expired"}},
)
def handoff(
    body: HandoffRequest,
    db: Annotated[Session, Depends(get_db)],
) -> TokenResponse:
    try:
        return exchange_handoff_code(db, body.code.strip())
    except InvalidHandoffCode:
        raise HTTPException(
            status_code=status.HTTP_401_UNAUTHORIZED,
            detail="Invalid or expired handoff code",
        ) from None


@router.get("/me", response_model=UserResponse, summary="Get the signed-in user")
def me(
    request: Request,
    current_user: Annotated[User, Depends(get_current_user)],
) -> UserResponse:
    return _user_response(current_user, request)


def _partner_key_ok(provided: str | None) -> bool:
    expected = settings.partner_api_key
    if not provided or not expected:
        return False
    return secrets.compare_digest(provided, expected)


def _user_response(user: User, request: Request) -> UserResponse:
    base = str(request.base_url).rstrip("/")
    return UserResponse(
        id=user.id,
        email=user.email,
        fullname=user.fullname,
        address=user.address,
        image_url=f"{base}/uploads/{user.image_filename}",
        created_at=user.created_at,
    )

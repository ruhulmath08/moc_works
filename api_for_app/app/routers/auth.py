from typing import Annotated

from fastapi import (
    APIRouter,
    Depends,
    File,
    Form,
    HTTPException,
    Request,
    UploadFile,
    status,
)
from fastapi.exceptions import RequestValidationError
from pydantic import EmailStr, ValidationError
from sqlalchemy.orm import Session

from app.database import get_db
from app.deps import get_current_user
from app.images import InvalidImage, save_profile_image
from app.models import AppUser
from app.schemas import LoginRequest, SignupData, TokenResponse, UserResponse
from app.services.auth_service import (
    EmailAlreadyRegistered,
    authenticate_user,
    issue_tokens,
    register_user,
)

router = APIRouter(prefix="/api/v1/auth", tags=["auth"])


def _user_response(user: AppUser, request: Request) -> UserResponse:
    base = str(request.base_url).rstrip("/")
    return UserResponse(
        id=user.id,
        email=user.email,
        fullname=user.fullname,
        address=user.address,
        image_url=f"{base}/uploads/{user.image_filename}",
        created_at=user.created_at,
    )


@router.post(
    "/signup",
    response_model=UserResponse,
    status_code=status.HTTP_201_CREATED,
    summary="Create a mobile-app account",
)
def signup(
    request: Request,
    email: Annotated[EmailStr, Form()],
    password: Annotated[str, Form(min_length=8, max_length=72)],
    fullname: Annotated[str, Form(min_length=1, max_length=200)],
    address: Annotated[str, Form(min_length=1, max_length=500)],
    image: Annotated[UploadFile, File()],
    db: Annotated[Session, Depends(get_db)],
) -> UserResponse:
    try:
        data = SignupData(
            email=email,
            password=password,
            fullname=fullname,
            address=address,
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
    return issue_tokens(user)


@router.get("/me", response_model=UserResponse, summary="Get the signed-in mobile user")
def me(
    request: Request,
    current_user: Annotated[AppUser, Depends(get_current_user)],
) -> UserResponse:
    return _user_response(current_user, request)

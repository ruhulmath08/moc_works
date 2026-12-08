from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException

from app.deps import get_current_user
from app.models import AppUser
from app.schemas import HandoffResponse
from app.services.moc_partner import PartnerError, request_handoff

router = APIRouter(prefix="/api/v1/library", tags=["library"])


@router.post(
    "/handoff",
    response_model=HandoffResponse,
    summary="Get a Moc Works WebView handoff URL",
)
def create_handoff(
    current_user: Annotated[AppUser, Depends(get_current_user)],
) -> HandoffResponse:
    """Call Moc Works `/api/v1/auth/partner` and return a one-time WebView URL."""
    try:
        return request_handoff(current_user)
    except PartnerError as exc:
        raise HTTPException(status_code=exc.status_code, detail=exc.message) from None

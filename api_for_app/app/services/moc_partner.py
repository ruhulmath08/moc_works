import httpx

from app.config import settings
from app.models import AppUser
from app.schemas import HandoffResponse


class PartnerError(Exception):
    def __init__(self, message: str, status_code: int = 502) -> None:
        self.message = message
        self.status_code = status_code
        super().__init__(message)


def request_handoff(user: AppUser) -> HandoffResponse:
    """Ask Moc Works for a one-time handoff code for this mobile user."""
    url = f"{settings.moc_works_api_base.rstrip('/')}/api/v1/auth/partner"
    payload = {
        "partner_user_id": user.id,
        "email": user.email,
        "fullname": user.fullname,
    }
    headers = {
        "Content-Type": "application/json",
        "X-Partner-Key": settings.moc_works_partner_key,
    }

    try:
        response = httpx.post(url, json=payload, headers=headers, timeout=20.0)
    except httpx.HTTPError as exc:
        raise PartnerError(
            "Cannot reach the Moc Works API. Start it and check MOC_WORKS_API_BASE.",
            status_code=502,
        ) from exc

    if response.status_code == 401:
        raise PartnerError(
            "Moc Works rejected the partner key. Check MOC_WORKS_PARTNER_KEY.",
            status_code=502,
        )
    if response.status_code == 409:
        raise PartnerError(
            "That email is already linked to another Moc Works partner account.",
            status_code=409,
        )
    if response.status_code >= 400:
        detail = _detail(response)
        raise PartnerError(
            detail or "Moc Works partner login failed.",
            status_code=502,
        )

    data = response.json()
    code = data.get("handoff_code")
    expires = data.get("expires_in_seconds")
    if not code or expires is None:
        raise PartnerError("Moc Works partner response was incomplete.", status_code=502)

    web_base = settings.moc_works_web_base.rstrip("/")
    return HandoffResponse(
        handoff_code=code,
        expires_in_seconds=int(expires),
        handoff_url=f"{web_base}/handoff?code={code}",
        web_base=web_base,
    )


def _detail(response: httpx.Response) -> str:
    try:
        payload = response.json()
    except ValueError:
        return response.text.strip()
    detail = payload.get("detail")
    if isinstance(detail, str):
        return detail
    return ""

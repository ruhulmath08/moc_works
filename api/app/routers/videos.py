from typing import Annotated

from fastapi import APIRouter, Depends, HTTPException, Query, status
from sqlalchemy import func, or_, select
from sqlalchemy.orm import Session

from app.config import settings
from app.database import get_db
from app.deps import get_current_user
from app.models import User, Video
from app.schemas import PlaybackResponse, VideoCard, VideoDetail, VideoListResponse

router = APIRouter(prefix="/api/v1/videos", tags=["videos"])


@router.get("", response_model=VideoListResponse, summary="List wellness videos")
def list_videos(
    _user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
    category: Annotated[str | None, Query()] = None,
    sort: Annotated[str, Query(pattern="^(newest|title|views)$")] = "newest",
    q: Annotated[str | None, Query(max_length=100)] = None,
    ids: Annotated[str | None, Query(max_length=4000)] = None,
    page: Annotated[int, Query(ge=1)] = 1,
    page_size: Annotated[int, Query(ge=1, le=48)] = 12,
) -> VideoListResponse:
    categories = list(
        db.scalars(select(Video.category).distinct().order_by(Video.category))
    )
    id_list = _id_list(ids)
    statement = select(Video)
    if category:
        statement = statement.where(Video.category == category)
    if q and q.strip():
        pattern = _like(q.strip())
        statement = statement.where(
            or_(
                Video.title.ilike(pattern, escape="\\"),
                Video.caption.ilike(pattern, escape="\\"),
                Video.category.ilike(pattern, escape="\\"),
            )
        )
    if id_list:
        statement = statement.where(Video.id.in_(id_list))
        matched = list(db.scalars(statement))
        order = {video_id: index for index, video_id in enumerate(id_list)}
        matched.sort(key=lambda video: order.get(video.id, len(order)))
        total = len(matched)
        start = (page - 1) * page_size
        videos = matched[start : start + page_size]
    else:
        if sort == "title":
            statement = statement.order_by(Video.title.asc())
        elif sort == "views":
            statement = statement.order_by(Video.view_count.desc(), Video.title.asc())
        else:
            statement = statement.order_by(Video.created_at.desc())
        total = (
            db.scalar(
                select(func.count()).select_from(statement.order_by(None).subquery())
            )
            or 0
        )
        videos = list(
            db.scalars(statement.offset((page - 1) * page_size).limit(page_size))
        )
    pages = (total + page_size - 1) // page_size if total else 0
    return VideoListResponse(
        categories=categories,
        videos=[VideoCard.model_validate(video) for video in videos],
        page=page,
        page_size=page_size,
        total=total,
        pages=pages,
    )


@router.get("/{video_id}", response_model=VideoDetail, summary="Get one video")
def get_video(
    video_id: str,
    _user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
) -> Video:
    video = db.get(Video, video_id)
    if video is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Video not found"
        )
    return video


@router.post(
    "/{video_id}/playback/continue",
    response_model=PlaybackResponse,
    summary="Play a video through session timeout",
)
def play_after_session_expires(
    video_id: str,
    _user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
) -> PlaybackResponse:
    """Return playback that keeps going after the access token expires."""
    return _playback(db, video_id, stop_on_expiry=False)


@router.post(
    "/{video_id}/playback/stop",
    response_model=PlaybackResponse,
    summary="Stop a video when the session times out",
)
def play_until_session_expires(
    video_id: str,
    _user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
) -> PlaybackResponse:
    """Return playback that stops when the access token expires."""
    return _playback(db, video_id, stop_on_expiry=True)


@router.post("/{video_id}/views", response_model=VideoDetail, summary="Count a play")
def count_view(
    video_id: str,
    _user: Annotated[User, Depends(get_current_user)],
    db: Annotated[Session, Depends(get_db)],
) -> Video:
    video = db.get(Video, video_id)
    if video is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Video not found"
        )
    video.view_count += 1
    db.commit()
    return video


def _id_list(ids: str | None) -> list[str]:
    if not ids:
        return []
    chosen: list[str] = []
    for part in ids.split(","):
        video_id = part.strip()
        if video_id and len(video_id) <= 64 and video_id not in chosen:
            chosen.append(video_id)
        if len(chosen) >= 48:
            break
    return chosen


def _like(term: str) -> str:
    escaped = term.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_")
    return f"%{escaped}%"


def _playback(db: Session, video_id: str, *, stop_on_expiry: bool) -> PlaybackResponse:
    video = db.get(Video, video_id)
    if video is None:
        raise HTTPException(
            status_code=status.HTTP_404_NOT_FOUND, detail="Video not found"
        )
    detail = VideoDetail.model_validate(video)
    return PlaybackResponse(
        **detail.model_dump(),
        stop_on_access_token_expiry=stop_on_expiry,
        access_token_expire_minutes=settings.access_token_expire_minutes,
    )

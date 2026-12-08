import logging
from contextlib import asynccontextmanager
from pathlib import Path

from fastapi import FastAPI
from fastapi.middleware.cors import CORSMiddleware
from fastapi.staticfiles import StaticFiles

from app.catalog import seed_videos
from app.config import settings
from app.database import Base, engine
from app.routers.auth import router as auth_router
from app.routers.videos import router as videos_router
from app.services.auth_service import ensure_partner_schema

logger = logging.getLogger(__name__)


@asynccontextmanager
async def lifespan(_app: FastAPI):
    import app.models  # noqa: F401

    Path(settings.upload_dir).mkdir(parents=True, exist_ok=True)
    Base.metadata.create_all(bind=engine)
    ensure_partner_schema()
    seed_videos()
    if settings.secret_key == "dev-only-change-this-secret-before-deploy":
        logger.warning("Using the development SECRET_KEY. Set SECRET_KEY before deploying.")
    if settings.partner_api_key == "dev-partner-key-change-me":
        logger.warning("Using the development PARTNER_API_KEY. Set PARTNER_API_KEY before deploying.")
    yield


upload_path = Path(settings.upload_dir)
upload_path.mkdir(parents=True, exist_ok=True)

app = FastAPI(
    title=settings.app_name,
    version="1.0.0",
    description="Account login, then a wellness video library with a player.",
    lifespan=lifespan,
)

origins = [origin.strip() for origin in settings.cors_origins.split(",") if origin.strip()]
allow_all = origins == ["*"]
app.add_middleware(
    CORSMiddleware,
    allow_origins=origins,
    allow_credentials=not allow_all,
    allow_methods=["*"],
    allow_headers=["*"],
)

app.mount("/uploads", StaticFiles(directory=upload_path), name="uploads")
app.include_router(auth_router)
app.include_router(videos_router)


@app.get("/health", tags=["health"])
def health() -> dict[str, str]:
    return {"status": "ok"}


if __name__ == "__main__":
    import uvicorn

    uvicorn.run(app, host="127.0.0.1", port=8000)

"""Insert the local demo mobile user if it does not already exist.

Run from api_for_app/:

    source .venv/bin/activate
    python -m scripts.seed_demo_user
"""

from __future__ import annotations

import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
if str(ROOT) not in sys.path:
    sys.path.insert(0, str(ROOT))

from sqlalchemy import select

from app.config import settings
from app.database import Base, SessionLocal, engine
from app.models import AppUser
from app.security import hash_password

DEMO_EMAIL = "demo@mocworks.com"
DEMO_PASSWORD = "demo1234"
DEMO_FULLNAME = "Demo User"
DEMO_ADDRESS = "1 Demo Street"
DEMO_IMAGE_FILENAME = "demo-user.png"

# Minimal valid 1x1 PNG.
_DEMO_PNG = bytes.fromhex(
    "89504e470d0a1a0a0000000d49484452000000010000000108060000001f15c489"
    "0000000a49444154789c63000100000500010d0a2db40000000049454e44ae426082"
)


def seed_demo_user() -> AppUser:
    Base.metadata.create_all(bind=engine)

    upload_dir = Path(settings.upload_dir)
    upload_dir.mkdir(parents=True, exist_ok=True)
    image_path = upload_dir / DEMO_IMAGE_FILENAME
    if not image_path.is_file():
        image_path.write_bytes(_DEMO_PNG)

    with SessionLocal() as db:
        existing = db.scalar(select(AppUser).where(AppUser.email == DEMO_EMAIL))
        if existing is not None:
            print(f"Demo user already exists: {DEMO_EMAIL}")
            return existing

        user = AppUser(
            email=DEMO_EMAIL,
            password_hash=hash_password(DEMO_PASSWORD),
            fullname=DEMO_FULLNAME,
            address=DEMO_ADDRESS,
            image_filename=DEMO_IMAGE_FILENAME,
        )
        db.add(user)
        db.commit()
        db.refresh(user)
        print(f"Created demo user: {DEMO_EMAIL} / {DEMO_PASSWORD}")
        return user


if __name__ == "__main__":
    seed_demo_user()

from pathlib import Path
from uuid import uuid4

from fastapi import UploadFile

from app.config import settings


class InvalidImage(Exception):
    def __init__(self, message: str) -> None:
        self.message = message
        super().__init__(message)


def save_profile_image(upload: UploadFile) -> str:
    if upload.size is not None and upload.size > settings.max_image_bytes:
        raise InvalidImage("Image must be 5 MB or smaller")

    data = upload.file.read(settings.max_image_bytes + 1)
    if not data:
        raise InvalidImage("Image file is empty")
    if len(data) > settings.max_image_bytes:
        raise InvalidImage("Image must be 5 MB or smaller")

    extension = _image_extension(data)
    if extension is None:
        raise InvalidImage("Image must be a JPEG, PNG, GIF, or WebP file")

    filename = f"{uuid4().hex}{extension}"
    directory = Path(settings.upload_dir)
    directory.mkdir(parents=True, exist_ok=True)
    (directory / filename).write_bytes(data)
    return filename


def delete_profile_image(filename: str) -> None:
    path = Path(settings.upload_dir) / Path(filename).name
    if path.is_file():
        path.unlink()


def _image_extension(data: bytes) -> str | None:
    if data.startswith(b"\xff\xd8\xff"):
        return ".jpg"
    if data.startswith(b"\x89PNG\r\n\x1a\n"):
        return ".png"
    if data.startswith((b"GIF87a", b"GIF89a")):
        return ".gif"
    if len(data) >= 12 and data[:4] == b"RIFF" and data[8:12] == b"WEBP":
        return ".webp"
    return None

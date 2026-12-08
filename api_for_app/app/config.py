from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "Moc Mobile API"
    secret_key: str = "dev-only-change-this-secret-before-deploy"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60
    database_url: str = "postgresql+psycopg2://postgres:root@localhost:5432/moc_works_app"
    upload_dir: str = "uploads"
    max_image_bytes: int = 5 * 1024 * 1024
    cors_origins: str = "*"
    moc_works_api_base: str = "http://127.0.0.1:8000"
    moc_works_partner_key: str = "dev-partner-key-change-me"
    moc_works_web_base: str = "http://127.0.0.1:8080"


settings = Settings()

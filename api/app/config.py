from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(
        env_file=".env",
        env_file_encoding="utf-8",
        extra="ignore",
    )

    app_name: str = "Moc Works API"
    database_url: str = "postgresql+psycopg2://postgres:root@localhost:5432/moc_works"
    secret_key: str = "dev-only-change-this-secret-before-deploy"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 30
    refresh_token_expire_days: int = 7
    upload_dir: str = "uploads"
    max_image_bytes: int = 5 * 1024 * 1024
    cors_origins: str = "*"
    partner_api_key: str = "dev-partner-key-change-me"
    handoff_code_expire_seconds: int = 60


settings = Settings()

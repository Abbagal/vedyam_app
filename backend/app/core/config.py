from functools import lru_cache

from pydantic_settings import BaseSettings, SettingsConfigDict


class Settings(BaseSettings):
    model_config = SettingsConfigDict(env_file=".env", extra="ignore")

    app_name: str = "Sastra LLM API"
    database_url: str = ""  # empty -> SQLite fallback for local dev
    secret_key: str = "dev-insecure-change-me"
    algorithm: str = "HS256"
    access_token_expire_minutes: int = 60
    refresh_token_expire_days: int = 30

    chat_service_url: str = ""
    chat_service_api_key: str = ""

    cors_origins: str = "*"

    @property
    def sqlalchemy_url(self) -> str:
        if self.database_url:
            # Render/Heroku style postgres:// -> postgresql://
            return self.database_url.replace("postgres://", "postgresql://", 1)
        return "sqlite:///./sastra.db"

    @property
    def cors_origin_list(self) -> list[str]:
        if self.cors_origins.strip() == "*":
            return ["*"]
        return [o.strip() for o in self.cors_origins.split(",") if o.strip()]


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()

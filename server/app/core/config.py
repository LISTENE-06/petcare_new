from __future__ import annotations

from functools import lru_cache
from typing import List, Optional

from pydantic_settings import BaseSettings


class Settings(BaseSettings):
    """Global configuration loaded from environment variables."""

    app_name: str = "PetCare Service"
    api_prefix: str = "/api/v1"
    database_url: str = "sqlite:///./petcare.db"
    access_token_expire_minutes: int = 30
    refresh_token_expire_minutes: int = 60 * 24 * 14  # 14 days
    jwt_secret_key: str = "change-me-in-production"
    jwt_refresh_secret_key: str = "change-me-too"
    jwt_algorithm: str = "HS256"
    scheduler_timezone: str = "UTC"
    cors_origins: List[str] = ["*"]
    mqtt_enabled: bool = False
    seed_demo_data: bool = True
    log_level: str = "INFO"
    rules_eval_window_hours: int = 24
    alert_quiet_hours: Optional[str] = None  # Example "22:00-07:00"

    model_config = {
        "env_file": ".env",
        "env_file_encoding": "utf-8",
        "case_sensitive": False,
    }


@lru_cache
def get_settings() -> Settings:
    return Settings()


settings = get_settings()


from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Any, Dict

from jose import jwt
from passlib.context import CryptContext

from .config import settings

pwd_context = CryptContext(schemes=["bcrypt"], deprecated="auto")


def create_token(subject: str, expires_delta: timedelta, *, refresh: bool = False) -> str:
    expire = datetime.now(tz=timezone.utc) + expires_delta
    payload: Dict[str, Any] = {"sub": subject, "exp": expire}
    secret = settings.jwt_refresh_secret_key if refresh else settings.jwt_secret_key
    token = jwt.encode(payload, secret, algorithm=settings.jwt_algorithm)
    return token


def verify_token(token: str, *, refresh: bool = False) -> Dict[str, Any]:
    secret = settings.jwt_refresh_secret_key if refresh else settings.jwt_secret_key
    return jwt.decode(token, secret, algorithms=[settings.jwt_algorithm])


def hash_password(password: str) -> str:
    return pwd_context.hash(password)


def verify_password(password: str, hashed_password: str) -> bool:
    return pwd_context.verify(password, hashed_password)


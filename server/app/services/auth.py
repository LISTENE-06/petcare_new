from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Optional, Tuple

from fastapi import HTTPException, status
from sqlmodel import Session, select

from ..core.config import settings
from ..core.security import create_token, hash_password, verify_password
from ..models import SessionToken, User


class AuthService:
    def __init__(self, session: Session):
        self.session = session

    def register_user(self, *, email: Optional[str], phone: Optional[str], password: str, full_name: Optional[str]) -> User:
        if not email and not phone:
            raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Either email or phone is required")

        if email:
            existing = self.session.exec(select(User).where(User.email == email)).first()
            if existing:
                raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Email already registered")
        if phone:
            existing = self.session.exec(select(User).where(User.phone == phone)).first()
            if existing:
                raise HTTPException(status_code=status.HTTP_400_BAD_REQUEST, detail="Phone already registered")

        user = User(email=email, phone=phone, hashed_password=hash_password(password), full_name=full_name)
        self.session.add(user)
        self.session.commit()
        self.session.refresh(user)
        return user

    def authenticate(self, username: str, password: str) -> User:
        query = select(User).where((User.email == username) | (User.phone == username))
        user = self.session.exec(query).first()
        if not user or not verify_password(password, user.hashed_password):
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Invalid credentials")
        user.last_login_at = datetime.utcnow()
        self.session.add(user)
        self.session.commit()
        self.session.refresh(user)
        return user

    def create_tokens(self, user: User) -> Tuple[str, str, int]:
        access_minutes = settings.access_token_expire_minutes
        refresh_minutes = settings.refresh_token_expire_minutes
        if access_minutes <= 0:
            access_expires = timedelta(days=365 * 100)
        else:
            access_expires = timedelta(minutes=access_minutes)
        if refresh_minutes <= 0:
            refresh_expires = timedelta(days=365 * 100)
        else:
            refresh_expires = timedelta(minutes=refresh_minutes)
        access_token = create_token(str(user.id), access_expires)
        refresh_token = create_token(str(user.id), refresh_expires, refresh=True)
        session_token = SessionToken(
            user_id=user.id,
            token=refresh_token,
            expires_at=datetime.now(tz=timezone.utc) + refresh_expires,
        )
        self.session.add(session_token)
        self.session.commit()
        return access_token, refresh_token, int(access_expires.total_seconds())

    def refresh_tokens(self, refresh_token: str) -> Tuple[str, str, int]:
        stored = self.session.exec(select(SessionToken).where(SessionToken.token == refresh_token)).first()
        if not stored or stored.expires_at < datetime.now(tz=timezone.utc):
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="Refresh token expired")
        user = self.session.get(User, stored.user_id)
        if not user or not user.is_active:
            raise HTTPException(status_code=status.HTTP_401_UNAUTHORIZED, detail="User inactive")
        self.session.delete(stored)
        self.session.commit()
        return self.create_tokens(user)

    def revoke_refresh_token(self, refresh_token: str) -> None:
        stored = self.session.exec(select(SessionToken).where(SessionToken.token == refresh_token)).first()
        if stored:
            self.session.delete(stored)
            self.session.commit()


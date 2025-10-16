from __future__ import annotations

from datetime import datetime
from typing import Optional, List

from sqlalchemy.orm import relationship
from sqlmodel import Field, Relationship, SQLModel

from .base import TimestampMixin


class User(TimestampMixin, SQLModel, table=True):
    __tablename__ = "users"

    id: Optional[int] = Field(default=None, primary_key=True)
    email: Optional[str] = Field(default=None, index=True, nullable=True, unique=True)
    phone: Optional[str] = Field(default=None, index=True, nullable=True, unique=True)
    hashed_password: str = Field(nullable=False)
    full_name: Optional[str] = Field(default=None)
    is_active: bool = Field(default=True, nullable=False)
    last_login_at: Optional[datetime] = Field(default=None)

    pass


class SessionToken(SQLModel, table=True):
    __tablename__ = "session_tokens"

    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="users.id", nullable=False)
    token: str = Field(nullable=False, unique=True, index=True)
    expires_at: datetime = Field(nullable=False, index=True)
    created_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)

    user: User = Relationship(back_populates="sessions")


User.sessions = relationship("SessionToken", back_populates="user", cascade="all, delete-orphan")
User.devices = relationship("Device", back_populates="owner", cascade="all, delete-orphan")
User.pets = relationship("Pet", back_populates="owner", cascade="all, delete-orphan")

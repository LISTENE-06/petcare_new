from __future__ import annotations

from typing import Optional

from sqlalchemy.orm import relationship
from sqlmodel import Column, Field, JSON, Relationship, SQLModel

from .base import TimestampMixin


class NotificationPreference(TimestampMixin, SQLModel, table=True):
    __tablename__ = "notification_preferences"

    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="users.id", nullable=False, index=True)
    channel: str = Field(default="push", nullable=False)
    quiet_hours: Optional[str] = Field(default=None)
    thresholds: dict = Field(default_factory=dict, sa_column=Column(JSON))
    enabled: bool = Field(default=True, nullable=False)

    pass

# Define relationship after classes are declared to avoid forward reference issues
NotificationPreference.user = relationship("User")


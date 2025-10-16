from __future__ import annotations

from datetime import datetime
from typing import Optional

from sqlalchemy.orm import relationship
from sqlmodel import Column, Field, JSON, Relationship, SQLModel

from .base import TimestampMixin


class Command(TimestampMixin, SQLModel, table=True):
    __tablename__ = "commands"

    id: Optional[int] = Field(default=None, primary_key=True)
    device_id: int = Field(foreign_key="devices.id", nullable=False, index=True)
    command_type: str = Field(nullable=False, index=True)
    payload: dict = Field(default_factory=dict, sa_column=Column(JSON))
    status: str = Field(default="pending", nullable=False, index=True)
    issued_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)
    acknowledged_at: Optional[datetime] = Field(default=None)
    correlation_id: Optional[str] = Field(default=None, unique=True, index=True)
    retry_count: int = Field(default=0, nullable=False)
    error_message: Optional[str] = Field(default=None)

    pass

# Define reverse relationship to Device after models are declared
Command.device = relationship("Device", back_populates="commands")

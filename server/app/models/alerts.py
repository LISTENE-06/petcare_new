from __future__ import annotations

from datetime import datetime
from typing import Optional

from sqlalchemy import JSON, Column
from sqlmodel import Field, Relationship, SQLModel

from .base import TimestampMixin
# Import related models at runtime to ensure mapper registry has them
from .device import Device
from .pet import Pet


class Alert(TimestampMixin, SQLModel, table=True):
    __tablename__ = "alerts"

    id: Optional[int] = Field(default=None, primary_key=True)
    device_id: Optional[int] = Field(default=None, foreign_key="devices.id", index=True)
    pet_id: Optional[int] = Field(default=None, foreign_key="pets.id", index=True)
    alert_type: str = Field(nullable=False, index=True)
    level: str = Field(default="info", nullable=False)
    message: str = Field(nullable=False)
    status: str = Field(default="active", nullable=False, index=True)
    triggered_at: datetime = Field(default_factory=datetime.utcnow, nullable=False, index=True)
    acknowledged_at: Optional[datetime] = Field(default=None)
    extra: dict = Field(default_factory=dict, sa_column=Column(JSON))

    device: Device = Relationship(sa_relationship_kwargs={'uselist': False})
    pet: Pet = Relationship(sa_relationship_kwargs={'uselist': False})

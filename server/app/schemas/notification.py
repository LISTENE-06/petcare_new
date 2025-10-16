from __future__ import annotations

from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class NotificationPreferenceCreate(BaseModel):
    channel: str = "push"
    quiet_hours: Optional[str] = None
    thresholds: dict = {}
    enabled: bool = True


class NotificationPreferenceOut(BaseModel):
    id: int
    channel: str
    quiet_hours: Optional[str]
    thresholds: dict
    enabled: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class DeviceTokenRegister(BaseModel):
    platform: str
    token: str


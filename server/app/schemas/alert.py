from __future__ import annotations

from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class AlertBase(BaseModel):
    id: int
    alert_type: str
    level: str
    message: str
    status: str
    triggered_at: datetime
    acknowledged_at: Optional[datetime]
    device_id: Optional[int]
    pet_id: Optional[int]
    extra: dict

    class Config:
        from_attributes = True


class AlertAckResponse(BaseModel):
    id: int
    status: str
    acknowledged_at: Optional[datetime]

    class Config:
        from_attributes = True

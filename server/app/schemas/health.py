from __future__ import annotations

from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class SensorReadingCreate(BaseModel):
    device_id: int
    pet_id: Optional[int] = None
    metric: str
    value: float
    recorded_at: Optional[datetime] = None
    tags: dict = {}


class SensorReadingOut(BaseModel):
    id: int
    device_id: int
    pet_id: Optional[int]
    metric: str
    value: float
    recorded_at: datetime
    tags: dict

    class Config:
        from_attributes = True


class MetricQuery(BaseModel):
    metric: str
    range: str  # e.g., "7d"


class MedicalRecordCreate(BaseModel):
    record_type: str
    title: str
    description: Optional[str] = None
    scheduled_at: Optional[datetime] = None
    status: str = "scheduled"
    attachments: dict = {}


class MedicalRecordOut(BaseModel):
    id: int
    record_type: str
    title: str
    description: Optional[str]
    scheduled_at: Optional[datetime]
    status: str
    attachments: dict
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


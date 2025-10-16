from __future__ import annotations

from datetime import datetime
from typing import Optional

from sqlalchemy.orm import relationship
from sqlmodel import Column, Field, JSON, Relationship, SQLModel

from .base import TimestampMixin


class SensorReading(SQLModel, table=True):
    __tablename__ = "sensor_readings"

    id: Optional[int] = Field(default=None, primary_key=True)
    device_id: int = Field(foreign_key="devices.id", nullable=False, index=True)
    pet_id: Optional[int] = Field(default=None, foreign_key="pets.id", index=True)
    metric: str = Field(nullable=False, index=True)
    value: float = Field(nullable=False)
    recorded_at: datetime = Field(default_factory=datetime.utcnow, nullable=False, index=True)
    tags: dict = Field(default_factory=dict, sa_column=Column(JSON))

    pass


class MedicalRecord(TimestampMixin, SQLModel, table=True):
    __tablename__ = "medical_records"

    id: Optional[int] = Field(default=None, primary_key=True)
    pet_id: int = Field(foreign_key="pets.id", nullable=False, index=True)
    record_type: str = Field(nullable=False, index=True)
    title: str = Field(nullable=False)
    description: Optional[str] = Field(default=None)
    scheduled_at: Optional[datetime] = Field(default=None, index=True)
    status: str = Field(default="scheduled", nullable=False)
    attachments: dict = Field(default_factory=dict, sa_column=Column(JSON))
    
    pass

# Define relationships after classes are declared to avoid forward reference issues
SensorReading.device = relationship("Device")
SensorReading.pet = relationship("Pet")
MedicalRecord.pet = relationship("Pet", back_populates="medical_records")

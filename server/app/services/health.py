from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Iterable, Optional

from sqlmodel import Session, select

from ..models import MedicalRecord, SensorReading


class HealthService:
    def __init__(self, session: Session):
        self.session = session

    def ingest_reading(
        self,
        *,
        device_id: int,
        metric: str,
        value: float,
        recorded_at: Optional[datetime] = None,
        pet_id: Optional[int] = None,
        tags: Optional[dict] = None,
    ) -> SensorReading:
        reading = SensorReading(
            device_id=device_id,
            metric=metric,
            value=value,
            recorded_at=recorded_at or datetime.now(timezone.utc),
            pet_id=pet_id,
            tags=tags or {},
        )
        self.session.add(reading)
        self.session.commit()
        self.session.refresh(reading)
        return reading

    def query_readings(self, *, pet_id: int, metric: str, range_hours: int) -> Iterable[SensorReading]:
        cutoff = datetime.now(timezone.utc) - timedelta(hours=range_hours)
        query = (
            select(SensorReading)
            .where(SensorReading.pet_id == pet_id, SensorReading.metric == metric, SensorReading.recorded_at >= cutoff)
            .order_by(SensorReading.recorded_at)
        )
        return self.session.exec(query).all()

    def add_medical_record(
        self,
        *,
        pet_id: int,
        record_type: str,
        title: str,
        description: Optional[str],
        scheduled_at: Optional[datetime],
        status: str,
        attachments: Optional[dict],
    ) -> MedicalRecord:
        record = MedicalRecord(
            pet_id=pet_id,
            record_type=record_type,
            title=title,
            description=description,
            scheduled_at=scheduled_at,
            status=status,
            attachments=attachments or {},
        )
        self.session.add(record)
        self.session.commit()
        self.session.refresh(record)
        return record

    def list_medical_records(self, pet_id: int) -> Iterable[MedicalRecord]:
        return self.session.exec(select(MedicalRecord).where(MedicalRecord.pet_id == pet_id)).all()


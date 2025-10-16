from __future__ import annotations

from fastapi import APIRouter, Depends

from ..api.deps import get_current_user, get_db
from ..schemas.common import ApiResponse
from ..schemas.health import MedicalRecordCreate, MedicalRecordOut, SensorReadingCreate, SensorReadingOut
from ..services.health import HealthService
from ..services.pets import PetService

router = APIRouter(prefix="/metrics", tags=["metrics"])


@router.post("/ingest", response_model=ApiResponse[SensorReadingOut])
def ingest_reading(payload: SensorReadingCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = HealthService(db)
    reading = service.ingest_reading(
        device_id=payload.device_id,
        metric=payload.metric,
        value=payload.value,
        recorded_at=payload.recorded_at,
        pet_id=payload.pet_id,
        tags=payload.tags,
    )
    return ApiResponse(data=reading)


@router.get("/pets/{pet_id}", response_model=ApiResponse[list[SensorReadingOut]])
def get_pet_metrics(pet_id: int, metric: str, range: str = "7d", db=Depends(get_db), current_user=Depends(get_current_user)):
    hours_lookup = {"7d": 24 * 7, "30d": 24 * 30, "1d": 24}
    range_hours = hours_lookup.get(range, 24 * 7)
    service = HealthService(db)
    readings = service.query_readings(pet_id=pet_id, metric=metric, range_hours=range_hours)
    return ApiResponse(data=list(readings))


@router.post("/pets/{pet_id}/medical-records", response_model=ApiResponse[MedicalRecordOut])
def create_medical_record(pet_id: int, payload: MedicalRecordCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    pet_service = PetService(db)
    pet_service._get_owned_pet(pet_id, current_user.id)  # noqa: SLF001
    health_service = HealthService(db)
    record = health_service.add_medical_record(
        pet_id=pet_id,
        record_type=payload.record_type,
        title=payload.title,
        description=payload.description,
        scheduled_at=payload.scheduled_at,
        status=payload.status,
        attachments=payload.attachments,
    )
    return ApiResponse(data=record)


@router.get("/pets/{pet_id}/medical-records", response_model=ApiResponse[list[MedicalRecordOut]])
def list_medical_records(pet_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    pet_service = PetService(db)
    pet_service._get_owned_pet(pet_id, current_user.id)  # noqa: SLF001
    health_service = HealthService(db)
    records = health_service.list_medical_records(pet_id)
    return ApiResponse(data=list(records))

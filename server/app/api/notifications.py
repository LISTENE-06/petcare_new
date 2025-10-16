from __future__ import annotations

from fastapi import APIRouter, Depends

from ..api.deps import get_current_user, get_db
from ..schemas.common import ApiResponse
from ..schemas.notification import DeviceTokenRegister, NotificationPreferenceCreate, NotificationPreferenceOut
from ..services.notifications import NotificationService

router = APIRouter(prefix="/notifications", tags=["notifications"])


@router.get("/", response_model=ApiResponse[list[NotificationPreferenceOut]])
def list_preferences(db=Depends(get_db), current_user=Depends(get_current_user)):
    service = NotificationService(db)
    prefs = service.get_preferences(current_user.id)
    return ApiResponse(data=list(prefs))


@router.post("/", response_model=ApiResponse[NotificationPreferenceOut])
def upsert_preference(payload: NotificationPreferenceCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = NotificationService(db)
    pref = service.upsert_preference(
        user_id=current_user.id,
        channel=payload.channel,
        quiet_hours=payload.quiet_hours,
        thresholds=payload.thresholds,
        enabled=payload.enabled,
    )
    return ApiResponse(data=pref)


@router.post("/device-token", response_model=ApiResponse[dict])
def register_device_token(payload: DeviceTokenRegister, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = NotificationService(db)
    token = service.register_device_token(user_id=current_user.id, platform=payload.platform, token=payload.token)
    return ApiResponse(data={"id": token.id, "platform": token.platform, "token": token.token})


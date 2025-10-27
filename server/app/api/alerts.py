from __future__ import annotations

from fastapi import APIRouter, Depends

from ..api.deps import get_current_user, get_db
from ..schemas.alert import AlertAckResponse, AlertBase
from ..schemas.common import ApiResponse
from ..services.alerts import AlertService

router = APIRouter(prefix="/alerts", tags=["alerts"])


@router.get("/", response_model=ApiResponse[list[AlertBase]])
def list_alerts(status: str | None = None, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = AlertService(db)
    alerts = service.list_alerts(current_user.id, status=status)
    return ApiResponse(data=list(alerts))


@router.post("/{alert_id}/ack", response_model=ApiResponse[AlertAckResponse])
def acknowledge_alert(alert_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = AlertService(db)
    alert = service.acknowledge_alert(alert_id, current_user.id)
    return ApiResponse(data=alert)


@router.post("/{alert_id}/ignore", response_model=ApiResponse[AlertAckResponse])
def ignore_alert(alert_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = AlertService(db)
    alert = service.ignore_alert(alert_id, current_user.id)
    return ApiResponse(data=alert)


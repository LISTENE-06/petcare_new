from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, status

from ..api.deps import get_current_user, get_db
from ..models import Command
from ..schemas.common import ApiResponse, Message
from ..schemas.device import (
    CommandCreate,
    DeviceBase,
    DeviceBindRequest,
    DeviceShadowSchema,
    DeviceShadowUpdate,
    FeedCommand,
)
from ..services.devices import DeviceService

router = APIRouter(prefix="/devices", tags=["devices"])


@router.post("/bind", response_model=ApiResponse[DeviceBase], status_code=status.HTTP_201_CREATED)
def bind_device(payload: DeviceBindRequest, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    device = service.bind_device(owner_id=current_user.id, sn=payload.sn, name=payload.name, room=payload.room)
    return ApiResponse(data=device)


@router.get("/", response_model=ApiResponse[list[DeviceBase]])
def list_devices(db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    devices = service.list_devices(current_user.id)
    return ApiResponse(data=list(devices))


@router.get("/{device_id}/shadow", response_model=ApiResponse[DeviceShadowSchema])
def get_shadow(device_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    shadow = service.get_shadow(device_id, current_user.id)
    return ApiResponse(data=shadow)


@router.put("/{device_id}/shadow", response_model=ApiResponse[DeviceShadowSchema])
def update_shadow(device_id: int, payload: DeviceShadowUpdate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    shadow = service.update_shadow(device_id, current_user.id, payload.desired)
    return ApiResponse(data=shadow)


@router.post("/{device_id}/commands/feed", response_model=ApiResponse[CommandCreate])
def feed_now(device_id: int, payload: FeedCommand, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    command = service.create_command(
        device_id=device_id,
        owner_id=current_user.id,
        command_type="feed",
        payload=payload.model_dump(),
        correlation_id=None,
    )
    return ApiResponse(data=CommandCreate(command_type=command.command_type, payload=command.payload))


@router.post("/{device_id}/commands", response_model=ApiResponse[CommandCreate])
def create_command(device_id: int, payload: CommandCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    command = service.create_command(
        device_id=device_id,
        owner_id=current_user.id,
        command_type=payload.command_type,
        payload=payload.payload,
        correlation_id=payload.idempotency_key,
    )
    return ApiResponse(data=CommandCreate(command_type=command.command_type, payload=command.payload))


@router.get("/{device_id}/commands", response_model=ApiResponse[list[dict]])
def list_commands(device_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = DeviceService(db)
    commands = service.list_commands(device_id, current_user.id)
    return ApiResponse(
        data=[
            {
                "id": command.id,
                "type": command.command_type,
                "status": command.status,
                "issued_at": command.issued_at,
                "acknowledged_at": command.acknowledged_at,
                "payload": command.payload,
            }
            for command in commands
        ]
    )

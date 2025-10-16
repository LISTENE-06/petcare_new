from __future__ import annotations

from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class DeviceBase(BaseModel):
    id: int
    sn: str
    name: str
    room: Optional[str]
    status: str
    last_seen: Optional[datetime]

    class Config:
        from_attributes = True


class DeviceCreate(BaseModel):
    sn: str
    name: str
    room: Optional[str] = None


class DeviceShadowSchema(BaseModel):
    desired: dict
    reported: dict
    version: int

    class Config:
        from_attributes = True


class DeviceShadowUpdate(BaseModel):
    desired: dict


class DeviceBindRequest(BaseModel):
    sn: str
    name: str
    room: Optional[str] = None
    verification_code: Optional[str] = None


class CommandCreate(BaseModel):
    command_type: str
    payload: dict
    idempotency_key: Optional[str] = None


class FeedCommand(BaseModel):
    grams: int
    channel: Optional[int] = 1

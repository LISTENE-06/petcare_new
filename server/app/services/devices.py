from __future__ import annotations

from datetime import datetime
from typing import Iterable, Optional

from fastapi import HTTPException, status
from sqlmodel import Session, select

from ..models import Command, Device, DeviceShadow, PetDevice


class DeviceService:
    def __init__(self, session: Session):
        self.session = session

    def bind_device(self, *, owner_id: int, sn: str, name: str, room: Optional[str] = None) -> Device:
        existing = self.session.exec(select(Device).where(Device.sn == sn)).first()
        if existing and existing.owner_id != owner_id:
            raise HTTPException(status_code=status.HTTP_409_CONFLICT, detail="Device already bound by another account")
        device = existing or Device(sn=sn, owner_id=owner_id, name=name, room=room, status="offline")
        device.name = name
        device.room = room
        if device.shadow is None:
            device.shadow = DeviceShadow(desired={}, reported={})
        self.session.add(device)
        self.session.commit()
        self.session.refresh(device)
        return device

    def list_devices(self, owner_id: int) -> Iterable[Device]:
        return self.session.exec(select(Device).where(Device.owner_id == owner_id)).all()

    def update_shadow(self, device_id: int, owner_id: int, desired: dict) -> DeviceShadow:
        device = self._get_owned_device(device_id, owner_id)
        if device.shadow is None:
            device.shadow = DeviceShadow(device_id=device.id, desired={}, reported={})
        device.shadow.desired.update(desired)
        device.shadow.version += 1
        device.touch()
        self.session.add(device.shadow)
        self.session.commit()
        self.session.refresh(device.shadow)
        return device.shadow

    def get_shadow(self, device_id: int, owner_id: int) -> DeviceShadow:
        device = self._get_owned_device(device_id, owner_id)
        if not device.shadow:
            device.shadow = DeviceShadow(device_id=device.id, desired={}, reported={})
            self.session.add(device.shadow)
            self.session.commit()
            self.session.refresh(device.shadow)
        return device.shadow

    def create_command(
        self,
        *,
        device_id: int,
        owner_id: int,
        command_type: str,
        payload: dict,
        correlation_id: Optional[str] = None,
    ) -> Command:
        device = self._get_owned_device(device_id, owner_id)
        if correlation_id:
            existing = self.session.exec(select(Command).where(Command.correlation_id == correlation_id)).first()
            if existing:
                return existing
        command = Command(
            device_id=device.id,
            command_type=command_type,
            payload=payload,
            status="pending",
            correlation_id=correlation_id,
        )
        self.session.add(command)
        device.touch()
        self.session.commit()
        self.session.refresh(command)
        return command

    def list_commands(self, device_id: int, owner_id: int) -> Iterable[Command]:
        device = self._get_owned_device(device_id, owner_id)
        return self.session.exec(select(Command).where(Command.device_id == device.id).order_by(Command.created_at.desc())).all()

    def attach_pet(self, device_id: int, pet_id: int, owner_id: int, is_primary: bool = True) -> PetDevice:
        device = self._get_owned_device(device_id, owner_id)
        mapping = self.session.exec(
            select(PetDevice).where(PetDevice.device_id == device.id, PetDevice.pet_id == pet_id)
        ).first()
        if mapping:
            mapping.is_primary = is_primary
        else:
            mapping = PetDevice(device_id=device.id, pet_id=pet_id, is_primary=is_primary)
        self.session.add(mapping)
        self.session.commit()
        self.session.refresh(mapping)
        return mapping

    def _get_owned_device(self, device_id: int, owner_id: int) -> Device:
        device = self.session.get(Device, device_id)
        if not device or device.owner_id != owner_id:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Device not found")
        return device

    def record_heartbeat(self, sn: str, status: str = "online") -> None:
        device = self.session.exec(select(Device).where(Device.sn == sn)).first()
        if not device:
            return
        device.status = status
        device.last_seen = datetime.utcnow()
        self.session.add(device)
        self.session.commit()


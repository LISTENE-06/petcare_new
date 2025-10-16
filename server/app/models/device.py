from __future__ import annotations

from datetime import datetime
from typing import Optional

from sqlalchemy.orm import relationship
from sqlmodel import Column, Field, JSON, Relationship, SQLModel

from .base import TimestampMixin
from .user import User


class Device(TimestampMixin, SQLModel, table=True):
    __tablename__ = "devices"

    id: Optional[int] = Field(default=None, primary_key=True)
    sn: str = Field(nullable=False, unique=True, index=True)
    name: str = Field(nullable=False)
    room: Optional[str] = Field(default=None)
    status: str = Field(default="offline", nullable=False, index=True)
    last_seen: Optional[datetime] = Field(default=None, index=True)
    owner_id: int = Field(foreign_key="users.id", nullable=False, index=True)

    owner: User = Relationship(back_populates="devices")
    pass


class DeviceShadow(TimestampMixin, SQLModel, table=True):
    __tablename__ = "device_shadows"

    id: Optional[int] = Field(default=None, primary_key=True)
    device_id: int = Field(foreign_key="devices.id", nullable=False, unique=True)
    desired: dict = Field(default_factory=dict, sa_column=Column(JSON))
    reported: dict = Field(default_factory=dict, sa_column=Column(JSON))
    version: int = Field(default=1, nullable=False)

    pass


class PetDevice(SQLModel, table=True):
    __tablename__ = "pet_devices"

    id: Optional[int] = Field(default=None, primary_key=True)
    pet_id: int = Field(foreign_key="pets.id", nullable=False, index=True)
    device_id: int = Field(foreign_key="devices.id", nullable=False, index=True)
    is_primary: bool = Field(default=True, nullable=False)

    pass


class DeviceToken(TimestampMixin, SQLModel, table=True):
    __tablename__ = "device_tokens"

    id: Optional[int] = Field(default=None, primary_key=True)
    user_id: int = Field(foreign_key="users.id", nullable=False, index=True)
    platform: str = Field(nullable=False)
    token: str = Field(nullable=False, unique=True)
    last_registered_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)

    user: User = Relationship()

# Define one-to-one shadow relationship after both classes are declared
Device.shadow = relationship("DeviceShadow", back_populates="device", uselist=False)
DeviceShadow.device = relationship("Device", back_populates="shadow")
Device.pets = relationship("PetDevice", back_populates="device")
Device.commands = relationship("Command", back_populates="device")
PetDevice.pet = relationship("Pet", back_populates="devices")
PetDevice.device = relationship("Device", back_populates="pets")

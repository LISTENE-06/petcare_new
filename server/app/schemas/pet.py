from __future__ import annotations

from datetime import date, datetime
from typing import Optional

from pydantic import BaseModel


class PetBase(BaseModel):
    id: int
    name: str
    species: str
    breed: Optional[str]
    sex: Optional[str]
    dob: Optional[date]
    neutered: Optional[bool]
    microchip_id: Optional[str]
    avatar: Optional[str]
    notes: Optional[str]
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class PetCreate(BaseModel):
    name: str
    species: str
    breed: Optional[str] = None
    sex: Optional[str] = None
    dob: Optional[date] = None
    neutered: Optional[bool] = None
    microchip_id: Optional[str] = None
    avatar: Optional[str] = None
    notes: Optional[str] = None


class PetUpdate(PetCreate):
    pass


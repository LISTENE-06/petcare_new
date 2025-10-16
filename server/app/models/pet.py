from __future__ import annotations

from datetime import date
from typing import Optional

from sqlalchemy.orm import relationship
from sqlmodel import Field, Relationship, SQLModel

from .base import TimestampMixin
from .user import User


class Pet(TimestampMixin, SQLModel, table=True):
    __tablename__ = "pets"

    id: Optional[int] = Field(default=None, primary_key=True)
    owner_id: int = Field(foreign_key="users.id", nullable=False, index=True)
    name: str = Field(nullable=False)
    species: str = Field(nullable=False)
    breed: Optional[str] = Field(default=None)
    sex: Optional[str] = Field(default=None)
    dob: Optional[date] = Field(default=None)
    neutered: Optional[bool] = Field(default=None)
    microchip_id: Optional[str] = Field(default=None)
    avatar: Optional[str] = Field(default=None)
    notes: Optional[str] = Field(default=None)

    owner: User = Relationship(back_populates="pets")
    pass
Pet.devices = relationship("PetDevice", back_populates="pet")
Pet.feeding_plans = relationship("FeedingPlan", back_populates="pet")
Pet.medical_records = relationship("MedicalRecord", back_populates="pet")


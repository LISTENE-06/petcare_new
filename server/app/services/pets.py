from __future__ import annotations

from typing import Iterable

from fastapi import HTTPException, status
from sqlmodel import Session, select

from ..models import MedicalRecord, Pet


class PetService:
    def __init__(self, session: Session):
        self.session = session

    def create_pet(self, owner_id: int, data: dict) -> Pet:
        pet = Pet(owner_id=owner_id, **data)
        self.session.add(pet)
        self.session.commit()
        self.session.refresh(pet)
        return pet

    def update_pet(self, pet_id: int, owner_id: int, data: dict) -> Pet:
        pet = self._get_owned_pet(pet_id, owner_id)
        for field, value in data.items():
            if value is not None:
                setattr(pet, field, value)
        self.session.add(pet)
        self.session.commit()
        self.session.refresh(pet)
        return pet

    def delete_pet(self, pet_id: int, owner_id: int) -> None:
        pet = self._get_owned_pet(pet_id, owner_id)
        self.session.delete(pet)
        self.session.commit()

    def list_pets(self, owner_id: int) -> Iterable[Pet]:
        return self.session.exec(select(Pet).where(Pet.owner_id == owner_id)).all()

    def _get_owned_pet(self, pet_id: int, owner_id: int) -> Pet:
        pet = self.session.get(Pet, pet_id)
        if not pet or pet.owner_id != owner_id:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Pet not found")
        return pet

    def list_medical_records(self, pet_id: int, owner_id: int) -> Iterable[MedicalRecord]:
        pet = self._get_owned_pet(pet_id, owner_id)
        return self.session.exec(select(MedicalRecord).where(MedicalRecord.pet_id == pet.id)).all()


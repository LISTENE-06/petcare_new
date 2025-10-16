from __future__ import annotations

from fastapi import APIRouter, Depends

from ..api.deps import get_current_user, get_db
from ..schemas.common import ApiResponse, Message
from ..schemas.pet import PetBase, PetCreate, PetUpdate
from ..services.pets import PetService

router = APIRouter(prefix="/pets", tags=["pets"])


@router.post("/", response_model=ApiResponse[PetBase])
def create_pet(payload: PetCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = PetService(db)
    pet = service.create_pet(current_user.id, payload.model_dump())
    return ApiResponse(data=pet)


@router.get("/", response_model=ApiResponse[list[PetBase]])
def list_pets(db=Depends(get_db), current_user=Depends(get_current_user)):
    service = PetService(db)
    pets = service.list_pets(current_user.id)
    return ApiResponse(data=list(pets))


@router.get("/{pet_id}", response_model=ApiResponse[PetBase])
def get_pet(pet_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = PetService(db)
    pet = service._get_owned_pet(pet_id, current_user.id)  # noqa: SLF001
    return ApiResponse(data=pet)


@router.put("/{pet_id}", response_model=ApiResponse[PetBase])
def update_pet(pet_id: int, payload: PetUpdate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = PetService(db)
    pet = service.update_pet(pet_id, current_user.id, payload.model_dump(exclude_unset=True))
    return ApiResponse(data=pet)


@router.delete("/{pet_id}", response_model=Message)
def delete_pet(pet_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = PetService(db)
    service.delete_pet(pet_id, current_user.id)
    return Message(message="Deleted")


from __future__ import annotations

from fastapi import APIRouter, Depends

from ..api.deps import get_current_user, get_db
from ..schemas.common import ApiResponse, Message
from ..schemas.rule import RuleCreate, RuleOut
from ..services.rules import RuleService

router = APIRouter(prefix="/rules", tags=["rules"])


@router.get("/", response_model=ApiResponse[list[RuleOut]])
def list_rules(db=Depends(get_db), current_user=Depends(get_current_user)):
    service = RuleService(db)
    rules = service.list_rules()
    return ApiResponse(data=list(rules))


@router.post("/", response_model=ApiResponse[RuleOut])
def create_rule(payload: RuleCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = RuleService(db)
    rule = service.create_rule(payload.model_dump())
    return ApiResponse(data=rule)


@router.put("/{rule_id}", response_model=ApiResponse[RuleOut])
def update_rule(rule_id: int, payload: RuleCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = RuleService(db)
    rule = service.update_rule(rule_id, payload.model_dump())
    return ApiResponse(data=rule)


@router.delete("/{rule_id}", response_model=Message)
def delete_rule(rule_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = RuleService(db)
    service.delete_rule(rule_id)
    return Message(message="Deleted")


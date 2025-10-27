from __future__ import annotations

from fastapi import APIRouter, Depends, HTTPException, status

from ..api.deps import get_current_user, get_db
from ..schemas.common import ApiResponse, Message
from ..schemas.feeding import FeedingPlanBase, FeedingPlanCreate, FeedingPlanUpdate, FeedingTaskBase
from ..services.feeding import FeedingService

router = APIRouter(prefix="/feeding-plans", tags=["feeding"])


@router.post("/", response_model=ApiResponse[FeedingPlanBase], status_code=status.HTTP_201_CREATED)
def create_plan(payload: FeedingPlanCreate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    plan = service.create_plan(
        owner_id=current_user.id,
        pet_id=payload.pet_id,
        device_id=payload.device_id,
        plan_name=payload.plan_name,
        cron_expr=payload.cron_expr,
        slots=[slot.model_dump() for slot in payload.slots],
        grams=payload.grams,
        feed_type=payload.feed_type,
        enabled=payload.enabled,
        timezone_name=payload.timezone,
    )
    return ApiResponse(data=plan)


@router.get("/", response_model=ApiResponse[list[FeedingPlanBase]])
def list_plans(db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    plans = service.list_plans(current_user.id)
    return ApiResponse(data=list(plans))


@router.put("/{plan_id}", response_model=ApiResponse[FeedingPlanBase])
def update_plan(plan_id: int, payload: FeedingPlanUpdate, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    plan = service.update_plan(plan_id, current_user.id, payload.model_dump(exclude_unset=True))
    return ApiResponse(data=plan)


@router.delete("/{plan_id}", response_model=Message)
def delete_plan(plan_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    service.delete_plan(plan_id, current_user.id)
    return Message(message="Deleted")


@router.get("/{plan_id}/tasks", response_model=ApiResponse[list[FeedingTaskBase]])
def list_tasks(plan_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    plan = service._get_owned_plan(plan_id, current_user.id)  # noqa: SLF001
    return ApiResponse(data=list(plan.tasks))


@router.post("/{plan_id}/simulate", response_model=ApiResponse[list[str]])
def simulate_plan(plan_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    plan = service._get_owned_plan(plan_id, current_user.id)  # noqa: SLF001
    schedule = service.simulate_plan(plan)
    return ApiResponse(data=[timestamp.isoformat() for timestamp in schedule])


@router.post("/{plan_id}/skip", response_model=Message)
def skip_next(plan_id: int, db=Depends(get_db), current_user=Depends(get_current_user)):
    service = FeedingService(db)
    service.skip_next(plan_id, current_user.id)
    return Message(message="Skipped next feeding")


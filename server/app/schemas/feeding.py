from __future__ import annotations

from datetime import datetime
from typing import List, Optional

from pydantic import BaseModel


class FeedingSlot(BaseModel):
    weekday: Optional[int] = None  # 0=Mon
    time: str
    grams: int
    type: str = "regular"


class FeedingPlanBase(BaseModel):
    id: int
    pet_id: int
    device_id: int
    plan_name: str
    cron_expr: Optional[str]
    slots: List[FeedingSlot]
    grams: int
    feed_type: str
    enabled: bool
    timezone: str
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


class FeedingPlanCreate(BaseModel):
    pet_id: int
    device_id: int
    plan_name: str
    cron_expr: Optional[str] = None
    slots: List[FeedingSlot] = []
    grams: int
    feed_type: str = "dry_food"
    enabled: bool = True
    timezone: str = "UTC"


class FeedingPlanUpdate(BaseModel):
    plan_name: Optional[str] = None
    cron_expr: Optional[str] = None
    slots: Optional[List[FeedingSlot]] = None
    grams: Optional[int] = None
    feed_type: Optional[str] = None
    enabled: Optional[bool] = None
    timezone: Optional[str] = None


class FeedingTaskBase(BaseModel):
    id: int
    plan_id: int
    scheduled_at: datetime
    status: str
    result: Optional[str]
    command_id: Optional[int]
    executed_at: Optional[datetime]
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


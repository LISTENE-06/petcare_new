from __future__ import annotations

from datetime import datetime
from typing import List, Optional

from sqlalchemy.orm import relationship
from sqlmodel import Column, Field, JSON, Relationship, SQLModel

from .base import TimestampMixin


class FeedingPlan(TimestampMixin, SQLModel, table=True):
    __tablename__ = "feeding_plans"

    id: Optional[int] = Field(default=None, primary_key=True)
    pet_id: int = Field(foreign_key="pets.id", nullable=False, index=True)
    device_id: int = Field(foreign_key="devices.id", nullable=False, index=True)
    plan_name: str = Field(nullable=False)
    cron_expr: Optional[str] = Field(default=None)
    slots: List[dict] = Field(default_factory=list, sa_column=Column(JSON))
    grams: int = Field(default=0, nullable=False)
    feed_type: str = Field(default="dry_food", nullable=False)
    enabled: bool = Field(default=True, nullable=False)
    timezone: str = Field(default="UTC", nullable=False)

    pass


class FeedingTask(TimestampMixin, SQLModel, table=True):
    __tablename__ = "feeding_tasks"

    id: Optional[int] = Field(default=None, primary_key=True)
    plan_id: int = Field(foreign_key="feeding_plans.id", nullable=False, index=True)
    scheduled_at: datetime = Field(nullable=False, index=True)
    status: str = Field(default="scheduled", nullable=False, index=True)
    result: Optional[str] = Field(default=None)
    command_id: Optional[int] = Field(default=None, foreign_key="commands.id", nullable=True)
    executed_at: Optional[datetime] = Field(default=None)

    pass

# Define relationships after models are declared to avoid forward reference issues
FeedingPlan.pet = relationship("Pet", back_populates="feeding_plans")
FeedingPlan.device = relationship("Device")
FeedingPlan.tasks = relationship("FeedingTask", back_populates="plan")

# Link Command to FeedingTask after both classes are defined
from .command import Command  # late import to avoid circulars
Command.feeding_task = relationship("FeedingTask", back_populates="command", uselist=False)
FeedingTask.command = relationship("Command", back_populates="feeding_task", uselist=False)
FeedingTask.plan = relationship("FeedingPlan", back_populates="tasks")

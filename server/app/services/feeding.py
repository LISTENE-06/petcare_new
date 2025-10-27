from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Iterable, Optional

from fastapi import HTTPException, status
from sqlmodel import Session, select

from ..models import Command, Device, FeedingPlan, FeedingTask, Pet
from .devices import DeviceService


class FeedingService:
    def __init__(self, session: Session):
        self.session = session
        self.device_service = DeviceService(session)

    def create_plan(
        self,
        *,
        owner_id: int,
        pet_id: int,
        device_id: int,
        plan_name: str,
        cron_expr: Optional[str],
        slots: list[dict],
        grams: int,
        feed_type: str,
        enabled: bool,
        timezone_name: str,
    ) -> FeedingPlan:
        pet = self._get_owned_pet(pet_id, owner_id)
        device = self.device_service._get_owned_device(device_id, owner_id)
        plan = FeedingPlan(
            pet_id=pet.id,
            device_id=device.id,
            plan_name=plan_name,
            cron_expr=cron_expr,
            slots=slots,
            grams=grams,
            feed_type=feed_type,
            enabled=enabled,
            timezone=timezone_name,
        )
        self.session.add(plan)
        self.session.commit()
        self.session.refresh(plan)
        return plan

    def update_plan(self, plan_id: int, owner_id: int, data: dict) -> FeedingPlan:
        plan = self._get_owned_plan(plan_id, owner_id)
        for field, value in data.items():
            if value is not None:
                setattr(plan, field, value)
        self.session.add(plan)
        self.session.commit()
        self.session.refresh(plan)
        return plan

    def delete_plan(self, plan_id: int, owner_id: int) -> None:
        plan = self._get_owned_plan(plan_id, owner_id)
        self.session.delete(plan)
        self.session.commit()

    def list_plans(self, owner_id: int) -> Iterable[FeedingPlan]:
        query = select(FeedingPlan).join(Pet).where(Pet.owner_id == owner_id)
        return self.session.exec(query).all()

    def skip_next(self, plan_id: int, owner_id: int) -> FeedingPlan:
        """Mock skip the next scheduled feeding task by marking the first future task as 'skipped'."""
        plan = self._get_owned_plan(plan_id, owner_id)
        now = datetime.now(timezone.utc)
        future_tasks = (
            self.session.exec(
                select(FeedingTask).where(FeedingTask.plan_id == plan.id, FeedingTask.scheduled_at >= now).order_by(FeedingTask.scheduled_at)
            ).all()
            or []
        )
        if future_tasks:
            task = future_tasks[0]
            task.status = "skipped"
            task.result = "Skipped by user"
            self.session.add(task)
            self.session.commit()
            self.session.refresh(task)
        return plan

    def create_task_for_plan(self, plan: FeedingPlan, scheduled_at: datetime) -> FeedingTask:
        task = FeedingTask(plan_id=plan.id, scheduled_at=scheduled_at)
        self.session.add(task)
        self.session.commit()
        self.session.refresh(task)
        return task

    def execute_task(self, task_id: int) -> FeedingTask:
        task = self.session.get(FeedingTask, task_id)
        if not task:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Task not found")
        plan = task.plan
        command = self.device_service.create_command(
            device_id=plan.device_id,
            owner_id=plan.pet.owner_id,
            command_type="feed",
            payload={"grams": plan.grams, "planId": plan.id},
            correlation_id=f"task:{task.id}",
        )
        task.status = "dispatched"
        task.command_id = command.id
        task.executed_at = datetime.now(timezone.utc)
        self.session.add(task)
        self.session.commit()
        self.session.refresh(task)
        return task

    def record_command_result(self, command: Command, success: bool, message: Optional[str] = None) -> None:
        command.status = "completed" if success else "failed"
        command.error_message = message
        command.acknowledged_at = datetime.utcnow()
        self.session.add(command)
        if command.feeding_task:
            command.feeding_task.status = "success" if success else "failed"
            command.feeding_task.result = message
            self.session.add(command.feeding_task)
        self.session.commit()

    def _get_owned_plan(self, plan_id: int, owner_id: int) -> FeedingPlan:
        plan = self.session.get(FeedingPlan, plan_id)
        if not plan or plan.pet.owner_id != owner_id:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Plan not found")
        return plan

    def _get_owned_pet(self, pet_id: int, owner_id: int) -> Pet:
        pet = self.session.get(Pet, pet_id)
        if not pet or pet.owner_id != owner_id:
            raise HTTPException(status_code=status.HTTP_404_NOT_FOUND, detail="Pet not found")
        return pet

    def simulate_plan(self, plan: FeedingPlan, horizon_hours: int = 24) -> list[datetime]:
        now = datetime.now(timezone.utc)
        schedule = []
        slots = plan.slots or []
        for slot in slots:
            time_str = slot.get("time")
            weekday = slot.get("weekday")
            if time_str:
                hour, minute = [int(x) for x in time_str.split(":")]
                candidate = now.replace(hour=hour, minute=minute, second=0, microsecond=0)
                if weekday is not None:
                    days_ahead = (weekday - candidate.weekday()) % 7
                    candidate = candidate + timedelta(days=days_ahead)
                if 0 <= (candidate - now).total_seconds() <= horizon_hours * 3600:
                    schedule.append(candidate)
        return sorted(schedule)


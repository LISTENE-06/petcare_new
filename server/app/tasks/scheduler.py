from __future__ import annotations

from datetime import datetime, timedelta, timezone
from typing import Optional

from apscheduler.schedulers.background import BackgroundScheduler
from sqlmodel import Session, select

from ..core.config import settings
from ..core.database import session_scope
from ..models import FeedingPlan, FeedingTask, SensorReading
from ..services.alerts import AlertService, RuleEngine
from ..services.devices import DeviceService
from ..services.feeding import FeedingService
from ..services.health import HealthService


class Scheduler:
    def __init__(self) -> None:
        self.scheduler = BackgroundScheduler(timezone=settings.scheduler_timezone)
        self.rule_engine = None

    def start(self) -> None:
        if not self.scheduler.running:
            self.scheduler.add_job(self.generate_feeding_tasks, "interval", minutes=15, id="generate_tasks")
            self.scheduler.add_job(self.dispatch_due_tasks, "interval", minutes=1, id="dispatch_tasks")
            self.scheduler.add_job(self.evaluate_rules, "interval", minutes=30, id="evaluate_rules")
            self.scheduler.start()

    def shutdown(self) -> None:
        if self.scheduler.running:
            self.scheduler.shutdown(wait=False)

    def generate_feeding_tasks(self) -> None:
        with session_scope() as session:
            service = FeedingService(session)
            now = datetime.now(timezone.utc)
            horizon = now + timedelta(hours=24)
            plans = session.exec(select(FeedingPlan).where(FeedingPlan.enabled == True)).all()  # noqa: E712
            for plan in plans:
                existing = session.exec(
                    select(FeedingTask)
                    .where(FeedingTask.plan_id == plan.id, FeedingTask.scheduled_at >= now, FeedingTask.scheduled_at <= horizon)
                ).all()
                scheduled_times = {task.scheduled_at for task in existing}
                for timestamp in service.simulate_plan(plan):
                    if timestamp not in scheduled_times:
                        service.create_task_for_plan(plan, timestamp)

    def dispatch_due_tasks(self) -> None:
        with session_scope() as session:
            due_tasks = session.exec(
                select(FeedingTask)
                .where(FeedingTask.status == "scheduled", FeedingTask.scheduled_at <= datetime.now(timezone.utc))
                .order_by(FeedingTask.scheduled_at)
            ).all()
            service = FeedingService(session)
            for task in due_tasks:
                service.execute_task(task.id)

    def evaluate_rules(self) -> None:
        with session_scope() as session:
            alert_service = AlertService(session)
            self.rule_engine = self.rule_engine or RuleEngine(alert_service)
            now = datetime.now(timezone.utc)
            window_start = now - timedelta(hours=settings.rules_eval_window_hours)
            readings = session.exec(select(SensorReading).where(SensorReading.recorded_at >= window_start)).all()
            readings_payload = [
                {
                    "metric": reading.metric,
                    "value": reading.value,
                    "pet_id": reading.pet_id,
                    "recorded_at": reading.recorded_at,
                }
                for reading in readings
            ]
            context = {"baseline_weight": 5.0, "intake_threshold": 30}
            self.rule_engine.evaluate(readings=readings_payload, context=context)


scheduler = Scheduler()


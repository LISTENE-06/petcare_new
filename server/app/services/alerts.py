from __future__ import annotations

from datetime import datetime
from typing import Iterable, Optional

from sqlmodel import Session, select

from ..models import Alert, Rule
from .notifications import NotificationService


class AlertService:
    def __init__(self, session: Session):
        self.session = session
        self.notification_service = NotificationService(session)

    def create_alert(
        self,
        *,
        alert_type: str,
        level: str,
        message: str,
        device_id: Optional[int] = None,
        pet_id: Optional[int] = None,
        extra: Optional[dict] = None,
    ) -> Alert:
        alert = Alert(
            alert_type=alert_type,
            level=level,
            message=message,
            device_id=device_id,
            pet_id=pet_id,
            extra=extra or {},
        )
        self.session.add(alert)
        self.session.commit()
        self.session.refresh(alert)
        self.notification_service.notify_alert(alert)
        return alert

    def list_alerts(self, owner_id: int, status: Optional[str] = None) -> Iterable[Alert]:
        query = select(Alert).where(Alert.status != "deleted")
        if status:
            query = query.where(Alert.status == status)
        return self.session.exec(query.order_by(Alert.triggered_at.desc())).all()

    def acknowledge_alert(self, alert_id: int, owner_id: int) -> Alert:
        alert = self.session.get(Alert, alert_id)
        if not alert:
            raise ValueError("Alert not found")
        alert.status = "acknowledged"
        alert.acknowledged_at = datetime.utcnow()
        self.session.add(alert)
        self.session.commit()
        self.session.refresh(alert)
        return alert

    def ignore_alert(self, alert_id: int, owner_id: int) -> Alert:
        """Mock ignore alert by marking status as 'deleted'."""
        alert = self.session.get(Alert, alert_id)
        if not alert:
            raise ValueError("Alert not found")
        alert.status = "deleted"
        alert.acknowledged_at = datetime.utcnow()
        self.session.add(alert)
        self.session.commit()
        self.session.refresh(alert)
        return alert

    def load_rules(self) -> Iterable[Rule]:
        return self.session.exec(select(Rule).where(Rule.enabled == True)).all()  # noqa: E712


class RuleEngine:
    def __init__(self, alert_service: AlertService):
        self.alert_service = alert_service

    def evaluate(self, *, readings: list[dict], context: dict) -> None:
        for reading in readings:
            metric = reading.get("metric")
            value = reading.get("value")
            pet_id = reading.get("pet_id")
            if metric == "weight" and value is not None:
                baseline = context.get("baseline_weight")
                if baseline and abs(value - baseline) / baseline > 0.1:
                    level = "warning" if value > baseline else "critical"
                    message = f"Pet weight changed more than 10%: {value:.1f}kg"
                    self.alert_service.create_alert(
                        alert_type="weight_change",
                        level=level,
                        message=message,
                        pet_id=pet_id,
                        extra={"baseline": baseline, "current": value},
                    )
            if metric == "intake" and value is not None:
                threshold = context.get("intake_threshold", 20)
                if value < threshold:
                    self.alert_service.create_alert(
                        alert_type="intake_drop",
                        level="warning",
                        message=f"Feeding intake dropped to {value}g",
                        pet_id=pet_id,
                    )

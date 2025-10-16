from __future__ import annotations

import logging
from typing import Optional

from sqlmodel import Session, select

from ..models import Alert, DeviceToken, NotificationPreference, User

logger = logging.getLogger(__name__)


class NotificationService:
    def __init__(self, session: Session):
        self.session = session

    def upsert_preference(
        self,
        *,
        user_id: int,
        channel: str,
        quiet_hours: Optional[str],
        thresholds: dict,
        enabled: bool,
    ) -> NotificationPreference:
        pref = self.session.exec(
            select(NotificationPreference).where(NotificationPreference.user_id == user_id, NotificationPreference.channel == channel)
        ).first()
        if not pref:
            pref = NotificationPreference(user_id=user_id, channel=channel)
        pref.quiet_hours = quiet_hours
        pref.thresholds = thresholds
        pref.enabled = enabled
        self.session.add(pref)
        self.session.commit()
        self.session.refresh(pref)
        return pref

    def get_preferences(self, user_id: int):
        return self.session.exec(select(NotificationPreference).where(NotificationPreference.user_id == user_id)).all()

    def register_device_token(self, *, user_id: int, platform: str, token: str) -> DeviceToken:
        existing = self.session.exec(select(DeviceToken).where(DeviceToken.token == token)).first()
        if existing:
            existing.platform = platform
            existing.user_id = user_id
            self.session.add(existing)
            self.session.commit()
            self.session.refresh(existing)
            return existing
        device_token = DeviceToken(user_id=user_id, platform=platform, token=token)
        self.session.add(device_token)
        self.session.commit()
        self.session.refresh(device_token)
        return device_token

    def notify_alert(self, alert: Alert) -> None:
        user = self._resolve_user(alert)
        if not user:
            return
        logger.info("Notify user %s about alert %s: %s", user.id, alert.alert_type, alert.message)

    def _resolve_user(self, alert: Alert) -> Optional[User]:
        if alert.pet and alert.pet.owner:
            return alert.pet.owner
        if alert.device and alert.device.owner:
            return alert.device.owner
        return None


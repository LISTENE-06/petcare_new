from __future__ import annotations

from datetime import date, datetime, timedelta

from sqlmodel import Session, select

from ..core.security import hash_password
from ..models import (
    Alert,
    Device,
    DeviceShadow,
    DeviceToken,
    FeedingPlan,
    FeedingTask,
    MedicalRecord,
    NotificationPreference,
    Pet,
    PetDevice,
    Rule,
    SensorReading,
    User,
)


def seed_demo_data(session: Session) -> None:
    """Ensure demo accounts and associated sample data exist."""
    now = datetime.utcnow()
    password_hash = hash_password("ChangeMe!123")

    primary_user = session.exec(select(User).where(User.email == "demo@petcare.test")).first()
    if primary_user:
        primary_user.full_name = "Demo User"
        primary_user.hashed_password = password_hash
    else:
        primary_user = User(
            email="demo@petcare.test",
            hashed_password=password_hash,
            full_name="Demo User",
        )
        session.add(primary_user)
    caregiver_user = session.exec(select(User).where(User.email == "caregiver@petcare.test")).first()
    if caregiver_user:
        caregiver_user.full_name = "Care Giver"
        caregiver_user.hashed_password = password_hash
    else:
        caregiver_user = User(
            email="caregiver@petcare.test",
            hashed_password=password_hash,
            full_name="Care Giver",
        )
        session.add(caregiver_user)
    session.commit()
    session.refresh(primary_user)
    session.refresh(caregiver_user)

    # Avoid duplicating demo dataset if pets already exist for the demo user.
    if session.exec(select(Pet).where(Pet.owner_id == primary_user.id)).first():
        return

    pets = [
        Pet(
            owner_id=primary_user.id,
            name="Milo",
            species="cat",
            breed="British Shorthair",
            sex="male",
            dob=date(2020, 5, 4),
            neutered=True,
            notes="Prefers smaller evening meals and warmed water.",
        ),
        Pet(
            owner_id=primary_user.id,
            name="Nova",
            species="dog",
            breed="Border Collie",
            sex="female",
            dob=date(2021, 1, 12),
            neutered=False,
            notes="Active agility trainee with higher protein intake.",
        ),
    ]
    session.add_all(pets)
    session.commit()
    for pet in pets:
        session.refresh(pet)

    devices = [
        Device(
            sn="SN-DEMO-001",
            name="Kitchen Feeder",
            owner_id=primary_user.id,
            room="Kitchen",
            status="online",
            last_seen=now - timedelta(minutes=2),
        ),
        Device(
            sn="SN-DEMO-002",
            name="Living Room Feeder",
            owner_id=primary_user.id,
            room="Living Room",
            status="online",
            last_seen=now - timedelta(minutes=1),
        ),
    ]
    session.add_all(devices)
    session.commit()
    for device in devices:
        session.refresh(device)

    shadows = [
        DeviceShadow(
            device_id=devices[0].id,
            desired={"mode": "schedule", "portion": 45},
            reported={"mode": "schedule", "levels": {"grain": 68, "battery": 92}},
        ),
        DeviceShadow(
            device_id=devices[1].id,
            desired={"mode": "manual"},
            reported={"mode": "manual", "levels": {"grain": 32, "battery": 88}},
        ),
    ]
    session.add_all(shadows)
    session.commit()

    session.add_all(
        [
            PetDevice(pet_id=pets[0].id, device_id=devices[0].id, is_primary=True),
            PetDevice(pet_id=pets[1].id, device_id=devices[1].id, is_primary=True),
            PetDevice(pet_id=pets[1].id, device_id=devices[0].id, is_primary=False),
        ]
    )
    session.commit()

    feeding_plans = [
        FeedingPlan(
            pet_id=pets[0].id,
            device_id=devices[0].id,
            plan_name="Milo Daily Schedule",
            cron_expr=None,
            slots=[
                {"time": "07:30", "grams": 45, "type": "regular"},
                {"time": "18:30", "grams": 45, "type": "regular"},
            ],
            grams=45,
            feed_type="dry_food",
            enabled=True,
            timezone="Asia/Shanghai",
        ),
        FeedingPlan(
            pet_id=pets[1].id,
            device_id=devices[1].id,
            plan_name="Nova Training Days",
            cron_expr=None,
            slots=[
                {"weekday": 0, "time": "08:00", "grams": 60, "type": "training"},
                {"weekday": 3, "time": "20:00", "grams": 60, "type": "training"},
            ],
            grams=60,
            feed_type="freeze_dried",
            enabled=True,
            timezone="Asia/Shanghai",
        ),
    ]
    session.add_all(feeding_plans)
    session.commit()
    for plan in feeding_plans:
        session.refresh(plan)

    tasks = [
        FeedingTask(
            plan_id=feeding_plans[0].id,
            scheduled_at=now - timedelta(hours=6),
            status="success",
            result="Dispensed 45g",
            executed_at=now - timedelta(hours=6) + timedelta(minutes=2),
        ),
        FeedingTask(
            plan_id=feeding_plans[0].id,
            scheduled_at=now + timedelta(hours=8),
            status="scheduled",
        ),
        FeedingTask(
            plan_id=feeding_plans[1].id,
            scheduled_at=now - timedelta(days=1) + timedelta(hours=3),
            status="failed",
            result="Device hopper empty",
            executed_at=now - timedelta(days=1) + timedelta(hours=3, minutes=30),
        ),
    ]
    session.add_all(tasks)
    session.commit()

    session.add_all(
        [
            MedicalRecord(
                pet_id=pets[0].id,
                record_type="vaccination",
                title="Rabies booster",
                description="Annual booster appointment with Dr. Chen.",
                scheduled_at=now + timedelta(days=20),
                status="scheduled",
            ),
            MedicalRecord(
                pet_id=pets[1].id,
                record_type="checkup",
                title="Orthopedic follow-up",
                description="Post-agility knee check and physical therapy planning.",
                scheduled_at=now - timedelta(days=15),
                status="completed",
            ),
        ]
    )
    session.commit()

    readings: list[SensorReading] = []
    for idx in range(5):
        recorded_at = now - timedelta(days=5 - idx)
        readings.append(
            SensorReading(
                device_id=devices[0].id,
                pet_id=pets[0].id,
                metric="weight",
                value=4.35 + idx * 0.05,
                recorded_at=recorded_at,
                tags={"unit": "kg"},
            )
        )
        readings.append(
            SensorReading(
                device_id=devices[0].id,
                pet_id=pets[0].id,
                metric="intake",
                value=85 + idx * 3,
                recorded_at=recorded_at,
                tags={"unit": "g"},
            )
        )
    for hour in range(6):
        readings.append(
            SensorReading(
                device_id=devices[1].id,
                pet_id=pets[1].id,
                metric="activity",
                value=60 + hour * 5,
                recorded_at=now - timedelta(hours=hour * 3),
                tags={"unit": "score"},
            )
        )
    session.add_all(readings)
    session.commit()

    session.add_all(
        [
            Alert(
                device_id=devices[0].id,
                pet_id=pets[0].id,
                alert_type="low_grain",
                level="warning",
                message="Kitchen feeder grain level dropped below 30%.",
                status="active",
                triggered_at=now - timedelta(hours=2),
            ),
            Alert(
                device_id=devices[1].id,
                pet_id=pets[1].id,
                alert_type="missed_feed",
                level="critical",
                message="Nova missed her scheduled evening meal.",
                status="resolved",
                triggered_at=now - timedelta(days=1),
                acknowledged_at=now - timedelta(days=1) + timedelta(hours=1),
            ),
        ]
    )
    session.commit()

    session.add_all(
        [
            NotificationPreference(
                user_id=primary_user.id,
                channel="push",
                quiet_hours="22:00-07:00",
                thresholds={"grain_level_warning": 30, "weight_delta": 0.25},
                enabled=True,
            ),
            NotificationPreference(
                user_id=primary_user.id,
                channel="email",
                thresholds={"weekly_digest": True},
                enabled=False,
            ),
            NotificationPreference(
                user_id=caregiver_user.id,
                channel="sms",
                quiet_hours=None,
                thresholds={"critical_alerts_only": True},
                enabled=True,
            ),
        ]
    )
    session.commit()

    session.add(
        DeviceToken(
            user_id=primary_user.id,
            platform="harmony",
            token="mock-device-token-001",
            last_registered_at=now - timedelta(minutes=5),
        )
    )
    session.commit()

    rules = [
        Rule(
            name="Weight change alert",
            scope="pet",
            config={"metric": "weight", "delta": 0.2, "window_days": 7},
            enabled=True,
        ),
        Rule(
            name="Low grain level alert",
            scope="device",
            config={"metric": "grain_level", "threshold": 30},
            enabled=True,
        ),
        Rule(
            name="Intake drop alert",
            scope="pet",
            config={"metric": "intake", "percent_drop": 20, "window_hours": 24},
            enabled=True,
        ),
    ]
    session.add_all(rules)
    session.commit()

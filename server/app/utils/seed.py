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
        primary_user.full_name = "演示用户"
        primary_user.hashed_password = password_hash
    else:
        primary_user = User(
            email="demo@petcare.test",
            hashed_password=password_hash,
            full_name="演示用户",
        )
        session.add(primary_user)
    caregiver_user = session.exec(select(User).where(User.email == "caregiver@petcare.test")).first()
    if caregiver_user:
        caregiver_user.full_name = "照护者"
        caregiver_user.hashed_password = password_hash
    else:
        caregiver_user = User(
            email="caregiver@petcare.test",
            hashed_password=password_hash,
            full_name="照护者",
        )
        session.add(caregiver_user)
    session.commit()
    session.refresh(primary_user)
    session.refresh(caregiver_user)

    # 如果已存在演示用户的宠物数据，则进行中文化更新而不是直接返回。
    existing_pets = session.exec(select(Pet).where(Pet.owner_id == primary_user.id)).all()
    if existing_pets:
        # 更新宠物信息为中文
        for pet in existing_pets:
            if pet.name == "Milo":
                pet.name = "米洛"
                pet.breed = "英国短毛猫"
                pet.notes = "偏好晚上少量进食，喜欢温水。"
            elif pet.name == "Nova":
                pet.name = "诺娃"
                pet.breed = "边境牧羊犬"
                pet.notes = "正在进行敏捷训练，需更高蛋白摄入。"
        session.commit()

        # 更新设备信息为中文
        owned_devices = session.exec(select(Device).where(Device.owner_id == primary_user.id)).all()
        for d in owned_devices:
            if d.name == "Kitchen Feeder":
                d.name = "厨房喂食器"
                d.room = "厨房"
            elif d.name == "Living Room Feeder":
                d.name = "客厅喂食器"
                d.room = "客厅"
        session.commit()

        # 更新喂食计划名称为中文
        from sqlmodel import col
        plans = session.exec(select(FeedingPlan).where(col(FeedingPlan.pet_id).in_([p.id for p in existing_pets]))).all()
        for fp in plans:
            if fp.plan_name == "Milo Daily Schedule":
                fp.plan_name = "米洛每日喂食计划"
            elif fp.plan_name == "Nova Training Days":
                fp.plan_name = "诺娃训练日喂食计划"
        session.commit()

        # 更新喂食任务结果文案为中文
        tasks = session.exec(select(FeedingTask).where(col(FeedingTask.plan_id).in_([plan.id for plan in plans]))).all()
        for t in tasks:
            if t.result == "Dispensed 45g":
                t.result = "已投喂 45 克"
            elif t.result == "Device hopper empty":
                t.result = "设备料仓为空"
        session.commit()

        # 更新医疗记录文案为中文
        med_records = session.exec(select(MedicalRecord).where(col(MedicalRecord.pet_id).in_([p.id for p in existing_pets]))).all()
        for mr in med_records:
            if mr.title == "Rabies booster":
                mr.title = "狂犬病加强针"
                if mr.description == "Annual booster appointment with Dr. Chen.":
                    mr.description = "与陈医生的年度加强针预约。"
            elif mr.title == "Orthopedic follow-up":
                mr.title = "骨科复诊"
                if mr.description == "Post-agility knee check and physical therapy planning.":
                    mr.description = "敏捷训练后的膝关节检查与康复计划。"
        session.commit()

        # 更新告警消息为中文
        alerts = session.exec(select(Alert)).all()
        for a in alerts:
            if a.message == "Kitchen feeder grain level dropped below 30%.":
                a.message = "厨房喂食器余粮低于 30%。"
            elif a.message == "Nova missed her scheduled evening meal.":
                a.message = "诺娃错过了计划中的晚餐。"
        session.commit()

        # 更新规则名称为中文
        rules = session.exec(select(Rule)).all()
        for r in rules:
            if r.name == "Weight change alert":
                r.name = "体重变化提醒"
            elif r.name == "Low grain level alert":
                r.name = "低余粮提醒"
            elif r.name == "Intake drop alert":
                r.name = "进食量下降提醒"
        session.commit()

        return

    pets = [
        Pet(
            owner_id=primary_user.id,
            name="米洛",
            species="cat",
            breed="英国短毛猫",
            sex="male",
            dob=date(2020, 5, 4),
            neutered=True,
            notes="偏好晚上少量进食，喜欢温水。",
        ),
        Pet(
            owner_id=primary_user.id,
            name="诺娃",
            species="dog",
            breed="边境牧羊犬",
            sex="female",
            dob=date(2021, 1, 12),
            neutered=False,
            notes="正在进行敏捷训练，需更高蛋白摄入。",
        ),
    ]
    session.add_all(pets)
    session.commit()
    for pet in pets:
        session.refresh(pet)

    devices = [
        Device(
            sn="SN-DEMO-001",
            name="厨房喂食器",
            owner_id=primary_user.id,
            room="厨房",
            status="online",
            last_seen=now - timedelta(minutes=2),
        ),
        Device(
            sn="SN-DEMO-002",
            name="客厅喂食器",
            owner_id=primary_user.id,
            room="客厅",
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
            plan_name="米洛每日喂食计划",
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
            plan_name="诺娃训练日喂食计划",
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
            result="已投喂 45 克",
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
            result="设备料仓为空",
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
                title="狂犬病加强针",
                description="与陈医生的年度加强针预约。",
                scheduled_at=now + timedelta(days=20),
                status="scheduled",
            ),
            MedicalRecord(
                pet_id=pets[1].id,
                record_type="checkup",
                title="骨科复诊",
                description="敏捷训练后的膝关节检查与康复计划。",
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
                message="厨房喂食器余粮低于 30%。（英文：Kitchen feeder grain level dropped below 30%.）",
                status="active",
                triggered_at=now - timedelta(hours=2),
            ),
            Alert(
                device_id=devices[1].id,
                pet_id=pets[1].id,
                alert_type="missed_feed",
                level="critical",
                message="诺娃错过了计划中的晚餐。（英文：Nova missed her scheduled evening meal.）",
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
            name="体重变化提醒",
            scope="pet",
            config={"metric": "weight", "delta": 0.2, "window_days": 7},
            enabled=True,
        ),
        Rule(
            name="低余粮提醒",
            scope="device",
            config={"metric": "grain_level", "threshold": 30},
            enabled=True,
        ),
        Rule(
            name="进食量下降提醒",
            scope="pet",
            config={"metric": "intake", "percent_drop": 20, "window_hours": 24},
            enabled=True,
        ),
    ]
    session.add_all(rules)
    session.commit()

from __future__ import annotations

from fastapi import APIRouter

from . import alerts, auth, devices, feeding, metrics, notifications, pets, rules, dashboard

api_router = APIRouter()

api_router.include_router(auth.router)
api_router.include_router(devices.router)
api_router.include_router(feeding.router)
api_router.include_router(metrics.router)
api_router.include_router(alerts.router)
api_router.include_router(pets.router)
api_router.include_router(notifications.router)
api_router.include_router(rules.router)
api_router.include_router(dashboard.router)


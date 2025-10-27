from fastapi import APIRouter, Depends
from datetime import datetime

from app.schemas.dashboard import DashboardSummaryResponse, DashboardStats

router = APIRouter(prefix="/dashboard", tags=["dashboard"])


@router.get("/summary", response_model=DashboardSummaryResponse)
def get_dashboard_summary():
    """
    Mock dashboard summary endpoint.
    Returns household name, last sync time, and key stats used by the app's dashboard.
    """
    # Mock data; in real implementation, aggregate from DB/services
    now_str = datetime.utcnow().strftime("%H:%M")
    stats = DashboardStats(
        online_devices=2,
        enabled_plans=2,
        today_fed_grams=120,
        next_feeding_time="18:30",
    )
    return DashboardSummaryResponse(
        household_name="Nova之家",
        last_sync=now_str,
        stats=stats,
    )
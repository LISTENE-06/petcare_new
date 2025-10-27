from pydantic import BaseModel
from typing import Optional


class DashboardStats(BaseModel):
    online_devices: int
    enabled_plans: int
    today_fed_grams: int
    next_feeding_time: Optional[str] = None


class DashboardSummaryResponse(BaseModel):
    household_name: str
    last_sync: str
    stats: DashboardStats
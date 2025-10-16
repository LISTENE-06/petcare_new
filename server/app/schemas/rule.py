from __future__ import annotations

from datetime import datetime
from typing import Optional

from pydantic import BaseModel


class RuleCreate(BaseModel):
    name: str
    scope: str
    config: dict
    enabled: bool = True


class RuleOut(BaseModel):
    id: int
    name: str
    scope: str
    config: dict
    enabled: bool
    created_at: datetime
    updated_at: datetime

    class Config:
        from_attributes = True


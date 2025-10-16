from __future__ import annotations

from typing import Optional

from sqlmodel import Column, Field, JSON, SQLModel

from .base import TimestampMixin


class Rule(TimestampMixin, SQLModel, table=True):
    __tablename__ = "rules"

    id: Optional[int] = Field(default=None, primary_key=True)
    name: str = Field(nullable=False)
    scope: str = Field(nullable=False, index=True)
    config: dict = Field(default_factory=dict, sa_column=Column(JSON))
    enabled: bool = Field(default=True, nullable=False)


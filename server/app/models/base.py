from __future__ import annotations

from datetime import datetime

from sqlalchemy import event
from sqlalchemy.orm import Mapper
from sqlmodel import Field, SQLModel


class TimestampMixin(SQLModel):
    created_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)
    updated_at: datetime = Field(default_factory=datetime.utcnow, nullable=False)

    def touch(self) -> None:
        self.updated_at = datetime.utcnow()


def _update_timestamp(mapper: Mapper, connection, target) -> None:  # type: ignore[no-untyped-def]
    if isinstance(target, TimestampMixin):
        target.updated_at = datetime.utcnow()


event.listen(TimestampMixin, "before_update", _update_timestamp, propagate=True)

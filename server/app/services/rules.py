from __future__ import annotations

from typing import Iterable

from sqlmodel import Session, select

from ..models import Rule


class RuleService:
    def __init__(self, session: Session):
        self.session = session

    def list_rules(self) -> Iterable[Rule]:
        return self.session.exec(select(Rule)).all()

    def create_rule(self, data: dict) -> Rule:
        rule = Rule(**data)
        self.session.add(rule)
        self.session.commit()
        self.session.refresh(rule)
        return rule

    def update_rule(self, rule_id: int, data: dict) -> Rule:
        rule = self.session.get(Rule, rule_id)
        if not rule:
            raise ValueError("Rule not found")
        for field, value in data.items():
            if value is not None:
                setattr(rule, field, value)
        self.session.add(rule)
        self.session.commit()
        self.session.refresh(rule)
        return rule

    def delete_rule(self, rule_id: int) -> None:
        rule = self.session.get(Rule, rule_id)
        if rule:
            self.session.delete(rule)
            self.session.commit()


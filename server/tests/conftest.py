import os
os.environ.setdefault('DATABASE_URL', 'sqlite://')
os.environ.setdefault('SEED_DEMO_DATA', 'false')

from fastapi.testclient import TestClient
from sqlmodel import SQLModel, Session, create_engine
from sqlalchemy.pool import StaticPool

from app.main import app
from app.api.deps import get_db
from app.tasks.scheduler import scheduler

engine = create_engine('sqlite://', connect_args={'check_same_thread': False}, poolclass=StaticPool)
SQLModel.metadata.create_all(engine)


def get_test_session():
    with Session(engine) as session:
        yield session


app.dependency_overrides[get_db] = get_test_session
scheduler.start = lambda: None  # type: ignore
scheduler.shutdown = lambda: None  # type: ignore


import pytest


@pytest.fixture
def client():
    with TestClient(app) as c:
        yield c

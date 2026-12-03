from __future__ import annotations

import shutil
import uuid
from collections.abc import AsyncGenerator, Iterator
from pathlib import Path

import pytest
from alembic import command
from alembic.config import Config
from httpx import ASGITransport, AsyncClient
from sqlalchemy import create_engine
from sqlalchemy.ext.asyncio import (
    AsyncEngine,
    AsyncSession,
    async_sessionmaker,
    create_async_engine,
)

from app.auth.service import reset_otp_rate_limits
from app.db import get_db
from app.main import create_app
from app.rate_limit import limiter


@pytest.fixture
def test_db_path() -> Iterator[Path]:
    base = Path(__file__).resolve().parents[1] / ".pytest_tmp" / uuid.uuid4().hex
    base.mkdir(parents=True, exist_ok=True)
    db_file = base / "kuralvi_test.db"
    try:
        yield db_file
    finally:
        shutil.rmtree(base, ignore_errors=True)


@pytest.fixture
async def async_engine_and_session(
    test_db_path: Path,
) -> AsyncGenerator[tuple[AsyncEngine, async_sessionmaker[AsyncSession]], None]:
    reset_otp_rate_limits()
    limiter._storage.reset()

    alembic_ini = Path(__file__).resolve().parents[1] / "alembic.ini"
    cfg = Config(str(alembic_ini))
    sync_url = f"sqlite:///{test_db_path.as_posix()}"
    cfg.set_main_option("sqlalchemy.url", sync_url)

    # Verify the real Alembic migration creates all tables + SQLite audit_log triggers.
    sync_engine = create_engine(sync_url)
    try:
        with sync_engine.begin() as conn:
            cfg.attributes["connection"] = conn
            command.upgrade(cfg, "head")
    finally:
        sync_engine.dispose()

    async_url = f"sqlite+aiosqlite:///{test_db_path.as_posix()}"
    test_engine = create_async_engine(async_url, echo=False)
    session_factory = async_sessionmaker(test_engine, expire_on_commit=False)
    try:
        yield test_engine, session_factory
    finally:
        await test_engine.dispose()
        reset_otp_rate_limits()
        limiter._storage.reset()


@pytest.fixture
async def client(
    async_engine_and_session: tuple[AsyncEngine, async_sessionmaker[AsyncSession]],
) -> AsyncGenerator[tuple[AsyncClient, async_sessionmaker[AsyncSession]], None]:
    _, session_factory = async_engine_and_session
    app = create_app()

    async def override_get_db() -> AsyncGenerator[AsyncSession, None]:
        async with session_factory() as session:
            yield session

    app.dependency_overrides[get_db] = override_get_db
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as http_client:
        yield http_client, session_factory

import pytest
from httpx import ASGITransport, AsyncClient

from app.db import engine
from app.main import app


@pytest.mark.asyncio
async def test_healthz_returns_200() -> None:
    transport = ASGITransport(app=app)
    async with AsyncClient(transport=transport, base_url="http://test") as client:
        resp = await client.get("/healthz")
    assert resp.status_code == 200
    assert resp.json() == {"status": "ok", "service": "kuralvi-server"}
    assert "X-Request-Id" in resp.headers


@pytest.mark.asyncio
async def test_readyz_warms_db() -> None:
    transport = ASGITransport(app=app)
    try:
        async with AsyncClient(transport=transport, base_url="http://test") as client:
            resp = await client.get("/readyz")
        assert resp.status_code == 200
        assert resp.json()["status"] == "ready"
    finally:
        await engine.dispose()

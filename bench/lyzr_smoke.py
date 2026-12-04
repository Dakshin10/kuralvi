"""Manual real-API smoke check for Lyzr Coordinator inference (docs/27).

Usage (requires LYZR_ENABLED=true, LYZR_API_KEY, LYZR_AGENT_ID_COORDINATOR):
    cd server && uv run python ../bench/lyzr_smoke.py
"""

from __future__ import annotations

import asyncio
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "server"))

from app.ai.guards import reset_ai_runtime_state  # noqa: E402
from app.ai.lyzr_client import LyzrClient  # noqa: E402
from app.config import get_settings  # noqa: E402


async def main() -> int:
    get_settings.cache_clear()
    settings = get_settings()
    api_key = settings.lyzr_api_key or os.getenv("LYZR_API_KEY", "")
    agent_id = settings.lyzr_agent_id_coordinator or os.getenv("LYZR_AGENT_ID_COORDINATOR", "")
    if not api_key or not agent_id:
        print(
            "LYZR_API_KEY or LYZR_AGENT_ID_COORDINATOR not set. "
            "Configure server/.env to inspect real request/response shapes."
        )
        return 1

    reset_ai_runtime_state()
    settings.lyzr_enabled = True
    settings.lyzr_api_key = api_key
    settings.lyzr_agent_id_coordinator = agent_id

    snapshot = {
        "group_id": "grp_mullai",
        "orders": [
            {
                "order_id": "ord_mullai_001",
                "product_name": "Cloth Bag",
                "quantity": 500,
                "completed_units": 340,
                "deadline": "2026-12-20",
            }
        ],
        "members": [{"member_id": "mem_jaya", "first_name": "Jaya", "daily_rate_units": 2}],
    }
    client = LyzrClient(settings=settings)
    raw, latency_ms = await client.infer(
        db=None,
        group_id="grp_mullai",
        user_id="mem_kavitha",
        session_id="smoke_session_01",
        message=json.dumps(
            {"question": "Suggest a plan to meet the deadline.", "snapshot": snapshot},
            ensure_ascii=False,
        ),
        system_prompt_variables={"group_id": "grp_mullai", "role": "leader"},
    )
    print(f"Lyzr response ({latency_ms} ms):")
    print(raw)
    return 0


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))

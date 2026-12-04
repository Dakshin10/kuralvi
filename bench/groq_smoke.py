"""Manual real-API smoke check for Groq LLM extraction, explanation & Whisper STT.

Usage (requires GROQ_API_KEY in environment or server/.env):
    cd server && uv run python ../bench/groq_smoke.py
"""

from __future__ import annotations

import asyncio
import json
import os
import sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
sys.path.insert(0, str(ROOT / "server"))

from app.ai.groq_client import GroqGateway  # noqa: E402
from app.ai.guards import reset_ai_runtime_state  # noqa: E402
from app.config import get_settings  # noqa: E402


async def main() -> int:
    get_settings.cache_clear()
    settings = get_settings()
    if not settings.groq_api_key and not os.getenv("GROQ_API_KEY"):
        print("GROQ_API_KEY not set. Export GROQ_API_KEY or configure server/.env to run.")
        return 1

    reset_ai_runtime_state()
    gw = GroqGateway(settings=settings)
    print(f"Testing Groq models: primary={gw.models[0]}, fallback={gw.models[-1]}")
    extracted = await gw.extract_nlu(
        db=None,
        group_id="grp_smoke",
        utterance="500 பை ஆர்டர் 20 நாள் ஒரு பை 100 ரூபாய்",
        lang_hint="ta",
    )
    print("Extract:", json.dumps(extracted, ensure_ascii=False, indent=2))

    explained, model, ms = await gw.explain_text(
        db=None,
        group_id="grp_smoke",
        text="120 bags x 70 rupees = 8400 rupees.",
        language="ta",
    )
    print(f"Explain ({model}, {ms}ms): {explained}")
    return 0


if __name__ == "__main__":
    raise SystemExit(asyncio.run(main()))

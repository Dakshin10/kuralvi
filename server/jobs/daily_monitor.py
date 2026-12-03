from __future__ import annotations

import asyncio

from app.db import async_session_factory
from app.jobs.daily_monitor import run_daily_monitor


async def main() -> dict[str, object]:
    async with async_session_factory() as session:
        return await run_daily_monitor(session)


if __name__ == "__main__":
    summary = asyncio.run(main())
    print(summary)

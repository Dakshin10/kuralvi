import uuid
from collections.abc import AsyncIterator, Awaitable, Callable
from contextlib import asynccontextmanager

import structlog
from fastapi import FastAPI, Request, Response, status
from fastapi.middleware.cors import CORSMiddleware
from fastapi.responses import JSONResponse
from slowapi import Limiter, _rate_limit_exceeded_handler
from slowapi.errors import RateLimitExceeded
from slowapi.util import get_remote_address

from app.config import get_settings
from app.db import check_db_ready, engine
from app.observability import configure_logging, get_logger

configure_logging()
logger = get_logger(__name__)
limiter = Limiter(key_func=get_remote_address)


@asynccontextmanager
async def lifespan(_app: FastAPI) -> AsyncIterator[None]:
    logger.info("server_starting")
    yield
    await engine.dispose()
    logger.info("server_stopped")


def create_app() -> FastAPI:
    settings = get_settings()

    app = FastAPI(
        title="Kuralvi API",
        version="0.1.0",
        description=(
            "Offline-first, voice-first agentic assistant for SHG order fulfilment and pay."
        ),
        lifespan=lifespan,
    )

    app.state.limiter = limiter
    app.add_exception_handler(RateLimitExceeded, _rate_limit_exceeded_handler)

    app.add_middleware(
        CORSMiddleware,
        allow_origins=settings.cors_origin_list,
        allow_credentials=True,
        allow_methods=["*"],
        allow_headers=["*"],
    )

    @app.middleware("http")
    async def request_id_middleware(
        request: Request,
        call_next: Callable[[Request], Awaitable[Response]],
    ) -> Response:
        req_id = request.headers.get("X-Request-Id") or f"req_{uuid.uuid4().hex[:12]}"
        structlog.contextvars.clear_contextvars()
        structlog.contextvars.bind_contextvars(request_id=req_id, route=request.url.path)
        response = await call_next(request)
        response.headers["X-Request-Id"] = req_id
        return response

    @app.get("/healthz", tags=["ops"])
    async def healthz() -> dict[str, str]:
        return {"status": "ok", "service": "kuralvi-server"}

    @app.get("/readyz", tags=["ops"])
    async def readyz() -> JSONResponse:
        try:
            await check_db_ready()
            return JSONResponse({"status": "ready", "db": "ok"})
        except Exception as exc:
            logger.error("readyz_db_failed", error=str(exc))
            return JSONResponse(
                {"status": "not_ready", "db": "error"},
                status_code=status.HTTP_503_SERVICE_UNAVAILABLE,
            )

    return app


app = create_app()

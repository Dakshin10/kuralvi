from __future__ import annotations

from typing import Any

from pydantic import BaseModel, Field


class AiExtractIn(BaseModel):
    utterance: str = Field(min_length=1, max_length=2000)
    lang_hint: str = Field(default="ta", max_length=16)
    expected_intents: list[str] = Field(default_factory=list)
    context: dict[str, Any] = Field(default_factory=dict)


class AiExtractOut(BaseModel):
    intent: str
    confidence: float
    slots: dict[str, Any]
    missing: list[str]
    provider: str
    latency_ms: int


class AiExplainIn(BaseModel):
    text: str = Field(min_length=1, max_length=2000)
    language: str = Field(default="ta", max_length=16)


class AiExplainOut(BaseModel):
    text: str
    ai_explanation: bool
    fallback: bool
    provider: str
    latency_ms: int


class SpeechSttOut(BaseModel):
    transcript: str
    confidence: float
    provider: str
    latency_ms: int


class AiChatIn(BaseModel):
    message: str = Field(min_length=1, max_length=2000)
    session_id: str | None = Field(default=None, max_length=128)


class AiChatOut(BaseModel):
    answer_ta: str
    answer_en: str
    citations: list[str]
    suggest_plan: dict[str, Any] | None = None
    proposal_id: str | None = None
    provider: str
    latency_ms: int


class AiAnnouncementDraftIn(BaseModel):
    topic: str = Field(min_length=1, max_length=500)


class AiAnnouncementDraftOut(BaseModel):
    text_ta: str
    text_en: str
    provider: str
    latency_ms: int

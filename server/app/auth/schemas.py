from __future__ import annotations

from pydantic import BaseModel, Field


class OtpRequestPayload(BaseModel):
    phone_e164: str = Field(min_length=8, max_length=24)
    app_version: str | None = Field(default=None, max_length=32)


class OtpRequestResponse(BaseModel):
    status: str
    phone_e164: str
    mode: str
    disclaimer: str
    demo_otp: str
    expires_in_seconds: int


class OtpVerifyPayload(BaseModel):
    phone_e164: str = Field(min_length=8, max_length=24)
    otp: str = Field(min_length=4, max_length=12)
    device_id: str = Field(min_length=1, max_length=64)
    app_version: str | None = Field(default=None, max_length=32)


class RefreshPayload(BaseModel):
    refresh_token: str = Field(min_length=10, max_length=256)
    device_id: str = Field(min_length=1, max_length=64)
    app_version: str | None = Field(default=None, max_length=32)


class AuthTokensResponse(BaseModel):
    access_token: str
    refresh_token: str
    token_type: str = "Bearer"
    expires_in_seconds: int
    profile_id: str
    group_id: str
    role: str
    device_id: str
    mode: str = "Simulated"


class DeviceRegisterPayload(BaseModel):
    device_id: str = Field(min_length=1, max_length=64)
    app_version: str = Field(min_length=1, max_length=32)
    profile_ids: list[str] = Field(default_factory=list, max_length=20)


class DeviceRegisterResponse(BaseModel):
    device_id: str
    group_id: str
    app_version: str
    profile_ids: list[str]
    registered_at: int

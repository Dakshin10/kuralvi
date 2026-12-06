import {
  ApiError,
  type AiAnnouncementDraftDto,
  type AiChatResultDto,
  type ApiErrorEnvelope,
  type AuthTokensResultDto,
  type DashboardActivityItemDto,
  type DashboardAnnouncementDto,
  type DashboardLedgersDto,
  type DashboardMemberItemDto,
  type DashboardOrderDetailDto,
  type DashboardOrderSummaryDto,
  type DashboardSummaryDto,
  type LedgerVerifyDto,
  type OrderLedgerDto,
  type OtpRequestResultDto,
  type PayoutBatchDto,
} from './types';

export interface DashboardApiClient {
  requestOtp(phoneE164: string): Promise<OtpRequestResultDto>;
  verifyOtp(params: {
    phoneE164: string;
    otp: string;
    deviceId: string;
  }): Promise<AuthTokensResultDto>;
  getSummary(): Promise<DashboardSummaryDto>;
  getOrders(): Promise<DashboardOrderSummaryDto[]>;
  getOrderDetail(orderId: string): Promise<DashboardOrderDetailDto>;
  getMembers(): Promise<DashboardMemberItemDto[]>;
  getLedgers(): Promise<DashboardLedgersDto>;
  getOrderLedger(orderId: string): Promise<OrderLedgerDto>;
  verifyLedger(ledgerId: string, idempotencyKey?: string): Promise<LedgerVerifyDto>;
  releasePayout(ledgerId: string, idempotencyKey?: string): Promise<PayoutBatchDto>;
  getAuditLog(): Promise<DashboardActivityItemDto[]>;
  getAnnouncements(): Promise<DashboardAnnouncementDto[]>;
  createAnnouncement(params: {
    textTa: string;
    textEn: string;
    idempotencyKey?: string;
  }): Promise<DashboardAnnouncementDto>;
  aiChat(params: {
    message: string;
    sessionId?: string;
    idempotencyKey?: string;
  }): Promise<AiChatResultDto>;
  draftAnnouncement(params: {
    topic: string;
    idempotencyKey?: string;
  }): Promise<AiAnnouncementDraftDto>;
}

function makeId(prefix: string): string {
  const rand =
    typeof crypto !== 'undefined' && typeof crypto.randomUUID === 'function'
      ? crypto.randomUUID().slice(0, 12)
      : `${Date.now()}_${Math.random().toString(36).slice(2, 8)}`;
  return `${prefix}_${rand}`;
}

export class HttpDashboardApiClient implements DashboardApiClient {
  private readonly baseUrl: string;
  private readonly getAccessToken: () => string | null;
  private readonly appVersion: string;

  constructor(params: {
    baseUrl: string;
    getAccessToken: () => string | null;
    appVersion?: string;
  }) {
    this.baseUrl = params.baseUrl.replace(/\/+$/, '');
    this.getAccessToken = params.getAccessToken;
    this.appVersion = params.appVersion ?? '0.1.0';
  }

  private async request<T>(
    path: string,
    options: {
      method?: 'GET' | 'POST';
      body?: unknown;
      idempotencyKey?: string;
      requireIdempotency?: boolean;
    } = {},
  ): Promise<T> {
    const method = options.method ?? 'GET';
    const headers: Record<string, string> = {
      'Content-Type': 'application/json',
      'X-App-Version': this.appVersion,
      'X-Request-Id': makeId('req'),
    };
    const token = this.getAccessToken();
    if (token) {
      headers.Authorization = `Bearer ${token}`;
    }
    if (options.requireIdempotency || options.idempotencyKey) {
      headers['Idempotency-Key'] = options.idempotencyKey ?? makeId('web_idem');
    }

    let response: Response;
    try {
      response = await fetch(`${this.baseUrl}${path}`, {
        method,
        headers,
        body: options.body !== undefined ? JSON.stringify(options.body) : undefined,
      });
    } catch (err) {
      throw new ApiError({
        code: 'NETWORK_ERROR',
        message: err instanceof Error ? err.message : 'Network request failed',
        messageTa: 'இணைய இணைப்பு தோல்வியடைந்தது. மீண்டும் முயற்சிக்கவும்.',
        statusCode: 0,
        retryable: true,
      });
    }

    const text = await response.text();
    let parsed: unknown = null;
    if (text) {
      try {
        parsed = JSON.parse(text);
      } catch {
        parsed = null;
      }
    }

    if (!response.ok) {
      const envelope = (parsed ?? {}) as ApiErrorEnvelope;
      const errObj = envelope.error;
      throw new ApiError({
        code: errObj?.code ?? `HTTP_${response.status}`,
        message: errObj?.message ?? response.statusText ?? 'Request failed',
        messageTa:
          errObj?.message_ta ??
          'கோரிக்கையை நிறைவேற்ற முடியவில்லை. மீண்டும் முயற்சிக்கவும்.',
        statusCode: response.status,
        retryable: errObj?.retryable ?? response.status >= 500,
        requestId: errObj?.request_id,
        details: errObj?.details,
      });
    }

    return parsed as T;
  }

  requestOtp(phoneE164: string): Promise<OtpRequestResultDto> {
    return this.request<OtpRequestResultDto>('/v1/auth/otp/request', {
      method: 'POST',
      body: { phone_e164: phoneE164 },
    });
  }

  verifyOtp(params: {
    phoneE164: string;
    otp: string;
    deviceId: string;
  }): Promise<AuthTokensResultDto> {
    return this.request<AuthTokensResultDto>('/v1/auth/otp/verify', {
      method: 'POST',
      body: {
        phone_e164: params.phoneE164,
        otp: params.otp,
        device_id: params.deviceId,
      },
    });
  }

  getSummary(): Promise<DashboardSummaryDto> {
    return this.request<DashboardSummaryDto>('/v1/dashboard/summary');
  }

  async getOrders(): Promise<DashboardOrderSummaryDto[]> {
    const res = await this.request<{ items: DashboardOrderSummaryDto[] }>(
      '/v1/dashboard/orders',
    );
    return res.items ?? [];
  }

  getOrderDetail(orderId: string): Promise<DashboardOrderDetailDto> {
    return this.request<DashboardOrderDetailDto>(`/v1/dashboard/orders/${orderId}`);
  }

  async getMembers(): Promise<DashboardMemberItemDto[]> {
    const res = await this.request<{ items: DashboardMemberItemDto[] }>(
      '/v1/dashboard/members',
    );
    return res.items ?? [];
  }

  getLedgers(): Promise<DashboardLedgersDto> {
    return this.request<DashboardLedgersDto>('/v1/dashboard/ledgers');
  }

  getOrderLedger(orderId: string): Promise<OrderLedgerDto> {
    return this.request<OrderLedgerDto>(`/v1/orders/${orderId}/ledger`);
  }

  verifyLedger(ledgerId: string, idempotencyKey?: string): Promise<LedgerVerifyDto> {
    return this.request<LedgerVerifyDto>(`/v1/ledgers/${ledgerId}/verify`, {
      method: 'POST',
      requireIdempotency: true,
      idempotencyKey,
    });
  }

  releasePayout(ledgerId: string, idempotencyKey?: string): Promise<PayoutBatchDto> {
    return this.request<PayoutBatchDto>(`/v1/ledgers/${ledgerId}/release`, {
      method: 'POST',
      requireIdempotency: true,
      idempotencyKey,
    });
  }

  async getAuditLog(): Promise<DashboardActivityItemDto[]> {
    const res = await this.request<{ items: DashboardActivityItemDto[] }>(
      '/v1/dashboard/audit',
    );
    return res.items ?? [];
  }

  async getAnnouncements(): Promise<DashboardAnnouncementDto[]> {
    const res = await this.request<{ items: DashboardAnnouncementDto[] }>(
      '/v1/dashboard/announcements',
    );
    return res.items ?? [];
  }

  createAnnouncement(params: {
    textTa: string;
    textEn: string;
    idempotencyKey?: string;
  }): Promise<DashboardAnnouncementDto> {
    return this.request<DashboardAnnouncementDto>('/v1/dashboard/announcements', {
      method: 'POST',
      requireIdempotency: true,
      idempotencyKey: params.idempotencyKey,
      body: {
        text_ta: params.textTa,
        text_en: params.textEn,
      },
    });
  }

  aiChat(params: {
    message: string;
    sessionId?: string;
    idempotencyKey?: string;
  }): Promise<AiChatResultDto> {
    return this.request<AiChatResultDto>('/v1/ai/chat', {
      method: 'POST',
      requireIdempotency: true,
      idempotencyKey: params.idempotencyKey,
      body: {
        message: params.message,
        ...(params.sessionId ? { session_id: params.sessionId } : {}),
      },
    });
  }

  draftAnnouncement(params: {
    topic: string;
    idempotencyKey?: string;
  }): Promise<AiAnnouncementDraftDto> {
    return this.request<AiAnnouncementDraftDto>('/v1/ai/draft-announcement', {
      method: 'POST',
      requireIdempotency: true,
      idempotencyKey: params.idempotencyKey,
      body: {
        topic: params.topic,
      },
    });
  }
}

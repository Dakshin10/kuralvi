import { QueryClientProvider } from '@tanstack/react-query';
import { render, screen, waitFor } from '@testing-library/react';
import userEvent from '@testing-library/user-event';
import { MemoryRouter } from 'react-router-dom';
import { beforeEach, describe, expect, it } from 'vitest';
import demoWorld from '../../../shared/fixtures/demo_world.json';
import { AppRoutes } from './App';
import { createAppQueryClient } from './api/queryClient';
import type { DashboardApiClient } from './api/client';
import type {
  AiAnnouncementDraftDto,
  AiChatResultDto,
  AuthTokensResultDto,
  DashboardActivityItemDto,
  DashboardAnnouncementDto,
  DashboardLedgersDto,
  DashboardMemberItemDto,
  DashboardOrderDetailDto,
  DashboardOrderSummaryDto,
  DashboardSummaryDto,
  LedgerVerifyDto,
  OrderLedgerDto,
  OtpRequestResultDto,
  PayoutBatchDto,
} from './api/types';
import { AppProvider, type WebAuthSession } from './context/AppContext';

function loadDemoMembersCount(): number {
  return demoWorld.members.length;
}

class FakeDashboardApiClient implements DashboardApiClient {
  summaryCalls = 0;
  cloudAiConsented = true;
  ledgerVerified = false;
  quorumAllowed = false;
  releasedBatch: PayoutBatchDto | null = null;
  providerToReturn: 'lyzr' | 'groq' | 'static' = 'lyzr';

  constructor(
    private readonly demoMembersCount: number,
    private readonly behindMemberName: string,
  ) {}

  async requestOtp(phoneE164: string): Promise<OtpRequestResultDto> {
    return {
      status: 'sent',
      phone_e164: phoneE164,
      mode: 'Simulated',
      disclaimer: 'Simulated OTP — SMS not sent',
      demo_otp: '123456',
      expires_in_seconds: 300,
    };
  }

  async verifyOtp(params: {
    phoneE164: string;
    otp: string;
    deviceId: string;
  }): Promise<AuthTokensResultDto> {
    const isOp = params.phoneE164.endsWith('1014');
    return {
      access_token: 'jwt_test',
      refresh_token: 'ref_test',
      token_type: 'Bearer',
      expires_in_seconds: 900,
      profile_id: isOp ? 'mem_selvi' : 'mem_kavitha',
      group_id: 'grp_mullai',
      role: isOp ? 'operator' : 'leader',
      device_id: params.deviceId,
      mode: 'Simulated',
    };
  }

  async getSummary(): Promise<DashboardSummaryDto> {
    this.summaryCalls += 1;
    const rows = Array.from({ length: this.demoMembersCount }, (_, i) => ({
      member_id: i === 3 ? 'mem_jaya' : `mem_${i}`,
      display_name: i === 3 ? this.behindMemberName : `Member ${i}`,
      display_name_ta: i === 3 ? 'ஜெயா' : `உறுப்பினர் ${i}`,
      order_id: 'ord_mullai_001',
      product_name: 'Canvas Shopping Bag',
      assigned_units: 40,
      completed_units: i === 3 ? 10 : 28,
      daily_rate_units: 2,
      remaining_units: i === 3 ? 30 : 12,
      days_remaining: 12,
      eta_days: i === 3 ? 24 : 5,
      risk: i === 3 ? 'behind' : 'on_track',
    }));

    return {
      group: {
        id: 'grp_mullai',
        name: 'Mullai SHG',
        village: 'Vellalur',
        district: 'Coimbatore',
        language: 'ta',
        cloud_ai_consented: this.cloudAiConsented,
      },
      kpis: {
        active_orders_count: 1,
        group_progress_pct: 68,
        total_earnings_month_paise: 3500000,
        pending_payments_paise: 840000,
      },
      production_progress: rows,
      recent_activity: [
        {
          id: 'aud_1',
          at: 1700000000000,
          actor_profile_id: 'mem_kavitha',
          actor_name: 'Kavitha',
          actor_kind: 'human',
          action: 'approve_allocation',
          entity: 'order',
          entity_id: 'ord_mullai_001',
          after_json: '{"version":1}',
        },
      ],
      agent_inbox: [
        {
          id: 'prop_1',
          order_id: 'ord_mullai_001',
          kind: 'reassignment',
          status: 'pending',
          reason_ta: 'ஜெயா பின்தங்கியுள்ளார்',
          reason_en: 'Jaya is behind schedule (+12u to Lakshmi)',
          created_at: 1700000000000,
        },
      ],
      last_synced_at_ms: 1700000005000,
      server_time_ms: 1700000010000,
    };
  }

  async getOrders(): Promise<DashboardOrderSummaryDto[]> {
    return [
      {
        id: 'ord_mullai_001',
        product_name: 'Canvas Shopping Bag',
        product_name_ta: 'துணிப் பை',
        quantity: 500,
        completed_units: 340,
        progress_pct: 68,
        order_value_paise: 5000000,
        rate_paise_per_unit: 7000,
        buyer_name: 'Coimbatore Co-op',
        deadline: '2026-12-20',
        status: 'inProgress',
        created_at: 1700000000000,
      },
    ];
  }

  async getOrderDetail(): Promise<DashboardOrderDetailDto> {
    return {
      order: {
        id: 'ord_mullai_001',
        product_name: 'Canvas Shopping Bag',
        product_name_ta: 'துணிப் பை',
        quantity: 500,
        completed_units: 340,
        progress_pct: 68,
        order_value_paise: 5000000,
        rate_paise_per_unit: 7000,
        buyer_name: 'Coimbatore Co-op',
        deadline: '2026-12-20',
        status: 'inProgress',
        created_at: 1700000000000,
      },
      materials_paise: 1200000,
      other_expenses_paise: 300000,
      days_elapsed: 8,
      days_remaining: 12,
      allocation_versions: [
        {
          version: 1,
          created_at: 1700000000000,
          approved_by_name: 'Kavitha',
          lines: [
            {
              member_id: 'mem_jaya',
              member_name: 'Jaya',
              units: 40,
              prev_units: null,
              delta: 0,
              reason_en: 'Baseline capacity',
              reason_ta: 'அடிப்படைத் திறன்',
            },
          ],
        },
        {
          version: 2,
          created_at: 1700000100000,
          approved_by_name: 'Kavitha',
          lines: [
            {
              member_id: 'mem_jaya',
              member_name: 'Jaya',
              units: 28,
              prev_units: 40,
              delta: -12,
              reason_en: 'Reassigned to meet deadline',
              reason_ta: 'மறு ஒதுக்கீடு',
            },
          ],
        },
      ],
      daily_progress: [
        { work_date: '2026-12-01', daily_units: 120, cumulative_units: 120 },
        { work_date: '2026-12-08', daily_units: 220, cumulative_units: 340 },
      ],
      member_progress: [
        {
          member_id: 'mem_jaya',
          display_name: 'Jaya',
          display_name_ta: 'ஜெயா',
          order_id: 'ord_mullai_001',
          product_name: 'Canvas Shopping Bag',
          assigned_units: 40,
          completed_units: 10,
          daily_rate_units: 2,
          remaining_units: 30,
          days_remaining: 12,
          eta_days: 24,
          risk: 'behind',
        },
      ],
      activity: [],
    };
  }

  async getMembers(): Promise<DashboardMemberItemDto[]> {
    return [
      {
        id: 'mem_kavitha',
        display_name: 'Kavitha',
        display_name_ta: 'கவிதா',
        role: 'leader',
        daily_rate_units: 2,
        active: true,
        assigned_units: 40,
        completed_units: 30,
        total_earned_paise: 210000,
        cloud_ai_consented: true,
        last_seen_at: 1700000005000,
      },
    ];
  }

  async getLedgers(): Promise<DashboardLedgersDto> {
    return {
      disclaimer: 'Simulated — no real money moved.',
      items: [
        {
          ledger_id: 'led_1',
          order_id: 'ord_mullai_001',
          product_name: 'Canvas Shopping Bag',
          status: this.ledgerVerified ? 'verified' : 'published',
          verified: this.ledgerVerified,
          device_result_hash: 'sha256:aaa111',
          server_result_hash: this.ledgerVerified ? 'sha256:aaa111' : null,
          waterfall: {
            order_value_paise: 5000000,
            materials_paise: 1200000,
            other_expenses_paise: 300000,
            group_fund_paise: 0,
            leader_stipend_paise: 0,
            pool_paise: 3500000,
          },
          total_gross_paise: 3500000,
          total_net_paise: 3500000,
          residual_to_fund_paise: 0,
          quorum: {
            allowed: this.quorumAllowed && this.ledgerVerified,
            effective_acks: this.quorumAllowed ? 8 : 5,
            required_acks: 8,
            members_with_lines: 15,
            leader_approved: true,
            second_approver_approved: this.quorumAllowed,
            dispute_window_closed: this.quorumAllowed,
            open_disputes: 0,
            missing:
              this.quorumAllowed && this.ledgerVerified
                ? []
                : ['second_approver', 'member_acks: 5/8'],
          },
          payout_batch: this.releasedBatch,
        },
      ],
    };
  }

  async getOrderLedger(): Promise<OrderLedgerDto> {
    return {
      ledger_id: 'led_1',
      order_id: 'ord_mullai_001',
      status: 'published',
      rule_version: 1,
      verified: true,
      pool_paise: 3500000,
      total_gross_paise: 3500000,
      total_net_paise: 3500000,
      residual_to_fund_paise: 0,
      device_result_hash: 'sha256:aaa111',
      server_result_hash: 'sha256:aaa111',
      published_at: 1700000000000,
      dispute_window_ends_at: null,
      lines: [],
      disputes: [],
      quorum: null,
      disclaimer: 'Simulated — no real money moved.',
    };
  }

  async verifyLedger(ledgerId: string): Promise<LedgerVerifyDto> {
    this.ledgerVerified = true;
    return {
      ledger_id: ledgerId,
      order_id: 'ord_mullai_001',
      verified: true,
      status: 'verified',
      rule_version: 1,
      pool_paise: 3500000,
      total_gross_paise: 3500000,
      total_net_paise: 3500000,
      residual_to_fund_paise: 0,
      device_result_hash: 'sha256:aaa111',
      server_result_hash: 'sha256:aaa111',
    };
  }

  async releasePayout(ledgerId: string, idempotencyKey = 'idem_1'): Promise<PayoutBatchDto> {
    const batch: PayoutBatchDto = {
      batch_id: 'pb_sim_1',
      ledger_id: ledgerId,
      status: 'done',
      provider: 'SIMULATED_UPI',
      idempotency_key: idempotencyKey,
      disclaimer: 'Simulated — no real money moved.',
      txns: [
        {
          id: 'pt_1',
          member_id: 'mem_meena',
          amount_paise: 840000,
          status: 'done',
          provider_ref: 'SIM_UPI_9988',
          attempts: 1,
          last_error: null,
          receipt_spoken_at: null,
        },
      ],
    };
    this.releasedBatch = batch;
    return batch;
  }

  async getAuditLog(): Promise<DashboardActivityItemDto[]> {
    return [
      {
        id: 'aud_1',
        at: 1700000000000,
        actor_profile_id: 'mem_kavitha',
        actor_name: 'Kavitha',
        actor_kind: 'human',
        action: 'approve_allocation',
        entity: 'order',
        entity_id: 'ord_mullai_001',
        after_json: '{"version":1}',
      },
    ];
  }

  async getAnnouncements(): Promise<DashboardAnnouncementDto[]> {
    return [];
  }

  async createAnnouncement(params: {
    textTa: string;
    textEn: string;
  }): Promise<DashboardAnnouncementDto> {
    return {
      id: 'ann_1',
      author_profile_id: 'mem_kavitha',
      text_ta: params.textTa,
      text_en: params.textEn,
      created_at: 1700000000000,
    };
  }

  async aiChat(): Promise<AiChatResultDto> {
    return {
      answer_ta: '340 / 500 பைகள் முடிந்துள்ளது.',
      answer_en: '340 of 500 bags finished; reassign 12 units from Jaya.',
      citations: ['ord_mullai_001'],
      suggest_plan: { order_id: 'ord_mullai_001' },
      proposal_id: 'prop_ai_99',
      provider: this.providerToReturn,
      latency_ms: 210,
    };
  }

  async draftAnnouncement(params: { topic: string }): Promise<AiAnnouncementDraftDto> {
    return {
      text_ta: `${params.topic} அறிவிப்பு`,
      text_en: `Announcement: ${params.topic}`,
      provider: 'groq',
      latency_ms: 120,
    };
  }
}

function renderTestApp(options: {
  apiClient: DashboardApiClient;
  initialRoute?: string;
  initialSession?: WebAuthSession | null;
  pollingIntervalMs?: number;
}) {
  const queryClient = createAppQueryClient();
  return render(
    <QueryClientProvider client={queryClient}>
      <AppProvider
        apiClient={options.apiClient}
        initialSession={options.initialSession ?? null}
        pollingIntervalMs={options.pollingIntervalMs ?? 60000}
      >
        <MemoryRouter initialEntries={[options.initialRoute ?? '/login']}>
          <AppRoutes />
        </MemoryRouter>
      </AppProvider>
    </QueryClientProvider>,
  );
}

describe('Kuralvi React Web Dashboard', () => {
  beforeEach(() => {
    window.sessionStorage.clear();
  });

  it('W01-W11 full desktop flow: login, polling, seed parity, AI rail, W04/W06/W07/W08/W10/W11', async () => {
    const user = userEvent.setup();
    const demoMembersCount = loadDemoMembersCount();
    const fakeApi = new FakeDashboardApiClient(demoMembersCount, 'Jaya');

    renderTestApp({
      apiClient: fakeApi,
      initialRoute: '/login',
      pollingIntervalMs: 120,
    });

    // W01: Simulated OTP login
    expect(screen.getByTestId('w01-simulated-otp-banner')).toBeInTheDocument();
    await user.click(screen.getByTestId('w01-request-otp-btn'));
    await user.click(screen.getByTestId('w01-verify-btn'));

    // W02: KPIs, 15-member seed parity (68%, Jaya), and auto-polling
    await waitFor(() => {
      expect(screen.getByText('68%')).toBeInTheDocument();
    });
    expect(screen.getAllByText('Jaya').length).toBeGreaterThanOrEqual(1);
    expect(screen.getByText('15 assignments')).toBeInTheDocument();
    await waitFor(
      () => {
        expect(fakeApi.summaryCalls).toBeGreaterThanOrEqual(2);
      },
      { timeout: 1500 },
    );

    // W09: AI Coordinator drawer -> chip -> Lyzr footer + Send to phone + Groq fallback
    await user.click(screen.getByTestId('w09-fab-toggle'));
    await user.click(screen.getByText('Suggest a plan to meet the deadline.'));
    await waitFor(() => {
      expect(screen.getByTestId('w09-provider-footer')).toHaveTextContent(
        'Kuralvi AI - Lyzr',
      );
    });
    const sendPhoneBtn = screen.getByRole('button', {
      name: /Send to leader's phone for approval/i,
    });
    await user.click(sendPhoneBtn);
    expect(screen.getByText("Sent to leader's phone")).toBeInTheDocument();

    fakeApi.providerToReturn = 'groq';
    await user.click(screen.getByText('How is our current order progressing?'));
    await waitFor(() => {
      expect(screen.getByTestId('w09-provider-footer')).toHaveTextContent(
        'Groq (fallback)',
      );
    });

    // W03 -> W04 Order Detail + Allocation delta + Progress chart
    await user.click(screen.getByRole('button', { name: 'Close AI Coordinator' }));
    await user.click(screen.getByRole('link', { name: /Clients & Orders/i }));
    await waitFor(() => {
      expect(screen.getAllByText('Canvas Shopping Bag').length).toBeGreaterThanOrEqual(1);
    });
    await waitFor(() => {
      expect(screen.getByRole('button', { name: 'Open full order' })).toBeInTheDocument();
    });
    await user.click(screen.getByRole('button', { name: 'Open full order' }));
    await waitFor(() => {
      expect(screen.getByRole('tab', { name: 'Allocation' })).toBeInTheDocument();
    });
    await user.click(screen.getByRole('tab', { name: 'Allocation' }));
    expect(screen.getByText('-12')).toBeInTheDocument();
    await user.click(screen.getByRole('tab', { name: 'Progress' }));
    expect(
      screen.getByText(/Completed \(Green\) vs Forecast \(Amber\) vs Target \(Red\)/i),
    ).toBeInTheDocument();

    // W05 Members
    await user.click(screen.getByRole('link', { name: /Members & Work/i }));
    await waitFor(() => {
      expect(screen.getByRole('heading', { name: 'Members & Work' })).toBeInTheDocument();
    });
    expect(screen.queryByText(/\+919000/)).not.toBeInTheDocument();

    // W06 Finance waterfall + Verify button
    await user.click(screen.getByRole('link', { name: /Payments & Ledger/i }));
    await waitFor(() => {
      expect(screen.getByTestId('w06-verification-badge')).toHaveTextContent(
        'Unverified / Mismatch',
      );
    });
    await user.click(screen.getByTestId('w06-verify-btn'));
    await waitFor(() => {
      expect(screen.getByTestId('w06-verification-badge')).toHaveTextContent(
        'Verified ✓',
      );
    });

    // W07 Approvals -> enable quorum & release SIMULATED_UPI
    fakeApi.quorumAllowed = true;
    await user.click(screen.getByRole('link', { name: /Approvals/i }));
    await waitFor(() => {
      expect(
        screen.getByRole('button', { name: /Release Payout \(Simulated UPI\)/i }),
      ).toBeEnabled();
    });
    await user.click(
      screen.getByRole('button', { name: /Release Payout \(Simulated UPI\)/i }),
    );
    await waitFor(() => {
      expect(screen.getByText('SIM_UPI_9988')).toBeInTheDocument();
    });

    // W08 Reports CSV
    await user.click(screen.getByRole('link', { name: /Analytics & Reports/i }));
    await waitFor(() => {
      expect(screen.getByTestId('w08-csv-preview')).toHaveTextContent(
        'ord_mullai_001,Canvas Shopping Bag',
      );
    });

    // W10 Audit
    await user.click(screen.getByRole('link', { name: /Activity log/i }));
    await waitFor(() => {
      expect(screen.getByText('approve_allocation')).toBeInTheDocument();
    });

    // W11 Settings Disclosures & Roadmap
    await user.click(screen.getByRole('link', { name: /Settings/i }));
    expect(screen.getByText(/Groq Cloud LLM & Whisper STT/i)).toBeInTheDocument();
    expect(screen.getByText(/Lyzr Studio Web Coordinator/i)).toBeInTheDocument();
    expect(screen.getByText(/LokOS Integration/i)).toBeInTheDocument();

    await user.click(screen.getByRole('link', { name: /Inventory/i }));
    expect(screen.getAllByText(/Coming soon/i).length).toBeGreaterThanOrEqual(1);
  });

  it('Enforces operator RBAC, bilingual EN <-> தமிழ் toggle, and offline W09 disable', async () => {
    const user = userEvent.setup();
    const fakeApi = new FakeDashboardApiClient(2, 'Jaya');

    renderTestApp({
      apiClient: fakeApi,
      initialRoute: '/finance',
      initialSession: {
        accessToken: 'tok_op',
        profileId: 'mem_selvi',
        groupId: 'grp_mullai',
        role: 'operator',
        displayName: 'Selvi (Operator)',
      },
    });

    // Operator is redirected away from /finance to / and sees Assisted mode badge
    await waitFor(() => {
      expect(screen.getByTestId('web-assisted-mode-badge')).toBeInTheDocument();
      expect(screen.getByRole('heading', { name: /Vanakkam/ })).toBeInTheDocument();
    });
    expect(
      screen.queryByRole('link', { name: /Payments & Ledger/i }),
    ).not.toBeInTheDocument();
    expect(
      screen.queryByRole('link', { name: /Approvals/i }),
    ).not.toBeInTheDocument();

    // Toggle EN <-> தமிழ்
    await user.click(screen.getByRole('button', { name: 'தமிழ்' }));
    expect(screen.getByRole('heading', { name: /வணக்கம்/ })).toBeInTheDocument();

    // Toggle offline in Settings -> disables W09 AI Coordinator
    await user.click(screen.getByRole('link', { name: /அமைப்புகள்/i }));
    await user.click(screen.getByTestId('w11-online-toggle'));
    await user.click(screen.getByTestId('w09-fab-toggle'));
    await waitFor(() => {
      expect(screen.getByTestId('w09-disabled-banner')).toBeInTheDocument();
    });
    expect(screen.getByTestId('w09-input-field')).toBeDisabled();
  });
});

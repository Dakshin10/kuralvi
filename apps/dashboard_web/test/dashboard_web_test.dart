import 'dart:convert';
import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_dashboard_web/app/state.dart';
import 'package:kuralvi_dashboard_web/main.dart';

File _findDemoWorldFile() {
  final direct = File('../../shared/fixtures/demo_world.json');
  if (direct.existsSync()) return direct;
  return File('shared/fixtures/demo_world.json');
}

final class _FakeDashboardGateway implements DashboardGateway {
  _FakeDashboardGateway({
    required this.demoMembersCount,
    required this.behindMemberName,
  });

  final int demoMembersCount;
  final String behindMemberName;
  int summaryCalls = 0;
  bool cloudAiConsented = true;
  bool ledgerVerified = false;
  bool quorumAllowed = false;
  PayoutBatchDto? releasedBatch;

  @override
  Future<OtpRequestResultDto> requestOtp(String phoneE164) async =>
      OtpRequestResultDto(
        status: 'sent',
        phoneE164: phoneE164,
        mode: 'Simulated',
        disclaimer: 'Simulated OTP — SMS not sent',
        demoOtp: '123456',
        expiresInSeconds: 300,
      );

  @override
  Future<AuthTokensResultDto> verifyOtp({
    required String phoneE164,
    required String otp,
    required String deviceId,
  }) async {
    final isOp = phoneE164.endsWith('1014');
    return AuthTokensResultDto(
      accessToken: 'jwt_test',
      refreshToken: 'ref_test',
      profileId: isOp ? 'mem_selvi' : 'mem_kavitha',
      groupId: 'grp_mullai',
      role: isOp ? 'operator' : 'leader',
      deviceId: deviceId,
      mode: 'Simulated',
    );
  }

  @override
  Future<DashboardSummaryDto> getSummary() async {
    summaryCalls += 1;
    final rows = <DashboardProgressRowDto>[
      for (var i = 0; i < demoMembersCount; i++)
        DashboardProgressRowDto(
          memberId: i == 3 ? 'mem_jaya' : 'mem_$i',
          displayName: i == 3 ? behindMemberName : 'Member $i',
          displayNameTa: i == 3 ? 'ஜெயா' : 'உறுப்பினர் $i',
          orderId: 'ord_mullai_001',
          productName: 'Canvas Shopping Bag',
          assignedUnits: 40,
          completedUnits: i == 3 ? 10 : 28,
          dailyRateUnits: 2,
          remainingUnits: i == 3 ? 30 : 12,
          daysRemaining: 12,
          etaDays: i == 3 ? 24 : 5,
          risk: i == 3 ? 'behind' : 'on_track',
        ),
    ];

    return DashboardSummaryDto(
      group: DashboardGroupDto(
        id: 'grp_mullai',
        name: 'Mullai SHG',
        village: 'Vellalur',
        district: 'Coimbatore',
        language: 'ta',
        cloudAiConsented: cloudAiConsented,
      ),
      kpis: const DashboardKpisDto(
        activeOrdersCount: 1,
        groupProgressPct: 68,
        totalEarningsMonthPaise: 3500000,
        pendingPaymentsPaise: 840000,
      ),
      productionProgress: rows,
      recentActivity: const <DashboardActivityItemDto>[
        DashboardActivityItemDto(
          id: 'aud_1',
          at: 1700000000000,
          actorProfileId: 'mem_kavitha',
          actorName: 'Kavitha',
          actorKind: 'human',
          action: 'approve_allocation',
          entity: 'order',
          entityId: 'ord_mullai_001',
          afterJson: '{"version":1}',
        ),
      ],
      agentInbox: const <DashboardProposalItemDto>[
        DashboardProposalItemDto(
          id: 'prop_1',
          orderId: 'ord_mullai_001',
          kind: 'reassignment',
          status: 'pending',
          reasonTa: 'ஜெயா பின்தங்கியுள்ளார்',
          reasonEn: 'Jaya is behind schedule (+12u to Lakshmi)',
          createdAt: 1700000000000,
        ),
      ],
      lastSyncedAtMs: 1700000005000,
      serverTimeMs: 1700000010000,
    );
  }

  @override
  Future<List<DashboardOrderSummaryDto>> getOrders() async =>
      const <DashboardOrderSummaryDto>[
        DashboardOrderSummaryDto(
          id: 'ord_mullai_001',
          productName: 'Canvas Shopping Bag',
          productNameTa: 'துணிப் பை',
          quantity: 500,
          completedUnits: 340,
          progressPct: 68,
          orderValuePaise: 5000000,
          ratePaisePerUnit: 7000,
          buyerName: 'Coimbatore Co-op',
          deadline: '2026-12-20',
          status: 'inProgress',
          createdAt: 1700000000000,
        ),
      ];

  @override
  Future<DashboardOrderDetailDto> getOrderDetail(String orderId) async =>
      const DashboardOrderDetailDto(
        order: DashboardOrderSummaryDto(
          id: 'ord_mullai_001',
          productName: 'Canvas Shopping Bag',
          productNameTa: 'துணிப் பை',
          quantity: 500,
          completedUnits: 340,
          progressPct: 68,
          orderValuePaise: 5000000,
          ratePaisePerUnit: 7000,
          buyerName: 'Coimbatore Co-op',
          deadline: '2026-12-20',
          status: 'inProgress',
          createdAt: 1700000000000,
        ),
        materialsPaise: 1200000,
        otherExpensesPaise: 300000,
        daysElapsed: 8,
        daysRemaining: 12,
        allocationVersions: <DashboardAllocationVersionDto>[
          DashboardAllocationVersionDto(
            version: 1,
            createdAt: 1700000000000,
            approvedByName: 'Kavitha',
            lines: <DashboardAllocationLineDto>[
              DashboardAllocationLineDto(
                memberId: 'mem_jaya',
                memberName: 'Jaya',
                units: 40,
                prevUnits: null,
                delta: 0,
                reasonEn: 'Baseline capacity',
                reasonTa: 'அடிப்படைத் திறன்',
              ),
            ],
          ),
          DashboardAllocationVersionDto(
            version: 2,
            createdAt: 1700000100000,
            approvedByName: 'Kavitha',
            lines: <DashboardAllocationLineDto>[
              DashboardAllocationLineDto(
                memberId: 'mem_jaya',
                memberName: 'Jaya',
                units: 28,
                prevUnits: 40,
                delta: -12,
                reasonEn: 'Reassigned to meet deadline',
                reasonTa: 'மறு ஒதுக்கீடு',
              ),
            ],
          ),
        ],
        dailyProgress: <DashboardDailyProgressPointDto>[
          DashboardDailyProgressPointDto(
            workDate: '2026-12-01',
            dailyUnits: 120,
            cumulativeUnits: 120,
          ),
          DashboardDailyProgressPointDto(
            workDate: '2026-12-08',
            dailyUnits: 220,
            cumulativeUnits: 340,
          ),
        ],
        memberProgress: <DashboardProgressRowDto>[
          DashboardProgressRowDto(
            memberId: 'mem_jaya',
            displayName: 'Jaya',
            displayNameTa: 'ஜெயா',
            orderId: 'ord_mullai_001',
            productName: 'Canvas Shopping Bag',
            assignedUnits: 40,
            completedUnits: 10,
            dailyRateUnits: 2,
            remainingUnits: 30,
            daysRemaining: 12,
            etaDays: 24,
            risk: 'behind',
          ),
        ],
        activity: <DashboardActivityItemDto>[],
      );

  @override
  Future<List<DashboardMemberItemDto>> getMembers() async =>
      const <DashboardMemberItemDto>[
        DashboardMemberItemDto(
          id: 'mem_kavitha',
          displayName: 'Kavitha',
          displayNameTa: 'கவிதா',
          role: 'leader',
          dailyRateUnits: 2,
          active: true,
          assignedUnits: 40,
          completedUnits: 30,
          totalEarnedPaise: 210000,
          cloudAiConsented: true,
          lastSeenAt: 1700000005000,
        ),
      ];

  @override
  Future<DashboardLedgersDto> getLedgers() async => DashboardLedgersDto(
    disclaimer: 'Simulated — no real money moved.',
    items: <DashboardLedgerItemDto>[
      DashboardLedgerItemDto(
        ledgerId: 'led_1',
        orderId: 'ord_mullai_001',
        productName: 'Canvas Shopping Bag',
        status: ledgerVerified ? 'verified' : 'published',
        verified: ledgerVerified,
        deviceResultHash: 'sha256:aaa111',
        serverResultHash: ledgerVerified ? 'sha256:aaa111' : null,
        waterfall: const DashboardWaterfallDto(
          orderValuePaise: 5000000,
          materialsPaise: 1200000,
          otherExpensesPaise: 300000,
          groupFundPaise: 0,
          leaderStipendPaise: 0,
          poolPaise: 3500000,
        ),
        totalGrossPaise: 3500000,
        totalNetPaise: 3500000,
        residualToFundPaise: 0,
        quorum: QuorumStatusDto(
          allowed: quorumAllowed && ledgerVerified,
          effectiveAcks: quorumAllowed ? 8 : 5,
          requiredAcks: 8,
          membersWithLines: 15,
          leaderApproved: true,
          secondApproverApproved: quorumAllowed,
          disputeWindowClosed: quorumAllowed,
          openDisputes: 0,
          missing: quorumAllowed && ledgerVerified
              ? const <String>[]
              : const <String>['second_approver', 'member_acks: 5/8'],
        ),
        payoutBatch: releasedBatch,
      ),
    ],
  );

  @override
  Future<List<DashboardActivityItemDto>> getAuditLog() async =>
      const <DashboardActivityItemDto>[
        DashboardActivityItemDto(
          id: 'aud_1',
          at: 1700000000000,
          actorProfileId: 'mem_kavitha',
          actorName: 'Kavitha',
          actorKind: 'human',
          action: 'approve_allocation',
          entity: 'order',
          entityId: 'ord_mullai_001',
          afterJson: '{"version":1}',
        ),
      ];

  @override
  Future<List<DashboardAnnouncementDto>> getAnnouncements() async =>
      const <DashboardAnnouncementDto>[];

  @override
  Future<DashboardAnnouncementDto> createAnnouncement({
    required String textTa,
    required String textEn,
    required String idempotencyKey,
  }) => throw UnimplementedError();
}

final class _FakeLedgerGateway implements LedgerPayoutGateway {
  _FakeLedgerGateway(this.dash);

  final _FakeDashboardGateway dash;

  @override
  Future<OrderLedgerDto> getOrderLedger(String orderId) async =>
      const OrderLedgerDto(
        ledgerId: 'led_1',
        orderId: 'ord_mullai_001',
        status: 'published',
        ruleVersion: 1,
        verified: true,
        poolPaise: 3500000,
        totalGrossPaise: 3500000,
        totalNetPaise: 3500000,
        residualToFundPaise: 0,
        deviceResultHash: 'sha256:aaa111',
        serverResultHash: 'sha256:aaa111',
        lines: <LedgerLineDto>[],
        disclaimer: 'Simulated — no real money moved.',
      );

  @override
  Future<LedgerVerifyDto> verifyLedger(
    String ledgerId, {
    required String idempotencyKey,
  }) async {
    dash.ledgerVerified = true;
    return LedgerVerifyDto(
      ledgerId: ledgerId,
      orderId: 'ord_mullai_001',
      verified: true,
      status: 'verified',
      ruleVersion: 1,
      poolPaise: 3500000,
      totalGrossPaise: 3500000,
      totalNetPaise: 3500000,
      residualToFundPaise: 0,
      deviceResultHash: 'sha256:aaa111',
      serverResultHash: 'sha256:aaa111',
    );
  }

  @override
  Future<PayoutBatchDto> releasePayout(
    String ledgerId, {
    required String idempotencyKey,
  }) async {
    final batch = PayoutBatchDto(
      batchId: 'pb_sim_1',
      ledgerId: ledgerId,
      status: 'done',
      provider: 'SIMULATED_UPI',
      idempotencyKey: idempotencyKey,
      disclaimer: 'Simulated — no real money moved.',
      txns: const <PayoutTxnDto>[
        PayoutTxnDto(
          id: 'pt_1',
          memberId: 'mem_meena',
          amountPaise: 840000,
          status: 'done',
          providerRef: 'SIM_UPI_9988',
          attempts: 1,
          lastError: null,
        ),
      ],
    );
    dash.releasedBatch = batch;
    return batch;
  }

  @override
  Future<PayoutBatchDto> getPayoutBatch(String batchId) =>
      throw UnimplementedError();
}

final class _FakeAiGateway implements AiGateway {
  String providerToReturn = 'lyzr';

  @override
  Future<AiChatResultDto> chat({
    required String message,
    String? sessionId,
  }) async => AiChatResultDto(
    answerTa: '340 / 500 பைகள் முடிந்துள்ளது.',
    answerEn: '340 of 500 bags finished; reassign 12 units from Jaya.',
    citations: const <String>['ord_mullai_001'],
    suggestPlan: const <String, dynamic>{'order_id': 'ord_mullai_001'},
    proposalId: 'prop_ai_99',
    provider: providerToReturn,
    latencyMs: 210,
  );

  @override
  Future<AiAnnouncementDraftDto> draftAnnouncement({required String topic}) =>
      throw UnimplementedError();

  @override
  Future<AiExplainResultDto> explain({
    required String text,
    String language = 'ta',
  }) => throw UnimplementedError();

  @override
  Future<AiExtractResultDto> extract({
    required String utterance,
    String langHint = 'ta',
    List<String> expectedIntents = const <String>[],
    Map<String, Object?> context = const <String, Object?>{},
  }) => throw UnimplementedError();

  @override
  Future<SpeechSttResultDto> transcribeAudio({
    required Uint8List audioBytes,
    String filename = 'utt.wav',
  }) => throw UnimplementedError();
}

void main() {
  testWidgets(
    'W01-W11 full desktop flow: login, 15s poll, parity, W04/W06/W07/W09/W11',
    (tester) async {
      tester.view.physicalSize = const Size(1440, 960);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final world =
          jsonDecode(_findDemoWorldFile().readAsStringSync())
              as Map<String, dynamic>;
      final demoMembers = (world['members'] as List<dynamic>).length;
      final dash = _FakeDashboardGateway(
        demoMembersCount: demoMembers,
        behindMemberName: 'Jaya',
      );
      final ledgerGw = _FakeLedgerGateway(dash);
      final aiGw = _FakeAiGateway();

      final container = ProviderContainer(
        overrides: [
          dashboardGatewayProvider.overrideWithValue(dash),
          ledgerGatewayProvider.overrideWithValue(ledgerGw),
          aiGatewayProvider.overrideWithValue(aiGw),
        ],
      );

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KuralviDashboardWebApp(initialLocation: '/login'),
          ),
        );
        await tester.pumpAndSettle();

        // W01: Simulated OTP login
        expect(
          find.byKey(const Key('w01_simulated_otp_banner')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('w01_request_otp_btn')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('w01_verify_btn')));
        await tester.pumpAndSettle();

        // W02: KPIs, seed parity (15 rows + 68%), and 15s polling
        expect(find.text('68%'), findsOneWidget);
        expect(find.text('Jaya'), findsAtLeastNWidgets(1));
        expect(dash.summaryCalls, 1);

        await tester.pump(const Duration(seconds: 15));
        await tester.pumpAndSettle();
        expect(dash.summaryCalls, greaterThanOrEqualTo(2));

        // W09: Ask with chip -> Lyzr footer + Send to Kavitha's phone button
        await tester.tap(find.text('Suggest a plan to meet the deadline.'));
        await tester.pumpAndSettle();
        expect(find.text('Kuralvi AI - Lyzr'), findsOneWidget);
        final sendPhoneBtn = find.byKey(const Key('w09_send_phone_btn_1'));
        expect(sendPhoneBtn, findsOneWidget);
        await tester.tap(sendPhoneBtn);
        await tester.pumpAndSettle();
        expect(find.text("Sent to Kavitha's phone"), findsOneWidget);

        // Groq fallback footer check
        aiGw.providerToReturn = 'groq';
        await tester.tap(find.text('How is our current order progressing?'));
        await tester.pumpAndSettle();
        expect(find.text('Groq (fallback)'), findsOneWidget);

        // Navigate W04 Order Detail + Progress fl_chart + Allocation versions
        await tester.tap(find.text('Orders & Production'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Canvas Shopping Bag').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Allocation'));
        await tester.pumpAndSettle();
        expect(find.text('-12'), findsOneWidget);
        await tester.tap(find.text('Progress'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Completed (Violet) vs Forecast (Marigold)'),
          findsOneWidget,
        );

        // W06 Finance waterfall + Verify button
        await tester.tap(find.text('Finance & Ledger'));
        await tester.pumpAndSettle();
        expect(find.text('Unverified / Mismatch'), findsOneWidget);
        await tester.tap(find.byKey(const Key('w06_verify_btn')));
        await tester.pumpAndSettle();
        expect(find.text('Verified ✓'), findsOneWidget);

        // W07 Approvals quorum disabled -> enable -> release SIMULATED_UPI
        dash.quorumAllowed = true;
        await tester.tap(find.text('Approvals'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Release Payout (Simulated UPI)'));
        await tester.pumpAndSettle();
        expect(find.text('SIM_UPI_9988'), findsOneWidget);

        // W11 Settings Disclosures & Roadmap
        await tester.tap(find.text('Settings'));
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Groq Cloud LLM & Whisper STT'),
          findsOneWidget,
        );
        expect(
          find.textContaining('Lyzr Studio Web Coordinator'),
          findsOneWidget,
        );

        await tester.tap(find.text('Inventory'));
        await tester.pumpAndSettle();
        expect(find.textContaining('Coming soon'), findsWidgets);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.pump();
      }
    },
  );

  testWidgets(
    'Narrow <1024px collapses W09 rail, offline disables W09, operator badge',
    (tester) async {
      tester.view.physicalSize = const Size(800, 800);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);

      final dash = _FakeDashboardGateway(
        demoMembersCount: 2,
        behindMemberName: 'Jaya',
      );
      final container = ProviderContainer(
        overrides: [
          dashboardGatewayProvider.overrideWithValue(dash),
          aiGatewayProvider.overrideWithValue(_FakeAiGateway()),
          webAuthSessionProvider.overrideWith(
            (ref) => const WebAuthSession(
              accessToken: 'tok_op',
              profileId: 'mem_selvi',
              groupId: 'grp_mullai',
              role: 'operator',
              displayName: 'Selvi (Operator)',
            ),
          ),
        ],
      );

      try {
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: const KuralviDashboardWebApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Operator assisted badge & collapsed W09 FAB
        expect(
          find.byKey(const Key('web_assisted_mode_badge')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('w09_fab_toggle')), findsOneWidget);

        // Toggle EN <-> தமிழ்
        await tester.tap(find.text('தமிழ்'));
        await tester.pumpAndSettle();
        expect(find.textContaining('W02 · குழு நிலை'), findsOneWidget);

        // Open W09 sheet via FAB and turn offline to check disabled state
        container.read(webOnlineProvider.notifier).state = false;
        await tester.tap(find.byKey(const Key('w09_fab_toggle')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('w09_disabled_banner')), findsOneWidget);
      } finally {
        await tester.pumpWidget(const SizedBox.shrink());
        container.dispose();
        await tester.pump();
      }
    },
  );
}

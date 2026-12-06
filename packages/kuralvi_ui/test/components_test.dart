import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

double _channelLuminance(double channel) {
  return channel <= 0.03928
      ? channel / 12.92
      : math.pow((channel + 0.055) / 1.055, 2.4).toDouble();
}

double _relativeLuminance(Color c) {
  return 0.2126 * _channelLuminance(c.r) +
      0.7152 * _channelLuminance(c.g) +
      0.0722 * _channelLuminance(c.b);
}

double _contrastRatio(Color a, Color b) {
  final l1 = _relativeLuminance(a);
  final l2 = _relativeLuminance(b);
  final lighter = math.max(l1, l2);
  final darker = math.min(l1, l2);
  return (lighter + 0.05) / (darker + 0.05);
}

Widget _wrapTestApp(
  Widget child, {
  Locale locale = const Locale('ta'),
  double textScale = 2.0,
  bool isLeaderOrWeb = false,
}) {
  return MaterialApp(
    theme: KuralviTheme.light(isLeaderOrWeb: isLeaderOrWeb),
    locale: locale,
    supportedLocales: KuralviLocalizations.supportedLocales,
    localizationsDelegates: const [
      KuralviLocalizations.delegate,
      GlobalMaterialLocalizations.delegate,
      GlobalWidgetsLocalizations.delegate,
      GlobalCupertinoLocalizations.delegate,
    ],
    home: MediaQuery(
      data: MediaQueryData(
        size: const Size(360, 800),
        textScaler: TextScaler.linear(textScale),
      ),
      child: Scaffold(
        body: SingleChildScrollView(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: child,
        ),
      ),
    ),
  );
}

void main() {
  group('WCAG AA contrast tests', () {
    test('foreground/background token pairs have contrast >= 4.5:1', () {
      final pairs = <(String, Color, Color)>[
        (
          'textPrimary on background',
          KuralviColors.textPrimary,
          KuralviColors.background,
        ),
        (
          'textSecondary on background',
          KuralviColors.textSecondary,
          KuralviColors.background,
        ),
        (
          'onPrimary on primary',
          KuralviColors.onPrimary,
          KuralviColors.primary,
        ),
        (
          'onPrimary on primaryDark',
          KuralviColors.onPrimary,
          KuralviColors.primaryDark,
        ),
        ('primary on tintMint', KuralviColors.primary, KuralviColors.tintMint),
        (
          'primaryDark on tintSky',
          KuralviColors.primaryDark,
          KuralviColors.tintSky,
        ),
        (
          'warning500 on white',
          KuralviColors.warning500,
          KuralviColors.surface,
        ),
        (
          'warning500 on accentLight',
          KuralviColors.warning500,
          KuralviColors.accentLight,
        ),
        ('primary on white', KuralviColors.primary, KuralviColors.surface),
        (
          'textPrimary on accent',
          KuralviColors.textPrimary,
          KuralviColors.accent,
        ),
      ];

      for (final (name, fg, bg) in pairs) {
        final ratio = _contrastRatio(fg, bg);
        expect(
          ratio,
          greaterThanOrEqualTo(4.5),
          reason: '$name contrast was ${ratio.toStringAsFixed(2)}:1 (< 4.5:1)',
        );
      }
    });
  });

  group('Touch target size tests', () {
    testWidgets('member components meet >= 52/56 dp touch target minimums',
        (tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          Column(
            children: [
              MicButton(onPressed: () {}),
              const SizedBox(height: 12),
              ReadAloudButton(onPressed: () {}),
              const SizedBox(height: 12),
              ConfirmCard(
                fields: const [
                  ConfirmField(label: 'Qty', value: '500'),
                ],
                onConfirm: () {},
                onEdit: () {},
                onCancel: () {},
              ),
              const SizedBox(height: 12),
              ProposalCard(
                kind: ProposalKind.allocation,
                reason: 'Split across 15 members.',
                impactLine: '500 bags',
                onApprove: () {},
                onEdit: () {},
                onNotNow: () {},
              ),
              const SizedBox(height: 12),
              PinPad(onCompleted: (_) {}),
            ],
          ),
          textScale: 1,
        ),
      );
      await tester.pumpAndSettle();

      final micSize = tester.getSize(find.byType(MicButton));
      expect(micSize.width, greaterThanOrEqualTo(120));
      expect(micSize.height, greaterThanOrEqualTo(120));

      final readSize = tester.getSize(find.byType(ReadAloudButton));
      expect(readSize.width, greaterThanOrEqualTo(56));
      expect(readSize.height, greaterThanOrEqualTo(56));

      final key1Size = tester.getSize(find.widgetWithText(OutlinedButton, '1'));
      expect(key1Size.width, greaterThanOrEqualTo(64));
      expect(key1Size.height, greaterThanOrEqualTo(64));

      final confirmBtnSize =
          tester.getSize(find.bySubtype<FilledButton>().first);
      expect(confirmBtnSize.height, greaterThanOrEqualTo(52));
    });

    testWidgets('leader/web theme uses >= 48 dp touch target', (tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          ReadAloudButton(onPressed: () {}),
          textScale: 1,
          isLeaderOrWeb: true,
        ),
      );
      final readSize = tester.getSize(find.byType(ReadAloudButton));
      expect(readSize.width, greaterThanOrEqualTo(48));
      expect(readSize.height, greaterThanOrEqualTo(48));
    });
  });

  group('Component behaviour hooks', () {
    testWidgets(
      'ConfirmCard fires onShowAutoTts hook on mount',
      (tester) async {
        var spoken = false;
        await tester.pumpWidget(
          _wrapTestApp(
            ConfirmCard(
              fields: const [
                ConfirmField(
                  label: 'Quantity',
                  value: '500',
                  lowConfidence: true,
                ),
              ],
              onShowAutoTts: () => spoken = true,
              onConfirm: () {},
              onEdit: () {},
              onCancel: () {},
            ),
          ),
        );
        await tester.pump();
        expect(spoken, isTrue);
      },
    );

    testWidgets(
      'PinPad hides digit echo and speaks "2 of 4" count',
      (tester) async {
        final spokenCounts = <String>[];
        String? completedPin;

        await tester.pumpWidget(
          _wrapTestApp(
            PinPad(
              onSpokenCount: spokenCounts.add,
              onCompleted: (p) => completedPin = p,
            ),
            locale: const Locale('en'),
            textScale: 1,
          ),
        );

        await tester.tap(find.widgetWithText(OutlinedButton, '4'));
        await tester.pump();
        await tester.tap(find.widgetWithText(OutlinedButton, '7'));
        await tester.pump();

        expect(spokenCounts, equals(['1 of 4', '2 of 4']));
        expect(find.text('47'), findsNothing);
        expect(find.text('2 of 4'), findsOneWidget);

        await tester.tap(find.widgetWithText(OutlinedButton, '2'));
        await tester.pump();
        await tester.tap(find.widgetWithText(OutlinedButton, '9'));
        await tester.pump();

        expect(completedPin, equals('4729'));
      },
    );

    testWidgets('QuorumChecklist disables release and shows why',
        (tester) async {
      await tester.pumpWidget(
        _wrapTestApp(
          const QuorumChecklist(
            items: [
              QuorumItem(label: 'Leader', actor: 'Kavitha', completed: true),
              QuorumItem(label: 'Second', actor: 'Selvi', completed: false),
            ],
            primaryLabel: 'Release Payout',
            onPrimaryPressed: null,
            disabledReason: 'Waiting for Selvi approval',
          ),
        ),
      );
      final btn = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(btn.onPressed, isNull);
      expect(find.text('Waiting for Selvi approval'), findsOneWidget);
    });

    testWidgets('StatTile uses danger only when money owed > 0', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapTestApp(
          const Column(
            children: [
              StatTile(
                label: 'Owed positive',
                value: '₹500',
                isMoneyOwed: true,
                numericValue: 50000,
              ),
              StatTile(
                label: 'Owed zero',
                value: '₹0',
                isMoneyOwed: true,
                numericValue: 0,
              ),
            ],
          ),
          textScale: 1,
        ),
      );
      final owedText = tester.widget<Text>(find.text('₹500'));
      final zeroText = tester.widget<Text>(find.text('₹0'));
      expect(owedText.style?.color, equals(KuralviColors.danger));
      expect(zeroText.style?.color, equals(KuralviColors.textPrimary));
    });

    test('MemberAvatar picks deterministic color and 2-letter initials', () {
      expect(MemberAvatar.initialsFor('Meena'), equals('ME'));
      expect(MemberAvatar.initialsFor('Jaya Lakshmi'), equals('JL'));
      expect(
        KuralviColors.avatarColorFor('Meena'),
        equals(KuralviColors.avatarColorFor('Meena')),
      );
      expect(
        KuralviColors.avatarPalette,
        contains(KuralviColors.avatarColorFor('Kavitha')),
      );
    });

    testWidgets('New shared widgets render cleanly without overflow', (
      tester,
    ) async {
      await tester.pumpWidget(
        _wrapTestApp(
          Column(
            children: [
              KuralviHeader(
                title: 'Mullai SHG',
                showDrawer: true,
                showBell: true,
                hasUnreadNotifications: true,
                roundedBottom: true,
                onReadAloud: () {},
              ),
              const OfflineBanner(),
              const GreetingCard(
                name: 'Meena',
                shgName: 'Mullai SHG',
                village: 'Thondamuthur',
              ),
              SectionCard(
                title: 'Orders',
                actionLabel: 'See all',
                onActionTap: () {},
                child: const MemberProgressRow(
                  name: 'Meena',
                  done: 30,
                  assigned: 40,
                ),
              ),
              const StatusPill(variant: StatusPillVariant.paid),
              StatusPill(variant: StatusPillVariant.payNow, onTap: () {}),
              AlertCard(
                title: 'Delay',
                body: '3 days behind',
                actionLabel: 'Fix',
                onAction: () {},
              ),
              PrimaryButton(label: 'Save', onPressed: () {}),
              SecondaryButton(label: 'Edit', onPressed: () {}),
              SegmentedTabs<int>(
                selected: 0,
                onChanged: (_) {},
                items: const [
                  SegmentedTabItem(value: 0, label: 'Voice'),
                  SegmentedTabItem(value: 1, label: 'Type'),
                ],
              ),
              VoiceOrb(onPressed: () {}),
              const WaveformBar(isListening: true),
              const TranscriptBubble(text: 'இன்று 30 பைகள்'),
              const EmptyState(
                icon: Icons.inbox_outlined,
                title: 'Empty',
                hint: 'Nothing here',
              ),
            ],
          ),
          textScale: 1,
        ),
      );
      await tester.pump();
      expect(tester.takeException(), isNull);
    });
  });

  group('200% text scale + golden snapshot tests for every component', () {
    Widget buildAllComponents({Locale locale = const Locale('ta')}) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            spacing: 12,
            runSpacing: 12,
            children: [
              MicButton(onPressed: () {}),
              MicButton(onPressed: () {}, state: MicButtonState.listening),
              MicButton(onPressed: () {}, state: MicButtonState.processing),
              MicButton(onPressed: () {}, state: MicButtonState.error),
            ],
          ),
          const SizedBox(height: 16),
          ConfirmCard(
            transcript: '500 பை ஆர்டர், 20 நாள்',
            fields: const [
              ConfirmField(label: 'பொருள்', value: 'துணிப் பைகள்'),
              ConfirmField(
                label: 'எண்ணிக்கை',
                value: '500',
                source: FieldSource.ai,
                lowConfidence: true,
              ),
              ConfirmField(
                label: 'நாட்கள்',
                value: '20',
                source: FieldSource.typed,
              ),
            ],
            onConfirm: () {},
            onEdit: () {},
            onCancel: () {},
          ),
          const SizedBox(height: 16),
          const ProgressCard(
            title: 'துணிப் பைகள் ஆர்டர்',
            assignedUnits: 200,
            completedUnits: 120,
            dueLabel: '20 Dec',
            todayTargetLabel: 'இன்று 10 பைகள்',
          ),
          const SizedBox(height: 16),
          MoneyCard(
            title: 'மொத்த சம்பளம்',
            amountText: '₹8,400',
            subtitle: '120 பைகள் × ₹70',
            status: StatusChipKind.paidSimulated,
            showSimulatedBadge: true,
            onReadAloud: () {},
          ),
          const SizedBox(height: 16),
          ProposalCard(
            kind: ProposalKind.reassignment,
            reason: 'ஜெயா 35 பைகள் மட்டுமே முடிப்பார். மீதி 15 மாற்றவும்.',
            impactLine: 'புதிய முடிவு: 19 Dec ✓',
            onApprove: () {},
            onEdit: () {},
            onNotNow: () {},
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 12,
            runSpacing: 8,
            children: [
              SyncStateIcon(state: SyncVisualState.savedLocally),
              SyncStateIcon(state: SyncVisualState.queued),
              SyncStateIcon(state: SyncVisualState.synced),
              SyncStateIcon(state: SyncVisualState.delivered),
            ],
          ),
          const SizedBox(height: 16),
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              StatusChip(kind: StatusChipKind.onTrack),
              StatusChip(kind: StatusChipKind.behind),
              StatusChip(kind: StatusChipKind.paidSimulated),
              StatusChip(kind: StatusChipKind.waiting),
              SandboxBadge(),
            ],
          ),
          const SizedBox(height: 16),
          const RoadmapBanner(subtitle: 'LokOS records coming soon.'),
          const SizedBox(height: 16),
          const QuorumChecklist(
            items: [
              QuorumItem(
                label: 'தலைவி ஒப்புதல்',
                actor: 'கவிதா',
                timeLabel: '10:05',
                completed: true,
              ),
              QuorumItem(
                label: 'இரண்டாம் ஒப்புதல்',
                actor: 'செல்வி',
                completed: false,
              ),
            ],
            primaryLabel: 'பணம் அனுப்பு (மாதிரி)',
            onPrimaryPressed: null,
            disabledReason: 'செல்வி ஒப்புதலுக்காக காத்திருக்கிறது',
          ),
          const SizedBox(height: 16),
          PinPad(onCompleted: (_) {}),
          const SizedBox(height: 16),
          ReadAloudButton(onPressed: () {}),
        ],
      );
    }

    testWidgets('no overflow at 200% text scale on 360dp width + golden match',
        (tester) async {
      await tester.binding.setSurfaceSize(const Size(360, 2600));
      addTearDown(() => tester.binding.setSurfaceSize(null));

      await tester.pumpWidget(
        _wrapTestApp(
          buildAllComponents(),
        ),
      );
      await tester.pump(const Duration(milliseconds: 300));
      expect(tester.takeException(), isNull);

      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('goldens/components_200_pct.png'),
      );
    });
  });
}

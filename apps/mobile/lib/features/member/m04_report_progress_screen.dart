import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/features/member/my_repo_work_section.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

final class _ProgressPageData {
  const _ProgressPageData({
    required this.orders,
    required this.selectedOrderId,
    required this.assignedUnits,
    required this.completedUnits,
    required this.entries,
    required this.opStatesByEntryId,
  });

  final List<OrderData> orders;
  final String? selectedOrderId;
  final int assignedUnits;
  final int completedUnits;
  final List<ProgressEntryData> entries;
  final Map<String, SyncVisualState> opStatesByEntryId;
}

/// M04 — Report Progress screen (`docs/12` M04, `docs/10` F3, `FR-04`, `FR-11`).
class M04ReportProgressScreen extends ConsumerStatefulWidget {
  const M04ReportProgressScreen({this.orderId, super.key});

  final String? orderId;

  @override
  ConsumerState<M04ReportProgressScreen> createState() =>
      _M04ReportProgressScreenState();
}

class _M04ReportProgressScreenState
    extends ConsumerState<M04ReportProgressScreen> {
  final _voiceInputController = TextEditingController();

  bool _voiceTab = true;
  bool _useYesterday = false;
  int _stepperUnits = 10;
  String? _selectedOrderId;
  String? _parsedTranscript;
  int? _parsedUnits;
  String? _savedBannerText;
  SyncVisualState? _savedBannerSyncState;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedOrderId = widget.orderId;
  }

  @override
  void dispose() {
    _voiceInputController.dispose();
    super.dispose();
  }

  Future<_ProgressPageData> _loadPageData() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final repo = ref.read(roleScopedRepoProvider);
    final viewer = ActiveViewer(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role == Role.leader ? Role.member : profile.role,
    );

    final orders = await db.getOrdersForGroup(profile.groupId);
    final activeOrders = orders
        .where(
          (o) =>
              o.status == OrderStatus.allocated.name ||
              o.status == OrderStatus.inProgress.name,
        )
        .toList();

    final targetOrderId =
        _selectedOrderId ??
        widget.orderId ??
        activeOrders.firstOrNull?.id ??
        orders.firstOrNull?.id;

    var assigned = 0;
    var completed = 0;
    var entries = const <ProgressEntryData>[];
    final stateMap = <String, SyncVisualState>{};

    if (targetOrderId != null) {
      final allocRes = await repo.getAllocationLines(
        viewer,
        targetOrderId,
        targetMemberId: profile.id,
      );
      if (allocRes is Ok<List<AllocationLineData>>) {
        final lines = allocRes.value;
        if (lines.isNotEmpty) {
          final maxVer = lines.map((l) => l.allocationVersion).reduce(math.max);
          assigned = lines
              .where((l) => l.allocationVersion == maxVer)
              .fold<int>(0, (s, l) => s + l.units);
        }
      }
      final progRes = await repo.getProgressEntries(
        viewer,
        targetOrderId,
        targetMemberId: profile.id,
      );
      if (progRes is Ok<List<ProgressEntryData>>) {
        entries = progRes.value.reversed.toList();
        completed = entries.fold<int>(0, (s, e) => s + e.units);
      }

      final ops = await db.getAllOps();
      for (final op in ops) {
        if (op.entity == 'progress_entry') {
          stateMap[op.entityId] = switch (op.state) {
            'queued' => SyncVisualState.queued,
            'synced' => SyncVisualState.synced,
            'delivered' => SyncVisualState.delivered,
            _ => SyncVisualState.savedLocally,
          };
        }
      }
    }

    return _ProgressPageData(
      orders: activeOrders.isNotEmpty ? activeOrders : orders,
      selectedOrderId: targetOrderId,
      assignedUnits: assigned,
      completedUnits: completed,
      entries: entries,
      opStatesByEntryId: stateMap,
    );
  }

  Future<void> _parseTranscript(String raw) async {
    final text = raw.trim().isEmpty ? 'இன்று 30 பைகள் முடித்தேன்' : raw.trim();
    _voiceInputController.text = text;
    final online =
        ref.read(onlineConnectivityProvider) &&
        !ref.read(cloudAiBudgetExhaustedProvider);
    final nlu = NluRouter(
      grammar: const RulesNluGrammar(),
      cloudHook: ref.read(cloudNluHookProvider),
    );
    final routed = await nlu.route(
      transcript: text,
      sttConfidence: 0.94,
      sttEngine: 'rules',
      cloudAiConsented: ref.read(appSettingsProvider).cloudAiConsented,
      isOnline: online,
      elapsedMs: 90,
      expectedIntentHint: 'report_progress',
    );
    if (!mounted) return;
    final extractedUnits = (routed.result.slots['units'] as num?)?.toInt();
    setState(() {
      _parsedTranscript = text;
      _parsedUnits = extractedUnits;
      if (extractedUnits != null) {
        _stepperUnits = extractedUnits;
      }
    });
    if (extractedUnits != null) {
      unawaited(
        speakUiSummary(ref, '$text. ${verbaliseTamilNumber(extractedUnits)}'),
      );
    }
  }

  Future<void> _saveProgress({
    required _ProgressPageData pageData,
    required int units,
    required String channel,
    String? transcript,
  }) async {
    if (_saving || pageData.selectedOrderId == null || units <= 0) return;

    final l10n = KuralviLocalizations.of(context);
    final remaining = math.max(
      0,
      pageData.assignedUnits - pageData.completedUnits,
    );
    var confirmedUnits = units;

    if (pageData.assignedUnits > 0 && units > remaining && remaining > 0) {
      final suggested = remaining < 30 ? remaining : 30;
      final choice = await showDialog<int>(
        context: context,
        builder: (ctx) => AlertDialog(
          title: Text(l10n.m04OverRemainingTitle(remaining, suggested)),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(ctx).pop(suggested),
              child: Text('$suggested'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(ctx).pop(units),
              child: Text('$units (${l10n.confirm})'),
            ),
          ],
        ),
      );
      if (choice == null || !mounted) return;
      confirmedUnits = choice;
    }

    setState(() => _saving = true);
    try {
      final profile = ref.read(activeProfileProvider);
      final now = ref.read(nowProvider)().toLocal();
      final targetDate = _useYesterday
          ? now.subtract(const Duration(days: 1))
          : now;
      final workDate =
          '${targetDate.year.toString().padLeft(4, '0')}-'
          '${targetDate.month.toString().padLeft(2, '0')}-'
          '${targetDate.day.toString().padLeft(2, '0')}';

      await ref
          .read(opWriterProvider)
          .appendProgressEntry(
            profileId: profile.id,
            groupId: profile.groupId,
            orderId: pageData.selectedOrderId!,
            memberId: profile.id,
            workDate: workDate,
            units: confirmedUnits,
            channel: channel,
            reportedByProfileId: profile.id,
            transcript: transcript,
          );

      final newTotal = pageData.completedUnits + confirmedUnits;
      final spoken = 'சேமிக்கப்பட்டது. $newTotal / ${pageData.assignedUnits}.';
      if (!mounted) return;
      setState(() {
        _parsedTranscript = null;
        _parsedUnits = null;
        _savedBannerText = spoken;
        _savedBannerSyncState = SyncVisualState.savedLocally;
      });
      unawaited(speakUiSummary(ref, spoken));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _correctEntry(ProgressEntryData entry) async {
    final l10n = KuralviLocalizations.of(context);
    final controller = TextEditingController(text: '${entry.units}');
    final correctedTotal = await showDialog<int>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.m04CorrectThis),
        content: TextField(
          key: const Key('m04_correct_units_field'),
          controller: controller,
          keyboardType: TextInputType.number,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () {
              final val = int.tryParse(controller.text.trim());
              Navigator.of(ctx).pop(val);
            },
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    controller.dispose();
    if (correctedTotal == null || correctedTotal == entry.units || !mounted) {
      return;
    }

    final profile = ref.read(activeProfileProvider);
    final delta = correctedTotal - entry.units;
    await ref
        .read(opWriterProvider)
        .appendProgressAdjustment(
          profileId: profile.id,
          groupId: profile.groupId,
          orderId: entry.orderId,
          memberId: entry.memberId,
          workDate: entry.workDate,
          unitsDelta: delta,
          targetEntryId: entry.id,
          reason: 'Member correction',
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_ProgressPageData>(
      future: _loadPageData(),
      builder: (context, snapshot) {
        final data =
            snapshot.data ??
            const _ProgressPageData(
              orders: <OrderData>[],
              selectedOrderId: null,
              assignedUnits: 0,
              completedUnits: 0,
              entries: <ProgressEntryData>[],
              opStatesByEntryId: <String, SyncVisualState>{},
            );

        final progressPct = data.assignedUnits <= 0
            ? 0
            : ((data.completedUnits * 100) ~/ data.assignedUnits).clamp(0, 100);

        return KuralviPageScaffold(
          title: l10n.m04Title,
          isTabRoot: widget.orderId == null,
          spokenSummary: '${data.completedUnits} / ${data.assignedUnits}',
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (data.assignedUnits > 0) ...[
                ProgressCard(
                  title:
                      data.orders
                          .where((o) => o.id == data.selectedOrderId)
                          .firstOrNull
                          ?.productNameTa ??
                      l10n.m04Title,
                  assignedUnits: data.assignedUnits,
                  completedUnits: data.completedUnits,
                  dueLabel: '$progressPct%',
                  todayTargetLabel: l10n.m03TodayTarget(
                    math.max(0, data.assignedUnits - data.completedUnits),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              if (!ref.watch(onlineConnectivityProvider) ||
                  ref.watch(cloudAiBudgetExhaustedProvider) ||
                  !ref.watch(appSettingsProvider).cloudAiConsented) ...[
                Align(
                  alignment: Alignment.centerLeft,
                  child: StatusPill(
                    key: const Key('offline_voice_still_works_chip'),
                    variant: StatusPillVariant.pending,
                    label: l10n.offlineVoiceChip,
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              if (_savedBannerText != null) ...[
                SectionCard(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (_savedBannerSyncState case final s?) ...[
                        SyncStateIcon(state: s),
                        const SizedBox(height: KuralviSpacing.s4),
                      ],
                      Text(_savedBannerText!, style: KuralviTypography.body),
                    ],
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              SegmentedTabs<bool>(
                selected: _voiceTab,
                onChanged: (val) => setState(() => _voiceTab = val),
                items: [
                  SegmentedTabItem(
                    value: true,
                    icon: Icons.mic_rounded,
                    label: l10n.m04TabVoice,
                  ),
                  SegmentedTabItem(
                    value: false,
                    icon: Icons.dialpad_rounded,
                    label: l10n.m04TabType,
                  ),
                ],
              ),
              const SizedBox(height: KuralviSpacing.s16),
              if (_voiceTab) ...[
                Center(
                  child: VoiceOrb(
                    key: const Key('m04_voice_mic_btn'),
                    onPressed: () =>
                        unawaited(_parseTranscript(_voiceInputController.text)),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                const Center(child: WaveformBar()),
                const SizedBox(height: KuralviSpacing.s12),
                Text(
                  l10n.m04SpeakPrompt,
                  style: KuralviTypography.subtitle,
                  textAlign: TextAlign.center,
                ),
                if (_parsedTranscript != null) ...[
                  const SizedBox(height: KuralviSpacing.s12),
                  TranscriptBubble(text: _parsedTranscript!),
                ],
                const SizedBox(height: KuralviSpacing.s12),
                TextField(
                  key: const Key('m04_voice_transcript_field'),
                  controller: _voiceInputController,
                  decoration: InputDecoration(
                    labelText: l10n.m04SpeakPrompt,
                    hintText: 'இன்று 30 பைகள் முடித்தேன்',
                    suffixIcon: IconButton(
                      icon: const Icon(Icons.check_rounded),
                      onPressed: () => unawaited(
                        _parseTranscript(_voiceInputController.text),
                      ),
                    ),
                  ),
                  onSubmitted: (v) => unawaited(_parseTranscript(v)),
                ),
                if (_parsedTranscript case final parsedTranscript?
                    when _parsedUnits != null) ...[
                  const SizedBox(height: KuralviSpacing.s16),
                  ConfirmCard(
                    transcript: parsedTranscript,
                    fields: [
                      ConfirmField(
                        label: l10n.m04TabType,
                        value: '$_parsedUnits',
                      ),
                      ConfirmField(
                        label: l10n.navWork,
                        value: _useYesterday
                            ? l10n.m04DateYesterday
                            : l10n.m04DateToday,
                      ),
                    ],
                    onEdit: () => setState(() => _voiceTab = false),
                    onCancel: () => setState(() {
                      _parsedTranscript = null;
                      _parsedUnits = null;
                    }),
                    onConfirm: () => unawaited(
                      _saveProgress(
                        pageData: data,
                        units: _parsedUnits!,
                        channel: 'voice',
                        transcript: parsedTranscript,
                      ),
                    ),
                  ),
                ],
              ] else ...[
                if (data.orders.length > 1)
                  DropdownButtonFormField<String>(
                    initialValue: data.selectedOrderId,
                    items: [
                      for (final o in data.orders)
                        DropdownMenuItem(
                          value: o.id,
                          child: Text(o.productNameTa),
                        ),
                    ],
                    onChanged: (val) => setState(() => _selectedOrderId = val),
                  ),
                const SizedBox(height: KuralviSpacing.s12),
                SegmentedTabs<bool>(
                  selected: _useYesterday,
                  onChanged: (v) => setState(() => _useYesterday = v),
                  items: [
                    SegmentedTabItem(
                      value: false,
                      label: l10n.m04DateToday,
                    ),
                    SegmentedTabItem(
                      value: true,
                      label: l10n.m04DateYesterday,
                    ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                Center(
                  child: Text(
                    '$_stepperUnits',
                    key: const Key('m04_stepper_value'),
                    style: KuralviTypography.moneyDisplay.copyWith(
                      color: KuralviColors.primary,
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
                Wrap(
                  alignment: WrapAlignment.center,
                  spacing: KuralviSpacing.s8,
                  runSpacing: KuralviSpacing.s8,
                  children: [
                    for (final delta in const [-5, -1, 1, 5, 10])
                      SizedBox(
                        height: KuralviSpacing.minTouchMember,
                        child: OutlinedButton(
                          onPressed: () {
                            setState(() {
                              _stepperUnits = math.max(
                                1,
                                _stepperUnits + delta,
                              );
                            });
                          },
                          child: Text(delta > 0 ? '+$delta' : '$delta'),
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: KuralviSpacing.s16),
                PrimaryButton(
                  key: const Key('m04_save_typed_btn'),
                  label: l10n.m04SaveProgress,
                  onPressed: _saving
                      ? null
                      : () => unawaited(
                          _saveProgress(
                            pageData: data,
                            units: _stepperUnits,
                            channel: 'tap',
                          ),
                        ),
                ),
              ],
              const SizedBox(height: KuralviSpacing.s24),
              Text(l10n.m04HistoryTitle, style: KuralviTypography.subtitle),
              const SizedBox(height: KuralviSpacing.s8),
              for (final entry in data.entries) ...[
                SectionCard(
                  padding: EdgeInsets.zero,
                  child: ListTile(
                    onLongPress: () => unawaited(_correctEntry(entry)),
                    title: Text(
                      '${entry.units} · ${entry.workDate}',
                      style: KuralviTypography.body,
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        if (entry.reportedByProfileId != profile.id)
                          Text(
                            'Recorded by ${entry.reportedByProfileId} for '
                            '${profile.name}',
                            style: KuralviTypography.caption,
                          ),
                        SyncStateIcon(
                          state:
                              data.opStatesByEntryId[entry.id] ??
                              SyncVisualState.savedLocally,
                        ),
                      ],
                    ),
                    trailing: TextButton(
                      onPressed: () => unawaited(_correctEntry(entry)),
                      child: Text(l10n.m04CorrectThis),
                    ),
                  ),
                ),
                const SizedBox(height: KuralviSpacing.s12),
              ],
              // Leader-managed group orders; below the reporting controls so
              // they never push the voice entry out of reach.
              MyRepoWorkSection(memberId: profile.id),
            ],
          ),
        );
      },
    );
  }
}

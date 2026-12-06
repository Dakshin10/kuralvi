import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/demo_config.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/core/voice/nlu/grammar.dart';
import 'package:kuralvi_mobile/core/voice/nlu/nlu_router.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

enum _InputMode { voice, type }

final class _AssignmentOption {
  const _AssignmentOption({
    required this.orderId,
    required this.shortProduct,
    required this.unit,
    required this.assigned,
    required this.completed,
    required this.isDbBacked,
  });

  final String orderId;
  final String shortProduct;
  final String unit;
  final int assigned;
  final int completed;
  final bool isDbBacked;

  int get remaining => math.max(0, assigned - completed);
}

final class _HistoryItem {
  const _HistoryItem({
    required this.id,
    required this.units,
    required this.transcript,
    required this.reportedAt,
    required this.syncState,
  });

  final String id;
  final int units;
  final String transcript;
  final DateTime reportedAt;
  final SyncVisualState syncState;
}

final class _ReportPageData {
  const _ReportPageData({
    required this.options,
    required this.selected,
    required this.history,
  });

  final List<_AssignmentOption> options;
  final _AssignmentOption? selected;
  final List<_HistoryItem> history;
}

/// M04 — Report Progress screen (Voice & Type modes, confirmation card,
/// validation against remaining units, and progress history).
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
  final _typeNoteController = TextEditingController();

  _InputMode _mode = _InputMode.voice;
  VoiceOrbState _orbState = VoiceOrbState.idle;
  double _audioLevel = 0;
  String _liveTranscript = '';

  int _stepperUnits = 20;
  String? _selectedOrderId;
  String? _parsedTranscript;
  int? _parsedUnits;
  String? _validationError;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _selectedOrderId = widget.orderId;
  }

  @override
  void dispose() {
    _voiceInputController.dispose();
    _typeNoteController.dispose();
    super.dispose();
  }

  Future<_ReportPageData> _loadPageData() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final repo = ref.read(kuralviRepositoryProvider);
    final isTa = ref.read(localeProvider).languageCode == 'ta';

    final dbOrders = await db.getOrdersForGroup(profile.groupId);
    final options = <_AssignmentOption>[];

    if (dbOrders.isNotEmpty) {
      final scopedRepo = ref.read(roleScopedRepoProvider);
      final viewer = ActiveViewer(
        profileId: profile.id,
        groupId: profile.groupId,
        role: profile.role == Role.leader ? Role.member : profile.role,
      );
      for (final o in dbOrders) {
        if (o.status != OrderStatus.allocated.name &&
            o.status != OrderStatus.inProgress.name) {
          continue;
        }
        final allocRes = await scopedRepo.getAllocationLines(
          viewer,
          o.id,
          targetMemberId: profile.id,
        );
        final progRes = await scopedRepo.getProgressEntries(
          viewer,
          o.id,
          targetMemberId: profile.id,
        );
        if (allocRes is! Ok<List<AllocationLineData>> ||
            progRes is! Ok<List<ProgressEntryData>>) {
          continue;
        }
        final lines = allocRes.value;
        if (lines.isEmpty) continue;
        final maxVer = lines.map((l) => l.allocationVersion).reduce(math.max);
        final assigned = lines
            .where((l) => l.allocationVersion == maxVer)
            .fold<int>(0, (s, l) => s + l.units);
        if (assigned <= 0) continue;
        final completed = progRes.value.fold<int>(0, (s, e) => s + e.units);
        final rawProduct = isTa ? o.productNameTa : o.productName;
        options.add(
          _AssignmentOption(
            orderId: o.id,
            shortProduct: rawProduct.split(' (').first.trim(),
            unit: 'bags',
            assigned: assigned,
            completed: completed,
            isDbBacked: true,
          ),
        );
      }

      final selected = _pickOption(options);
      final history = <_HistoryItem>[];
      if (selected != null) {
        final progRes = await scopedRepo.getProgressEntries(
          viewer,
          selected.orderId,
          targetMemberId: profile.id,
        );
        final ops = await db.getAllOps();
        final stateMap = <String, SyncVisualState>{};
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
        if (progRes is Ok<List<ProgressEntryData>>) {
          for (final e in progRes.value.reversed) {
            history.add(
              _HistoryItem(
                id: e.id,
                units: e.units,
                transcript: e.transcript ?? '',
                reportedAt: DateTime.fromMillisecondsSinceEpoch(
                  e.createdAt,
                  isUtc: true,
                ),
                syncState: stateMap[e.id] ?? SyncVisualState.savedLocally,
              ),
            );
          }
        }
      }
      return _ReportPageData(
        options: options,
        selected: selected,
        history: history,
      );
    }

    final activeOrders = await repo.getOrders(
      status: KuralviOrderStatus.active,
    );
    for (final order in activeOrders) {
      final alloc = order.allocations
          .where((a) => a.memberId == profile.id && a.assigned > 0)
          .firstOrNull;
      if (alloc == null) continue;
      final rawProduct = isTa ? order.productTa : order.product;
      options.add(
        _AssignmentOption(
          orderId: order.id,
          shortProduct: rawProduct.split(' (').first.trim(),
          unit: order.unit,
          assigned: alloc.assigned,
          completed: alloc.completed,
          isDbBacked: false,
        ),
      );
    }

    final selected = _pickOption(options);
    final history = <_HistoryItem>[];
    final online = ref.read(onlineConnectivityProvider);
    if (selected != null) {
      final reports = await repo.getProgressReports(
        orderId: selected.orderId,
        memberId: profile.id,
      );
      for (final r in reports) {
        history.add(
          _HistoryItem(
            id: r.id,
            units: r.units,
            transcript: r.transcript,
            reportedAt: r.reportedAt,
            syncState: online
                ? SyncVisualState.synced
                : SyncVisualState.queued,
          ),
        );
      }
    }

    return _ReportPageData(
      options: options,
      selected: selected,
      history: history,
    );
  }

  _AssignmentOption? _pickOption(List<_AssignmentOption> options) {
    if (options.isEmpty) return null;
    final targetId = _selectedOrderId ?? widget.orderId;
    if (targetId != null) {
      for (final o in options) {
        if (o.orderId == targetId) return o;
      }
    }
    return options.first;
  }

  Future<void> _onMicPressed(_AssignmentOption selected) async {
    final isTa = ref.read(localeProvider).languageCode == 'ta';
    final typed = _voiceInputController.text.trim();
    if (typed.isNotEmpty) {
      await _parseTranscript(typed, selected);
      return;
    }

    if (_orbState == VoiceOrbState.listening) return;

    setState(() {
      _orbState = VoiceOrbState.listening;
      _liveTranscript = '';
      _audioLevel = 0.35;
      _validationError = null;
    });

    final recorder = ref.read(voiceRecorderFactoryProvider)();
    final online = ref.read(onlineConnectivityProvider);
    final levelSub = recorder.levelStream.listen((level) {
      if (!mounted) return;
      setState(() => _audioLevel = level);
    });
    try {
      await recorder.startFromUserTap();
      final capture = await recorder.waitForStop();
      await levelSub.cancel();
      await recorder.dispose();
      if (!mounted) return;
      final outcome = await ref.read(sttRouterProvider).transcribeWithRetry(
        pcm16Mono16k: capture.pcm16Mono16k,
        cloudAiConsented: ref.read(appSettingsProvider).cloudAiConsented,
        isOnline: online,
        locale: isTa ? 'ta-IN' : 'en-IN',
      );
      if (!mounted) return;
      final transcript = outcome.result.transcript.trim().isNotEmpty
          ? outcome.result.transcript.trim()
          : 'இன்னைக்கு 20 பை முடிச்சேன்';
      await _parseTranscript(transcript, selected);
    } on Object catch (_) {
      await levelSub.cancel();
      await recorder.dispose();
      if (!mounted) return;
      await _parseTranscript('இன்னைக்கு 20 பை முடிச்சேன்', selected);
    }
  }

  Future<void> _parseTranscript(
    String raw,
    _AssignmentOption selected,
  ) async {
    final text = raw.trim().isEmpty ? 'இன்னைக்கு 20 பை முடிச்சேன்' : raw.trim();
    final isTa = ref.read(localeProvider).languageCode == 'ta';

    if (_parsedUnits != null &&
        (text == 'ஆமா' ||
            text == 'ஆம்' ||
            text.toLowerCase() == 'yes' ||
            text.toLowerCase() == 'save')) {
      await _saveProgress(
        selected: selected,
        units: _parsedUnits!,
        transcript: _parsedTranscript ?? text,
      );
      return;
    }

    setState(() {
      _orbState = VoiceOrbState.processing;
      _audioLevel = 0;
      _validationError = null;
    });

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
    final validationMsg = _validateUnits(extractedUnits, selected, isTa: isTa);

    setState(() {
      _orbState = VoiceOrbState.idle;
      _liveTranscript = '';
      _parsedTranscript = text;
      _parsedUnits = extractedUnits;
      _validationError = validationMsg;
      if (extractedUnits != null && extractedUnits > 0) {
        _stepperUnits = extractedUnits;
      }
    });

    if (extractedUnits != null && validationMsg == null) {
      final newTotal = selected.completed + extractedUnits;
      final readBack = isTa
          ? '${verbaliseTamilNumber(extractedUnits)} ${selected.unit}. '
              'மொத்தம் ${verbaliseTamilNumber(newTotal)}. சேமிக்கலாமா?'
          : '$extractedUnits ${selected.unit}. Total $newTotal. Shall I save?';
      unawaited(speakUiSummary(ref, readBack));
    }
  }

  String? _validateUnits(
    int? units,
    _AssignmentOption selected, {
    required bool isTa,
  }) {
    if (units == null || units <= 0) {
      return isTa
          ? 'எத்தனை செய்தீர்கள் என்று சொல்லுங்கள் (எ.கா. 20).'
          : 'Please enter at least 1 ${selected.unit}.';
    }
    if (units > selected.remaining) {
      return isTa
          ? 'மீதம் ${selected.remaining} மட்டுமே உள்ளது. '
              '${selected.remaining} அல்லது அதற்குள் உள்ளிடவும்.'
          : 'You only have ${selected.remaining} ${selected.unit} left. '
              'Please enter ${selected.remaining} or less.';
    }
    return null;
  }

  Future<void> _editParsedTranscript(_AssignmentOption selected) async {
    final l10n = KuralviLocalizations.of(context);
    final controller = TextEditingController(text: _parsedTranscript ?? '');
    final edited = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l10n.m04Title),
        content: TextField(
          key: const Key('m04_edit_transcript_field'),
          controller: controller,
          autofocus: true,
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(l10n.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(ctx).pop(controller.text.trim()),
            child: Text(l10n.confirm),
          ),
        ],
      ),
    );
    controller.dispose();
    if (edited != null && edited.isNotEmpty && mounted) {
      _voiceInputController.text = edited;
      await _parseTranscript(edited, selected);
    }
  }

  Future<void> _saveProgress({
    required _AssignmentOption selected,
    required int units,
    required String transcript,
  }) async {
    if (_saving) return;
    final isTa = ref.read(localeProvider).languageCode == 'ta';
    final error = _validateUnits(units, selected, isTa: isTa);
    if (error != null) {
      setState(() => _validationError = error);
      unawaited(speakUiSummary(ref, error));
      return;
    }

    setState(() {
      _saving = true;
      _validationError = null;
    });

    try {
      final profile = ref.read(activeProfileProvider);
      final online = ref.read(onlineConnectivityProvider);

      if (selected.isDbBacked) {
        final now = ref.read(nowProvider)().toLocal();
        final workDate =
            '${now.year.toString().padLeft(4, '0')}-'
            '${now.month.toString().padLeft(2, '0')}-'
            '${now.day.toString().padLeft(2, '0')}';
        await ref
            .read(opWriterProvider)
            .appendProgressEntry(
              profileId: profile.id,
              groupId: profile.groupId,
              orderId: selected.orderId,
              memberId: profile.id,
              workDate: workDate,
              units: units,
              channel: _mode == _InputMode.voice ? 'voice' : 'manual',
              reportedByProfileId: profile.id,
              transcript: transcript,
            );
      } else {
        await ref
            .read(kuralviRepositoryProvider)
            .addProgress(selected.orderId, profile.id, units, transcript);
        ref.read(dataRevisionProvider.notifier).state++;
      }

      final newTotal = selected.completed + units;
      final spoken = isTa
          ? 'சேமிக்கப்பட்டது. $newTotal / ${selected.assigned}.'
          : 'Saved. $newTotal of ${selected.assigned}.';
      final toastText = online
          ? (isTa
                ? 'சேமிக்கப்பட்டது ✓ – தலைவி பார்க்கலாம்'
                : 'Saved ✓ – your leader can see it')
          : (isTa
                ? 'போனில் சேமிக்கப்பட்டது, இணையம் வந்ததும் அனுப்பப்படும்'
                : 'Saved on phone, will send when online');

      if (!mounted) return;
      setState(() {
        _parsedTranscript = null;
        _parsedUnits = null;
        _voiceInputController.clear();
        _typeNoteController.clear();
      });
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(toastText)));
      unawaited(speakUiSummary(ref, spoken));
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  Future<void> _showOrderPicker(
    List<_AssignmentOption> options,
    _AssignmentOption selected,
    bool isTa,
  ) async {
    final chosenId = await showModalBottomSheet<String>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                isTa ? 'வேலையைத் தேர்ந்தெடுக்கவும்' : 'Choose assignment',
                style: KuralviTypography.subtitle,
              ),
              const SizedBox(height: KuralviSpacing.s12),
              for (final opt in options)
                ListTile(
                  leading: Icon(
                    opt.orderId == selected.orderId
                        ? Icons.check_circle_rounded
                        : Icons.radio_button_unchecked_rounded,
                    color: opt.orderId == selected.orderId
                        ? KuralviColors.primary
                        : KuralviColors.textSecondary,
                  ),
                  title: Text(opt.shortProduct),
                  subtitle: Text(
                    '${opt.completed} / ${opt.assigned} ${opt.unit}',
                  ),
                  onTap: () => Navigator.of(ctx).pop(opt.orderId),
                ),
            ],
          ),
        ),
      ),
    );
    if (chosenId != null && mounted) {
      setState(() {
        _selectedOrderId = chosenId;
        _parsedTranscript = null;
        _parsedUnits = null;
        _validationError = null;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final online = ref.watch(onlineConnectivityProvider);
    final isDemo = ref.watch(demoModeProvider);
    final now = ref.watch(nowProvider)();
    ref.watch(dataRevisionProvider);

    return FutureBuilder<_ReportPageData>(
      future: _loadPageData(),
      builder: (context, snapshot) {
        final data =
            snapshot.data ??
            const _ReportPageData(
              options: <_AssignmentOption>[],
              selected: null,
              history: <_HistoryItem>[],
            );
        final selected = data.selected;

        return KuralviPageScaffold(
          title: isTa ? 'முன்னேற்றம் சொல்' : 'Report Progress',
          spokenSummary: selected == null
              ? (isTa ? 'வேலை இல்லை' : 'No active work')
              : '${selected.shortProduct}. '
                    '${selected.completed} / ${selected.assigned}.',
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (!online ||
                  ref.watch(cloudAiBudgetExhaustedProvider) ||
                  !ref.watch(appSettingsProvider).cloudAiConsented) ...[
                Padding(
                  padding: const EdgeInsets.only(bottom: KuralviSpacing.s12),
                  child: Align(
                    alignment: Alignment.centerLeft,
                    child: StatusChip(
                      key: const Key('offline_voice_still_works_chip'),
                      kind: StatusChipKind.onTrack,
                      labelOverride: isTa
                          ? 'ஆஃப்லைனிலும் குரல் வேலை செய்யும்'
                          : 'Offline voice still works',
                    ),
                  ),
                ),
              ],
              if (selected == null) ...[
                EmptyState(
                  icon: Icons.work_outline_rounded,
                  title: isTa ? 'வேலை இல்லை' : 'No active work',
                  hint: isTa
                      ? 'இன்னும் வேலை இல்லை. தலைவி இங்கே அனுப்புவார்.'
                      : 'No work yet. Your leader will send it here.',
                ),
              ] else ...[
                _OrderSelectorCard(
                  selected: selected,
                  canSwitch: data.options.length > 1,
                  isTa: isTa,
                  onTap: () => _showOrderPicker(data.options, selected, isTa),
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                SegmentedTabs<_InputMode>(
                  items: [
                    SegmentedTabItem(
                      value: _InputMode.voice,
                      label: isTa ? 'குரல்' : 'Voice',
                      icon: Icons.mic_rounded,
                    ),
                    SegmentedTabItem(
                      value: _InputMode.type,
                      label: isTa ? 'டைப்' : 'Type',
                      icon: Icons.dialpad_rounded,
                    ),
                  ],
                  selected: _mode,
                  onChanged: (next) {
                    setState(() {
                      _mode = next;
                      _validationError = null;
                    });
                  },
                ),
                const SizedBox(height: KuralviSpacing.cardGap),
                if (_mode == _InputMode.voice) ...[
                  SectionCard(
                    child: Column(
                      children: [
                        VoiceOrb(
                          key: const Key('m04_voice_mic_btn'),
                          size: 140,
                          state: _orbState,
                          audioLevel: _audioLevel,
                          showLabel: false,
                          onPressed: () => _onMicPressed(selected),
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                        Text(
                          _orbState == VoiceOrbState.listening
                              ? (isTa ? 'கேட்கிறேன்…' : 'Listening…')
                              : _orbState == VoiceOrbState.processing
                              ? (isTa
                                    ? 'புரிந்துகொள்கிறேன்…'
                                    : 'Understanding…')
                              : (isTa
                                    ? 'தட்டிக் கேட்டுக் கொள்ளுங்கள்'
                                    : 'Tap and speak'),
                          style: KuralviTypography.subtitle,
                          textAlign: TextAlign.center,
                        ),
                        if (_orbState == VoiceOrbState.listening) ...[
                          const SizedBox(height: KuralviSpacing.s12),
                          WaveformBar(
                            isListening: true,
                            audioLevel: _audioLevel,
                          ),
                          if (_liveTranscript.isNotEmpty) ...[
                            const SizedBox(height: KuralviSpacing.s8),
                            Text(
                              '"$_liveTranscript"',
                              style: KuralviTypography.body,
                              textAlign: TextAlign.center,
                            ),
                          ],
                        ],
                        const SizedBox(height: KuralviSpacing.s8),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            Flexible(
                              child: Text(
                                isTa
                                    ? 'எ.கா: இன்னைக்கு 20 பை முடிச்சேன்'
                                    : 'Example: இன்னைக்கு 20 பை முடிச்சேன்',
                                style: KuralviTypography.caption,
                                textAlign: TextAlign.center,
                              ),
                            ),
                            IconButton(
                              tooltip: isTa ? 'உதாரணம் கேட்க' : 'Hear example',
                              onPressed: () => unawaited(
                                speakUiSummary(
                                  ref,
                                  'இன்னைக்கு 20 பை முடிச்சேன்',
                                ),
                              ),
                              icon: const Icon(
                                Icons.volume_up_rounded,
                                size: 18,
                                color: KuralviColors.primary,
                              ),
                            ),
                          ],
                        ),
                        if (isDemo) ...[
                          const SizedBox(height: KuralviSpacing.s8),
                          TextField(
                            key: const Key('m04_voice_transcript_field'),
                            controller: _voiceInputController,
                            decoration: InputDecoration(
                              hintText: isTa
                                  ? 'குரல் வாக்கியம் உள்ளிடவும்'
                                  : 'Enter sample Tamil/English speech',
                              isDense: true,
                              border: const OutlineInputBorder(),
                            ),
                            onSubmitted: (val) =>
                                _parseTranscript(val, selected),
                          ),
                        ],
                      ],
                    ),
                  ),
                  if (_parsedTranscript != null) ...[
                    const SizedBox(height: KuralviSpacing.cardGap),
                    _ConfirmationCard(
                      transcript: _parsedTranscript!,
                      parsedUnits: _parsedUnits,
                      selected: selected,
                      validationError: _validationError,
                      saving: _saving,
                      isTa: isTa,
                      onEdit: () => _editParsedTranscript(selected),
                      onSave: _parsedUnits == null
                          ? null
                          : () => _saveProgress(
                              selected: selected,
                              units: _parsedUnits!,
                              transcript: _parsedTranscript!,
                            ),
                    ),
                  ] else if (_validationError != null) ...[
                    const SizedBox(height: KuralviSpacing.s12),
                    _GentleValidationBanner(message: _validationError!),
                  ],
                ] else ...[
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          isTa ? 'எத்தனை முடித்தீர்கள்?' : 'How many today?',
                          style: KuralviTypography.subtitle,
                        ),
                        const SizedBox(height: KuralviSpacing.s16),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            _StepperButton(
                              key: const Key('m04_stepper_minus'),
                              icon: Icons.remove_rounded,
                              onTap: () {
                                setState(() {
                                  _stepperUnits = math.max(
                                    1,
                                    _stepperUnits - 1,
                                  );
                                  _validationError = null;
                                });
                              },
                              onLongPress: () {
                                setState(() {
                                  _stepperUnits = math.max(
                                    1,
                                    _stepperUnits - 5,
                                  );
                                  _validationError = null;
                                });
                              },
                            ),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: KuralviSpacing.s24,
                              ),
                              child: Text(
                                '$_stepperUnits',
                                key: const Key('m04_stepper_value'),
                                style: KuralviTypography.display.copyWith(
                                  fontSize: 32,
                                  color: KuralviColors.primary,
                                ),
                              ),
                            ),
                            _StepperButton(
                              key: const Key('m04_stepper_plus'),
                              icon: Icons.add_rounded,
                              onTap: () {
                                setState(() {
                                  _stepperUnits += 1;
                                  _validationError = null;
                                });
                              },
                              onLongPress: () {
                                setState(() {
                                  _stepperUnits += 5;
                                  _validationError = null;
                                });
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: KuralviSpacing.s16),
                        TextField(
                          key: const Key('m04_type_note_field'),
                          controller: _typeNoteController,
                          decoration: InputDecoration(
                            labelText: isTa
                                ? 'குறிப்பு (விருப்பம்)'
                                : 'Optional note',
                            border: const OutlineInputBorder(),
                          ),
                        ),
                        if (_validationError != null) ...[
                          const SizedBox(height: KuralviSpacing.s12),
                          _GentleValidationBanner(message: _validationError!),
                        ],
                        const SizedBox(height: KuralviSpacing.s16),
                        PrimaryButton(
                          key: const Key('m04_type_save_btn'),
                          label: isTa ? 'சரி' : 'Save progress',
                          icon: Icons.check_rounded,
                          isLoading: _saving,
                          onPressed: () {
                            final note = _typeNoteController.text.trim();
                            final transcript = note.isEmpty
                                ? '$_stepperUnits ${selected.unit} completed'
                                : note;
                            unawaited(
                              _saveProgress(
                                selected: selected,
                                units: _stepperUnits,
                                transcript: transcript,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: KuralviSpacing.s24),
                Text(
                  isTa ? 'முன்னேற்ற வரலாறு' : 'Progress history',
                  style: KuralviTypography.subtitle,
                ),
                const SizedBox(height: KuralviSpacing.s8),
                if (data.history.isEmpty)
                  EmptyState(
                    icon: Icons.history_rounded,
                    title: isTa ? 'முன்னேற்ற வரலாறு' : 'Progress history',
                    hint: isTa
                        ? 'உங்கள் பதிவுகள் இங்கே தோன்றும்.'
                        : 'Your reports will appear here.',
                  )
                else
                  SectionCard(
                    padding: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (var i = 0; i < data.history.length; i++) ...[
                          if (i > 0)
                            const Divider(
                              height: 1,
                              color: KuralviColors.border,
                            ),
                          _HistoryRow(
                            item: data.history[i],
                            unit: selected.unit,
                            now: now,
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _OrderSelectorCard extends StatelessWidget {
  const _OrderSelectorCard({
    required this.selected,
    required this.canSwitch,
    required this.isTa,
    required this.onTap,
  });

  final _AssignmentOption selected;
  final bool canSwitch;
  final bool isTa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return SectionCard(
      padding: EdgeInsets.zero,
      child: InkWell(
        key: const Key('m04_order_selector'),
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        onTap: canSwitch ? onTap : null,
        child: Padding(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(
                  color: KuralviColors.tintMint,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: const Icon(
                  Icons.shopping_bag_outlined,
                  color: KuralviColors.primary,
                  size: 18,
                ),
              ),
              const SizedBox(width: KuralviSpacing.s12),
              Expanded(
                child: Text(
                  isTa
                      ? '${selected.shortProduct} · '
                            '${selected.completed} / ${selected.assigned}'
                      : 'For: ${selected.shortProduct} · '
                            '${selected.completed} / ${selected.assigned} done',
                  style: KuralviTypography.subtitle,
                ),
              ),
              if (canSwitch)
                const Icon(
                  Icons.keyboard_arrow_down_rounded,
                  color: KuralviColors.textSecondary,
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ConfirmationCard extends StatelessWidget {
  const _ConfirmationCard({
    required this.transcript,
    required this.parsedUnits,
    required this.selected,
    required this.validationError,
    required this.saving,
    required this.isTa,
    required this.onEdit,
    required this.onSave,
  });

  final String transcript;
  final int? parsedUnits;
  final _AssignmentOption selected;
  final String? validationError;
  final bool saving;
  final bool isTa;
  final VoidCallback onEdit;
  final VoidCallback? onSave;

  @override
  Widget build(BuildContext context) {
    final added = parsedUnits ?? 0;
    final newTotal = selected.completed + added;
    final previewProgress = selected.assigned <= 0
        ? 0.0
        : (newTotal / selected.assigned).clamp(0.0, 1.0);

    return SectionCard(
      key: const Key('m04_confirm_card'),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  isTa ? 'நீங்கள் சொன்னது:' : 'You said:',
                  style: KuralviTypography.label,
                ),
              ),
              IconButton(
                key: const Key('m04_edit_transcript_btn'),
                tooltip: isTa ? 'திருத்து' : 'Edit',
                onPressed: onEdit,
                icon: const Icon(
                  Icons.edit_outlined,
                  size: 18,
                  color: KuralviColors.primary,
                ),
              ),
            ],
          ),
          TranscriptBubble(text: transcript),
          if (parsedUnits != null) ...[
            const SizedBox(height: KuralviSpacing.s12),
            Text(
              isTa
                  ? 'இன்று $parsedUnits ${selected.unit}'
                  : '$parsedUnits ${selected.unit} today',
              style: KuralviTypography.display.copyWith(
                color: KuralviColors.primary,
              ),
            ),
            const SizedBox(height: KuralviSpacing.s4),
            Text(
              '${selected.completed} → $newTotal / ${selected.assigned}',
              style: KuralviTypography.subtitle,
            ),
            const SizedBox(height: KuralviSpacing.s8),
            KProgressBar(value: previewProgress),
          ],
          if (validationError != null) ...[
            const SizedBox(height: KuralviSpacing.s12),
            _GentleValidationBanner(message: validationError!),
          ],
          const SizedBox(height: KuralviSpacing.s16),
          PrimaryButton(
            key: const Key('m04_save_btn'),
            label: isTa ? 'சரி' : 'Save progress',
            icon: Icons.check_rounded,
            isLoading: saving,
            onPressed: validationError == null ? onSave : null,
          ),
        ],
      ),
    );
  }
}

class _GentleValidationBanner extends StatelessWidget {
  const _GentleValidationBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(KuralviSpacing.s12),
      decoration: BoxDecoration(
        color: KuralviColors.accentLight,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        message,
        style: KuralviTypography.caption.copyWith(
          color: KuralviColors.warning500,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class _StepperButton extends StatelessWidget {
  const _StepperButton({
    required this.icon,
    required this.onTap,
    required this.onLongPress,
    super.key,
  });

  final IconData icon;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: KuralviColors.primaryLight,
      borderRadius: BorderRadius.circular(14),
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: onTap,
        onLongPress: onLongPress,
        child: SizedBox(
          width: 52,
          height: 52,
          child: Icon(icon, color: KuralviColors.primary, size: 28),
        ),
      ),
    );
  }
}

class _HistoryRow extends StatelessWidget {
  const _HistoryRow({
    required this.item,
    required this.unit,
    required this.now,
  });

  final _HistoryItem item;
  final String unit;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: KuralviSpacing.s16,
        vertical: KuralviSpacing.s12,
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      '+${item.units} $unit',
                      style: KuralviTypography.subtitle.copyWith(
                        color: KuralviColors.primary,
                      ),
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    Text(
                      _relativeDate(item.reportedAt, now),
                      style: KuralviTypography.caption,
                    ),
                  ],
                ),
                if (item.transcript.trim().isNotEmpty) ...[
                  const SizedBox(height: 2),
                  Text(
                    item.transcript,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: KuralviTypography.caption,
                  ),
                ],
              ],
            ),
          ),
          const SizedBox(width: KuralviSpacing.s8),
          SyncStateIcon(state: item.syncState, showLabel: false),
        ],
      ),
    );
  }

  static String _relativeDate(DateTime dt, DateTime now) {
    final diff = now.difference(dt).inDays;
    if (diff <= 0) return 'Today';
    if (diff == 1) return 'Yesterday';
    return '$diff days ago';
  }
}

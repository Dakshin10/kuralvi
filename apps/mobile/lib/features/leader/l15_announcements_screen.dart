import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_api/kuralvi_api.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// L15 — Announcements (`docs/13` L15, `FR-17`):
/// Compose by voice or text, TTS preview, queue announcement, and track
/// per-member delivered / heard receipts.
class L15AnnouncementsScreen extends ConsumerStatefulWidget {
  const L15AnnouncementsScreen({super.key});

  @override
  ConsumerState<L15AnnouncementsScreen> createState() =>
      _L15AnnouncementsScreenState();
}

class _L15AnnouncementsScreenState
    extends ConsumerState<L15AnnouncementsScreen> {
  final _textCtrl = TextEditingController();
  bool _sending = false;
  bool _drafting = false;
  String? _statusMsg;

  @override
  void dispose() {
    _textCtrl.dispose();
    super.dispose();
  }

  Future<
    ({
      List<AnnouncementData> items,
      List<AnnouncementReceiptData> receipts,
      Map<String, String> memberNames,
    })
  >
  _load() async {
    final profile = ref.read(activeProfileProvider);
    final db = ref.read(appDbProvider);
    final items = await db.getAnnouncementsForGroup(profile.groupId);
    final receipts = await db.getAnnouncementReceiptsForGroup(profile.groupId);
    final members = await db.getMembersForGroup(profile.groupId);
    return (
      items: items,
      receipts: receipts,
      memberNames: {for (final m in members) m.id: m.displayName},
    );
  }

  Future<void> _draftWithAi() async {
    final gateway = ref.read(aiGatewayProvider);
    final isOnline = ref.read(onlineConnectivityProvider);
    final consented = ref.read(appSettingsProvider).cloudAiConsented;
    final budgetExhausted = ref.read(cloudAiBudgetExhaustedProvider);
    if (gateway == null || !isOnline || !consented || budgetExhausted) {
      setState(
        () => _statusMsg = !isOnline
            ? 'Offline — message will sync when back online.'
            : 'Cloud AI draft unavailable — type your message directly.',
      );
      return;
    }

    final topic = _textCtrl.text.trim().isEmpty
        ? 'Monthly SHG bag inspection meeting'
        : _textCtrl.text.trim();
    setState(() => _drafting = true);
    try {
      final res = await gateway.draftAnnouncement(topic: topic);
      if (!mounted) return;
      final isTa = ref.read(localeProvider).languageCode == 'ta';
      _textCtrl.text = isTa ? res.textTa : res.textEn;
      setState(
        () => _statusMsg = 'AI draft ready — review and edit before sending.',
      );
    } on ApiError catch (err) {
      if (err.statusCode == 429 || err.statusCode == 503) {
        ref.read(cloudAiBudgetExhaustedProvider.notifier).state = true;
      }
      if (!mounted) return;
      setState(() => _statusMsg = err.message);
    } on Object {
      if (!mounted) return;
      setState(
        () => _statusMsg =
            'Cloud AI draft unavailable — type your message directly.',
      );
    } finally {
      if (mounted) setState(() => _drafting = false);
    }
  }

  Future<void> _sendAnnouncement() async {
    final raw = _textCtrl.text.trim();
    if (raw.isEmpty || _sending) return;
    setState(() => _sending = true);
    try {
      final profile = ref.read(activeProfileProvider);
      await ref
          .read(opWriterProvider)
          .createAnnouncementWithReceipts(
            profileId: profile.id,
            groupId: profile.groupId,
            textTa: raw,
            textEn: raw,
          );
      _textCtrl.clear();
      unawaited(speakUiSummary(ref, raw));
      if (!mounted) return;
      setState(() => _statusMsg = 'Announcement queued for delivery.');
    } finally {
      if (mounted) setState(() => _sending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    ref.watch(dataRevisionProvider);

    return FutureBuilder(
      future: _load(),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final items = data?.items ?? const <AnnouncementData>[];
        final receipts = data?.receipts ?? const <AnnouncementReceiptData>[];

        return KuralviPageScaffold(
          title: l10n.l15Title,
          spokenSummary: l10n.l15Title,
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          const Text('Compose', style: KuralviTypography.title),
                          ActionChip(
                            avatar: const Icon(Icons.mic_rounded, size: 18),
                            label: const Text('Voice dictate sample'),
                            onPressed: () {
                              _textCtrl.text =
                                  'நாளை காலை 9 மணிக்கு பை தணிக்கை கூட்டம்.';
                              setState(() {});
                            },
                          ),
                          ActionChip(
                            key: const Key('l15_ai_draft_btn'),
                            avatar: const Icon(
                              Icons.auto_awesome_rounded,
                              size: 18,
                            ),
                            label: Text(_drafting ? 'Drafting...' : 'AI Draft'),
                            onPressed: _drafting
                                ? null
                                : () => unawaited(_draftWithAi()),
                          ),
                        ],
                      ),
                      const SizedBox(height: KuralviSpacing.s8),
                      TextField(
                        controller: _textCtrl,
                        maxLines: 3,
                        decoration: const InputDecoration(
                          labelText: 'Announcement message',
                        ),
                      ),
                      const SizedBox(height: KuralviSpacing.s12),
                      Wrap(
                        spacing: KuralviSpacing.s8,
                        runSpacing: KuralviSpacing.s8,
                        children: [
                          OutlinedButton.icon(
                            onPressed: () {
                              final txt = _textCtrl.text.trim();
                              if (txt.isEmpty) return;
                              unawaited(speakUiSummary(ref, txt));
                            },
                            icon: const Icon(Icons.volume_up_rounded),
                            label: const Text('Preview TTS'),
                          ),
                          FilledButton.icon(
                            onPressed: _sending ? null : _sendAnnouncement,
                            icon: const Icon(Icons.send_rounded),
                            label: const Text('Send'),
                          ),
                        ],
                      ),
                      if (_statusMsg != null) ...[
                        const SizedBox(height: KuralviSpacing.s8),
                        Text(
                          _statusMsg!,
                          style: KuralviTypography.caption.copyWith(
                            color: KuralviColors.success500,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: KuralviSpacing.s16),
              const Text('Sent Announcements', style: KuralviTypography.title),
              const SizedBox(height: KuralviSpacing.s8),
              for (final a in items)
                () {
                  final rec = receipts
                      .where((r) => r.announcementId == a.id)
                      .toList();
                  final deliveredCount = rec
                      .where((r) => r.deliveredAt != null)
                      .length;
                  final heardCount = rec.where((r) => r.heardAt != null).length;
                  return Card(
                    child: Padding(
                      padding: const EdgeInsets.all(KuralviSpacing.s12),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(a.textTa, style: KuralviTypography.body),
                          const SizedBox(height: KuralviSpacing.s4),
                          Text(
                            'Delivered ✓✓ $deliveredCount · '
                            'Heard 🔊 $heardCount / ${rec.length}',
                            style: KuralviTypography.caption,
                          ),
                        ],
                      ),
                    ),
                  );
                }(),
            ],
          ),
        );
      },
    );
  }
}

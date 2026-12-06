import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_mobile/core/voice/recorder/voice_recorder.dart';
import 'package:kuralvi_mobile/data/models/models.dart';
import 'package:kuralvi_mobile/features/member/direct_messages_section.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';
import 'package:kuralvi_mobile/widgets/item_sync_badge.dart';
import 'package:kuralvi_mobile/widgets/kuralvi_widgets.dart';

final class _MessagesViewData {
  const _MessagesViewData({
    required this.dbAnnouncements,
    required this.dbReceipts,
    required this.repoMessages,
  });

  final List<AnnouncementData> dbAnnouncements;
  final List<AnnouncementReceiptData> dbReceipts;
  final List<Message> repoMessages;
}

/// M10 — Member Messages tab showing direct leader messages and SHG
/// announcements, chat-style bubbles with TTS, and "Reply by voice".
class M10MessagesScreen extends ConsumerStatefulWidget {
  const M10MessagesScreen({super.key});

  @override
  ConsumerState<M10MessagesScreen> createState() => _M10MessagesScreenState();
}

class _M10MessagesScreenState extends ConsumerState<M10MessagesScreen> {
  Future<_MessagesViewData> _load(ActiveViewer viewer) async {
    final db = ref.read(appDbProvider);
    final dbAnnouncements = await ref
        .read(roleScopedRepoProvider)
        .getAnnouncements(viewer);
    final dbReceipts = await db.getAnnouncementReceiptsForMember(
      viewer.profileId,
    );
    final repoMessages = await ref
        .read(kuralviRepositoryProvider)
        .getMessages(viewer.profileId);

    return _MessagesViewData(
      dbAnnouncements: dbAnnouncements,
      dbReceipts: dbReceipts,
      repoMessages: repoMessages,
    );
  }

  Future<void> _openMessageThread({
    required Message message,
    required List<Message> allMessages,
    required ActiveProfile profile,
    required DateTime now,
    required bool isTa,
  }) async {
    if (!message.isRead) {
      await ref.read(kuralviRepositoryProvider).markMessageRead(message.id);
      ref.read(dataRevisionProvider.notifier).state++;
    }
    if (!mounted) return;

    final threadReplies = allMessages
        .where(
          (m) =>
              m.id != message.id &&
              m.senderName == profile.name &&
              m.recipientMemberId == profile.id,
        )
        .toList();

    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _MessageThreadSheet(
        initialMessage: message.copyWith(isRead: true),
        initialReplies: threadReplies,
        profile: profile,
        now: now,
        isTa: isTa,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final isTa = ref.watch(localeProvider).languageCode == 'ta';
    final now = ref.watch(nowProvider)();
    ref.watch(dataRevisionProvider);

    final viewer = ActiveViewer(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role == Role.leader ? Role.member : profile.role,
    );

    return FutureBuilder<_MessagesViewData>(
      future: _load(viewer),
      builder: (context, snapshot) {
        final data = snapshot.data;
        final dbAnnouncements =
            data?.dbAnnouncements ?? const <AnnouncementData>[];
        final dbReceipts =
            data?.dbReceipts ?? const <AnnouncementReceiptData>[];
        final repoMessages = data?.repoMessages ?? const <Message>[];

        if (dbAnnouncements.isNotEmpty) {
          final heardByAnnouncementId = {
            for (final r in dbReceipts)
              if (r.heardAt != null) r.announcementId,
          };
          return KuralviPageScaffold(
            title: l10n.m10Title,
            isTabRoot: true,
            spokenSummary: '${l10n.m10Title}. ${dbAnnouncements.length}',
            body: ListView(
              padding: kuralviScreenPadding(context),
              children: [
                DirectMessagesSection(memberId: profile.id),
                for (final item in dbAnnouncements) ...[
                  SectionCard(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        StatusPill(
                          variant: heardByAnnouncementId.contains(item.id)
                              ? StatusPillVariant.done
                              : StatusPillVariant.payNow,
                          label: heardByAnnouncementId.contains(item.id)
                              ? l10n.m10Heard
                              : l10n.m10Unheard,
                        ),
                        const SizedBox(height: KuralviSpacing.s8),
                        Text(
                          isTa ? item.textTa : item.textEn,
                          style: KuralviTypography.body,
                        ),
                        const SizedBox(height: KuralviSpacing.s12),
                        PrimaryButton(
                          key: ValueKey<String>('m10_play_${item.id}'),
                          onPressed: () async {
                            final text = isTa ? item.textTa : item.textEn;
                            unawaited(speakUiSummary(ref, text));
                            await ref
                                .read(opWriterProvider)
                                .markAnnouncementHeard(
                                  profileId: profile.id,
                                  groupId: profile.groupId,
                                  announcementId: item.id,
                                  memberId: profile.id,
                                );
                          },
                          icon: Icons.play_arrow_rounded,
                          label: l10n.m10Play,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
              ],
            ),
          );
        }

        final visibleMessages = repoMessages
            .where((m) => m.senderName != profile.name)
            .toList(growable: false);
        final unreadCount = visibleMessages.where((m) => !m.isRead).length;

        return KuralviPageScaffold(
          title: isTa ? 'செய்திகள்' : 'Messages',
          isTabRoot: true,
          spokenSummary: isTa
              ? 'செய்திகள். $unreadCount புதிய செய்திகள்.'
              : 'Messages. $unreadCount unread.',
          body: ListView(
            padding: kuralviScreenPadding(context),
            children: [
              if (visibleMessages.isEmpty)
                EmptyState(
                  icon: Icons.chat_bubble_outline_rounded,
                  title: isTa ? 'செய்திகள்' : 'Messages',
                  hint: isTa ? 'புதிய செய்திகள் இல்லை.' : 'No messages yet.',
                )
              else
                for (final msg in visibleMessages) ...[
                  _MessageInboxCard(
                    message: msg,
                    now: now,
                    isTa: isTa,
                    onTap: () => _openMessageThread(
                      message: msg,
                      allMessages: repoMessages,
                      profile: profile,
                      now: now,
                      isTa: isTa,
                    ),
                  ),
                  const SizedBox(height: KuralviSpacing.s12),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _MessageInboxCard extends StatelessWidget {
  const _MessageInboxCard({
    required this.message,
    required this.now,
    required this.isTa,
    required this.onTap,
  });

  final Message message;
  final DateTime now;
  final bool isTa;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final isAnnouncement = message.kind == MessageKind.announcement;

    return Material(
      color: isAnnouncement ? KuralviColors.tintSand : KuralviColors.surface,
      borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
      child: InkWell(
        key: Key('m10_msg_${message.id}'),
        borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(KuralviSpacing.s16),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(KuralviSpacing.radiusCard),
            border: Border.all(color: KuralviColors.border),
          ),
          child: Row(
            children: [
              if (isAnnouncement)
                Container(
                  width: 42,
                  height: 42,
                  decoration: const BoxDecoration(
                    color: KuralviColors.accentLight,
                    shape: BoxShape.circle,
                  ),
                  child: const Icon(
                    Icons.campaign_outlined,
                    color: KuralviColors.warning500,
                    size: 22,
                  ),
                )
              else
                MemberAvatar(name: message.senderName, size: 42),
              const SizedBox(width: KuralviSpacing.s12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            message.senderName,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KuralviTypography.subtitle.copyWith(
                              fontWeight: message.isRead
                                  ? FontWeight.w500
                                  : FontWeight.w700,
                            ),
                          ),
                        ),
                        const SizedBox(width: KuralviSpacing.s8),
                        Flexible(
                          child: Text(
                            _relativeDate(message.sentAt, now, isTa: isTa),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: KuralviTypography.caption,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      message.body,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: KuralviTypography.body.copyWith(
                        color: KuralviColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              if (!message.isRead) ...[
                const SizedBox(width: KuralviSpacing.s8),
                Container(
                  key: Key('m10_unread_dot_${message.id}'),
                  width: 10,
                  height: 10,
                  decoration: const BoxDecoration(
                    color: KuralviColors.primary,
                    shape: BoxShape.circle,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _MessageThreadSheet extends ConsumerStatefulWidget {
  const _MessageThreadSheet({
    required this.initialMessage,
    required this.initialReplies,
    required this.profile,
    required this.now,
    required this.isTa,
  });

  final Message initialMessage;
  final List<Message> initialReplies;
  final ActiveProfile profile;
  final DateTime now;
  final bool isTa;

  @override
  ConsumerState<_MessageThreadSheet> createState() =>
      _MessageThreadSheetState();
}

class _MessageThreadSheetState extends ConsumerState<_MessageThreadSheet> {
  late List<Message> _replies;
  VoiceRecorder? _activeRecorder;
  bool _recording = false;

  @override
  void initState() {
    super.initState();
    _replies = [...widget.initialReplies];
  }

  Future<void> _replyByVoice() async {
    if (_recording) {
      await _activeRecorder?.stopByUser();
      return;
    }
    setState(() => _recording = true);

    final online = ref.read(onlineConnectivityProvider);
    final recorder = ref.read(voiceRecorderFactoryProvider)();
    _activeRecorder = recorder;
    var transcript = widget.isTa ? 'நன்றி, புரிந்தது.' : 'Thank you, noted.';
    try {
      await recorder.startFromUserTap();
      final capture = await recorder.waitForStop();
      await recorder.dispose();
      _activeRecorder = null;
      final outcome = await ref
          .read(sttRouterProvider)
          .transcribeWithRetry(
            pcm16Mono16k: capture.pcm16Mono16k,
            cloudAiConsented: ref.read(appSettingsProvider).cloudAiConsented,
            isOnline: online,
            locale: widget.isTa ? 'ta-IN' : 'en-IN',
          );
      if (outcome.result.transcript.trim().isNotEmpty) {
        transcript = outcome.result.transcript.trim();
      }
    } on Object catch (_) {
      await recorder.dispose();
      _activeRecorder = null;
    }

    final saved = await ref
        .read(kuralviRepositoryProvider)
        .sendMemberReply(
          memberId: widget.profile.id,
          senderName: widget.profile.name,
          body: transcript,
        );
    if (!online) {
      ref.read(pendingSyncItemIdsProvider.notifier).state = {
        ...ref.read(pendingSyncItemIdsProvider),
        saved.id,
      };
      ref.read(syncStateProvider.notifier).state = SyncVisualState.queued;
    }
    ref.read(dataRevisionProvider.notifier).state++;

    if (!mounted) return;
    setState(() {
      _replies.add(saved);
      _recording = false;
    });

    final note = online
        ? (widget.isTa ? 'பதில் அனுப்பப்பட்டது' : 'Voice reply sent')
        : (widget.isTa
              ? 'போனில் சேமிக்கப்பட்டது · இணையம் வந்ததும் அனுப்பப்படும்'
              : 'Saved on phone · will send when online');
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(note)));
  }

  @override
  Widget build(BuildContext context) {
    final msg = widget.initialMessage;
    final isAnnouncement = msg.kind == MessageKind.announcement;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(KuralviSpacing.s16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                if (isAnnouncement)
                  const Icon(
                    Icons.campaign_outlined,
                    color: KuralviColors.warning500,
                  )
                else
                  MemberAvatar(name: msg.senderName, size: 36),
                const SizedBox(width: KuralviSpacing.s12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(msg.senderName, style: KuralviTypography.subtitle),
                      Text(
                        _relativeDate(
                          msg.sentAt,
                          widget.now,
                          isTa: widget.isTa,
                        ),
                        style: KuralviTypography.caption,
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: KuralviSpacing.s16),
            // Incoming bubble with speaker button
            Align(
              alignment: Alignment.centerLeft,
              child: Container(
                padding: const EdgeInsets.all(KuralviSpacing.s12),
                decoration: BoxDecoration(
                  color: isAnnouncement
                      ? KuralviColors.tintSand
                      : KuralviColors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: KuralviColors.border),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Flexible(
                      child: Text(msg.body, style: KuralviTypography.body),
                    ),
                    const SizedBox(width: KuralviSpacing.s8),
                    IconButton(
                      key: Key('m10_bubble_speak_${msg.id}'),
                      tooltip: widget.isTa ? 'வாசிக்க' : 'Read aloud',
                      onPressed: () => unawaited(speakUiSummary(ref, msg.body)),
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        color: KuralviColors.primary,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            for (final reply in _replies) ...[
              const SizedBox(height: KuralviSpacing.s8),
              Align(
                alignment: Alignment.centerRight,
                child: Container(
                  padding: const EdgeInsets.all(KuralviSpacing.s12),
                  decoration: BoxDecoration(
                    color: KuralviColors.primaryLight,
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Flexible(
                        child: Text(
                          reply.body,
                          style: KuralviTypography.body.copyWith(
                            color: KuralviColors.primaryDark,
                          ),
                        ),
                      ),
                      const SizedBox(width: KuralviSpacing.s4),
                      ItemSyncBadge(itemId: reply.id),
                    ],
                  ),
                ),
              ),
            ],
            if (msg.body.startsWith('New order')) ...[
              const SizedBox(height: KuralviSpacing.s12),
              SecondaryButton(
                key: const Key('m10_open_work_btn'),
                label: widget.isTa ? 'என் வேலையைப் பார்' : 'Open My Work',
                icon: Icons.work_outline_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                  context.go('/m/work');
                },
              ),
            ],
            const SizedBox(height: KuralviSpacing.s16),
            PrimaryButton(
              key: const Key('m10_reply_voice_btn'),
              label: _recording
                  ? (widget.isTa ? 'நிறுத்தி அனுப்பு' : 'Tap to send')
                  : (widget.isTa ? 'குரலில் பதில் சொல்' : 'Reply by voice'),
              icon: _recording ? Icons.stop_rounded : Icons.mic_rounded,
              onPressed: _replyByVoice,
            ),
          ],
        ),
      ),
    );
  }
}

String _relativeDate(DateTime dt, DateTime now, {required bool isTa}) {
  final days = math.max(0, now.difference(dt).inDays);
  if (days == 0) return isTa ? 'இன்று' : 'Today';
  if (days == 1) return isTa ? 'நேற்று' : '1 day ago';
  return isTa ? '$days நாட்களுக்கு முன்' : '$days days ago';
}

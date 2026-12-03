import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_l10n/kuralvi_l10n.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/app/shells.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/repositories/role_scoped_repository.dart';
import 'package:kuralvi_ui/kuralvi_ui.dart';

/// M10 — Group announcements & voice messages with TTS play + delivered/heard
/// receipt generation via `OpWriter` (`docs/12` M10, `FR-17`).
class M10MessagesScreen extends ConsumerWidget {
  const M10MessagesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = KuralviLocalizations.of(context);
    final profile = ref.watch(activeProfileProvider);
    final isTamil = ref.watch(localeProvider).languageCode == 'ta';
    ref.watch(dataRevisionProvider);

    final viewer = ActiveViewer(
      profileId: profile.id,
      groupId: profile.groupId,
      role: profile.role == Role.leader ? Role.member : profile.role,
    );

    return FutureBuilder<
      (List<AnnouncementData>, List<AnnouncementReceiptData>)
    >(
      future: Future(() async {
        final db = ref.read(appDbProvider);
        final list = await ref
            .read(roleScopedRepoProvider)
            .getAnnouncements(viewer);
        final receipts = await db.getAnnouncementReceiptsForMember(profile.id);
        return (list, receipts);
      }),
      builder: (context, snapshot) {
        final announcements = snapshot.data?.$1 ?? const <AnnouncementData>[];
        final receipts = snapshot.data?.$2 ?? const <AnnouncementReceiptData>[];
        final heardByAnnouncementId = {
          for (final r in receipts)
            if (r.heardAt != null) r.announcementId,
        };

        return KuralviPageScaffold(
          title: 'M10 · ${l10n.m10Title}',
          spokenSummary: '${l10n.m10Title}. ${announcements.length}',
          body: announcements.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(KuralviSpacing.s24),
                    child: Text(
                      isTamil
                          ? 'புதிய செய்திகள் இல்லை.'
                          : 'No group messages yet.',
                      style: KuralviTypography.body,
                    ),
                  ),
                )
              : ListView(
                  padding: const EdgeInsets.all(KuralviSpacing.s16),
                  children: [
                    for (final item in announcements) ...[
                      Card(
                        child: Padding(
                          padding: const EdgeInsets.all(KuralviSpacing.s16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    heardByAnnouncementId.contains(item.id)
                                        ? Icons.mark_chat_read_rounded
                                        : Icons.fiber_manual_record_rounded,
                                    size: 16,
                                    color:
                                        heardByAnnouncementId.contains(item.id)
                                        ? KuralviColors.success500
                                        : KuralviColors.primary500,
                                  ),
                                  const SizedBox(width: KuralviSpacing.s8),
                                  Text(
                                    heardByAnnouncementId.contains(item.id)
                                        ? l10n.m10Heard
                                        : l10n.m10Unheard,
                                    style: KuralviTypography.caption,
                                  ),
                                ],
                              ),
                              const SizedBox(height: KuralviSpacing.s8),
                              Text(
                                isTamil ? item.textTa : item.textEn,
                                style: KuralviTypography.body,
                              ),
                              const SizedBox(height: KuralviSpacing.s12),
                              FilledButton.icon(
                                key: ValueKey<String>('m10_play_${item.id}'),
                                onPressed: () async {
                                  final text = isTamil
                                      ? item.textTa
                                      : item.textEn;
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
                                icon: const Icon(Icons.play_arrow_rounded),
                                label: Text(l10n.m10Play),
                              ),
                            ],
                          ),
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

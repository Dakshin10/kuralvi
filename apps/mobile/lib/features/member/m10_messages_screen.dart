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
          title: l10n.m10Title,
          isTabRoot: true,
          spokenSummary: '${l10n.m10Title}. ${announcements.length}',
          body: announcements.isEmpty
              ? Center(
                  child: Padding(
                    padding: kuralviScreenPadding(context),
                    child: EmptyState(
                      icon: Icons.chat_bubble_outline_rounded,
                      title: l10n.m10Title,
                      hint: isTamil
                          ? 'புதிய செய்திகள் இல்லை.'
                          : 'No group messages yet.',
                    ),
                  ),
                )
              : ListView(
                  padding: kuralviScreenPadding(context),
                  children: [
                    for (final item in announcements) ...[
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
                              isTamil ? item.textTa : item.textEn,
                              style: KuralviTypography.body,
                            ),
                            const SizedBox(height: KuralviSpacing.s12),
                            PrimaryButton(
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
      },
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:kuralvi_mobile/app/providers.dart';
import 'package:kuralvi_mobile/theme/kuralvi_theme.dart';

/// Per-item sync state indicator:
/// - Grey cloud-upload icon when created/queued offline
/// - Green tick for 3 seconds right after syncing
/// - Nothing once settled
class ItemSyncBadge extends ConsumerWidget {
  const ItemSyncBadge({
    required this.itemId,
    this.isPendingOverride = false,
    super.key,
  });

  final String itemId;
  final bool isPendingOverride;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pendingIds = ref.watch(pendingSyncItemIdsProvider);
    final recentIds = ref.watch(recentlySyncedItemIdsProvider);
    final queuedPayments = ref.watch(queuedPaymentIdsProvider);

    final isPending =
        isPendingOverride ||
        pendingIds.contains(itemId) ||
        queuedPayments.contains(itemId);

    if (isPending) {
      return Icon(
        Icons.cloud_upload_outlined,
        key: Key('item_sync_pending_$itemId'),
        size: 16,
        color: KuralviColors.textSecondary,
      );
    }

    if (recentIds.contains(itemId)) {
      return Icon(
        Icons.check_circle_rounded,
        key: Key('item_sync_done_$itemId'),
        size: 16,
        color: KuralviColors.success,
      );
    }

    return const SizedBox.shrink();
  }
}

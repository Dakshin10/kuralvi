import 'package:flutter/services.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';

enum KuralviNotificationKind {
  newTask('new_task'),
  reportReminder7Pm('report_reminder_7pm'),
  taskChanged('task_changed'),
  ledgerPublished('ledger_published');

  const KuralviNotificationKind(this.wireName);
  final String wireName;
}

final class ScheduledLocalNotification {
  const ScheduledLocalNotification({
    required this.id,
    required this.kind,
    required this.titleTa,
    required this.bodyTa,
    required this.titleEn,
    required this.bodyEn,
    required this.deepLink,
    required this.scheduledAtUtc,
    required this.recipientProfileId,
  });

  final String id;
  final KuralviNotificationKind kind;
  final String titleTa;
  final String bodyTa;
  final String titleEn;
  final String bodyEn;
  final String deepLink;
  final DateTime scheduledAtUtc;
  final String recipientProfileId;
}

abstract interface class LocalNotificationAdapter {
  Future<void> schedule(ScheduledLocalNotification notification);

  Future<void> cancel(String id);
}

final class InMemoryNotificationAdapter implements LocalNotificationAdapter {
  final List<ScheduledLocalNotification> scheduled =
      <ScheduledLocalNotification>[];
  final List<String> cancelledIds = <String>[];

  @override
  Future<void> schedule(ScheduledLocalNotification notification) async {
    scheduled
      ..removeWhere((n) => n.id == notification.id)
      ..add(notification);
  }

  @override
  Future<void> cancel(String id) async {
    cancelledIds.add(id);
    scheduled.removeWhere((n) => n.id == id);
  }
}

/// Invokes Android local notifications via `MethodChannel` without extra
/// dependencies outside `docs/08-tech-stack.md`.
final class PlatformNotificationAdapter implements LocalNotificationAdapter {
  static const MethodChannel _channel = MethodChannel(
    'in.kuralvi/notifications',
  );

  @override
  Future<void> schedule(ScheduledLocalNotification notification) async {
    try {
      await _channel.invokeMethod<void>('schedule', <String, Object?>{
        'id': notification.id,
        'kind': notification.kind.wireName,
        'title_ta': notification.titleTa,
        'body_ta': notification.bodyTa,
        'title_en': notification.titleEn,
        'body_en': notification.bodyEn,
        'deep_link': notification.deepLink,
        'trigger_at_ms': notification.scheduledAtUtc.millisecondsSinceEpoch,
        'recipient_profile_id': notification.recipientProfileId,
      });
    } on MissingPluginException {
      // Headless / desktop / test host has no native notification service.
    }
  }

  @override
  Future<void> cancel(String id) async {
    try {
      await _channel.invokeMethod<void>('cancel', <String, Object?>{'id': id});
    } on MissingPluginException {
      // Headless / desktop / test host has no native notification service.
    }
  }
}

/// Schedules offline-capable local notifications after sync pulls and at 7 pm
/// daily if no member progress entry exists for today (`docs/11` §7, Phase 7 #4).
final class NotificationScheduler {
  NotificationScheduler({
    required KuralviDatabase db,
    LocalNotificationAdapter? adapter,
    DateTime Function()? nowProvider,
  }) : _db = db,
       _adapter = adapter ?? PlatformNotificationAdapter(),
       _nowProvider = nowProvider ?? DateTime.now;

  final KuralviDatabase _db;
  final LocalNotificationAdapter _adapter;
  final DateTime Function() _nowProvider;

  /// Evaluates newly pulled sync changes plus the member's daily report status
  /// and schedules local notifications with `kuralvi://` deep links (`docs/11` §7).
  Future<List<ScheduledLocalNotification>> schedulePostPull({
    required String profileId,
    required String groupId,
    required Role role,
    required List<({String entity, String entityId, int version})>
    pulledEntities,
  }) async {
    final nowUtc = _nowProvider().toUtc();
    final emitted = <ScheduledLocalNotification>[];

    for (final change in pulledEntities) {
      if (change.entity == 'allocation_line') {
        final orderId = await _resolveOrderIdForAllocation(change.entityId);
        if (orderId == null) continue;
        final isReassignment = change.version > 1;
        final notif = ScheduledLocalNotification(
          id: 'alloc_${orderId}_v${change.version}_$profileId',
          kind: isReassignment
              ? KuralviNotificationKind.taskChanged
              : KuralviNotificationKind.newTask,
          titleTa: isReassignment
              ? 'வேலை அளவு மாற்றப்பட்டுள்ளது'
              : 'புதிய வேலை ஒதுக்கப்பட்டது',
          bodyTa: isReassignment
              ? 'உங்கள் இன்றைய இலக்கைப் பார்க்கவும்'
              : 'ஆர்டர் விவரத்தைப் பார்த்து வேலையைத் தொடங்கவும்',
          titleEn: isReassignment ? 'Task changed' : 'New task assigned',
          bodyEn: isReassignment
              ? 'Your allocation was updated. Tap to view target.'
              : 'New work is ready. Tap to view your task.',
          deepLink: 'kuralvi://m/work/$orderId',
          scheduledAtUtc: nowUtc,
          recipientProfileId: profileId,
        );
        await _adapter.schedule(notif);
        emitted.add(notif);
      } else if (change.entity == 'ledger') {
        final ledger = await _db.getLedgerById(change.entityId);
        if (ledger != null && ledger.status == 'published') {
          final notif = ScheduledLocalNotification(
            id: 'ledger_${ledger.id}_$profileId',
            kind: KuralviNotificationKind.ledgerPublished,
            titleTa: 'பட்டுவாடா வெளியிடப்பட்டது',
            bodyTa: 'உங்கள் சம்பளத்தைக் கேட்டு ஒப்புதல் அளிக்கவும்',
            titleEn: 'Ledger published',
            bodyEn: 'Check your earnings and confirm payout.',
            deepLink: 'kuralvi://m/earnings',
            scheduledAtUtc: nowUtc,
            recipientProfileId: profileId,
          );
          await _adapter.schedule(notif);
          emitted.add(notif);
        }
      }
    }

    if (role == Role.member || role == Role.approver) {
      final reminder = await schedule7PmReminderIfNeeded(
        profileId: profileId,
        groupId: groupId,
      );
      if (reminder != null) {
        emitted.add(reminder);
      }
    }

    return emitted;
  }

  /// Schedules a 7:00 pm local progress reminder if [profileId] has no progress
  /// recorded today; cancels any existing reminder otherwise.
  Future<ScheduledLocalNotification?> schedule7PmReminderIfNeeded({
    required String profileId,
    required String groupId,
  }) async {
    final reminderId = 'reminder_7pm_$profileId';
    final nowLocal = _nowProvider().toLocal();
    final todayIso = _isoDate(nowLocal);

    final orders = await _db.getOrdersForGroup(groupId);
    var hasActiveWork = false;
    var reportedToday = false;

    for (final o in orders) {
      if (o.status != OrderStatus.allocated.name &&
          o.status != OrderStatus.inProgress.name) {
        continue;
      }
      final allocs = await _db.getAllocationLinesForOrder(o.id);
      if (allocs.any((a) => a.memberId == profileId && a.units > 0)) {
        hasActiveWork = true;
      }
      final entries = await _db.getProgressEntriesForOrder(o.id);
      if (entries.any(
        (e) => e.memberId == profileId && e.workDate == todayIso,
      )) {
        reportedToday = true;
        break;
      }
    }

    if (reportedToday || !hasActiveWork) {
      await _adapter.cancel(reminderId);
      return null;
    }

    var target7Pm = DateTime(nowLocal.year, nowLocal.month, nowLocal.day, 19);
    if (!target7Pm.isAfter(nowLocal)) {
      target7Pm = target7Pm.add(const Duration(days: 1));
    }

    final notif = ScheduledLocalNotification(
      id: reminderId,
      kind: KuralviNotificationKind.reportReminder7Pm,
      titleTa: 'இன்றைய வேலையைப் பதிவு செய்யுங்கள்',
      bodyTa: 'இன்று முடித்த பைகளின் எண்ணிக்கையைச் சொல்லுங்கள்',
      titleEn: "Report today's work",
      bodyEn: 'Tap to speak how many bags you finished today.',
      deepLink: 'kuralvi://m/speak?intent=report',
      scheduledAtUtc: target7Pm.toUtc(),
      recipientProfileId: profileId,
    );
    await _adapter.schedule(notif);
    return notif;
  }

  Future<String?> _resolveOrderIdForAllocation(String allocationLineId) async {
    final snap = await _db.getLocalEntitySnapshot(
      'allocation_line',
      allocationLineId,
    );
    return snap?['order_id'] as String?;
  }

  static String _isoDate(DateTime d) {
    final y = d.year.toString().padLeft(4, '0');
    final m = d.month.toString().padLeft(2, '0');
    final day = d.day.toString().padLeft(2, '0');
    return '$y-$m-$day';
  }
}

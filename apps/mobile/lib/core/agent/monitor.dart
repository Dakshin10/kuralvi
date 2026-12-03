import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/agent/proposals.dart';
import 'package:kuralvi_mobile/core/agent/tools.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:workmanager/workmanager.dart';

const String kMonitorOneOffUniqueName = 'kuralvi_daily_monitor_0800';
const String kMonitorOneOffTaskName = 'kuralviDailyMonitor0800';

/// Abstraction over WorkManager one-time job scheduling (`docs/19` ADR-23).
/// Never relies on Android periodic work for 08:00 daily monitoring.
abstract interface class MonitorWorkScheduler {
  Future<void> scheduleDaily0800OneOff({
    required String uniqueName,
    required Duration initialDelay,
  });

  Future<void> cancelDailyMonitor({required String uniqueName});
}

/// Real Android WorkManager implementation using rescheduled one-time tasks
/// (`ADR-23`), never `registerPeriodicTask`.
final class WorkmanagerMonitorScheduler implements MonitorWorkScheduler {
  WorkmanagerMonitorScheduler({Workmanager? workmanager})
    : _workmanager = workmanager ?? Workmanager();

  final Workmanager _workmanager;

  @override
  Future<void> scheduleDaily0800OneOff({
    required String uniqueName,
    required Duration initialDelay,
  }) {
    return _workmanager.registerOneOffTask(
      uniqueName,
      kMonitorOneOffTaskName,
      initialDelay: initialDelay,
      existingWorkPolicy: ExistingWorkPolicy.replace,
    );
  }

  @override
  Future<void> cancelDailyMonitor({required String uniqueName}) {
    return _workmanager.cancelByUniqueName(uniqueName);
  }
}

final class MonitorTickResult {
  const MonitorTickResult({
    required this.alertsCreated,
    required this.inboxProposals,
  });

  final int alertsCreated;
  final List<Proposal<Object?>> inboxProposals;
}

/// Proactive order monitor (`docs/03` §5.3–5.4, `07` §4, `ADR-23`):
/// runs on app open, on every progress save, and via a rescheduled one-time
/// WorkManager task near 08:00 local time.
final class OrderMonitor {
  OrderMonitor({
    required KuralviDatabase db,
    required AgentToolExecutor tools,
    required ApprovalGate gate,
    MonitorWorkScheduler? scheduler,
    DateTime Function()? nowProvider,
  }) : _db = db,
       _tools = tools,
       _gate = gate,
       _scheduler = scheduler,
       _nowProvider = nowProvider ?? DateTime.now;

  final KuralviDatabase _db;
  final AgentToolExecutor _tools;
  final ApprovalGate _gate;
  final MonitorWorkScheduler? _scheduler;
  final DateTime Function() _nowProvider;

  Future<void> scheduleNext0800() async {
    final scheduler = _scheduler;
    if (scheduler == null) return;
    final nowLocal = _nowProvider().toLocal();
    var target = DateTime(nowLocal.year, nowLocal.month, nowLocal.day, 8);
    if (!target.isAfter(nowLocal)) {
      target = target.add(const Duration(days: 1));
    }
    await scheduler.scheduleDaily0800OneOff(
      uniqueName: kMonitorOneOffUniqueName,
      initialDelay: target.difference(nowLocal),
    );
  }

  /// App-open / 08:00 tick across all active allocated/in-progress orders.
  Future<MonitorTickResult> runOnAppOpen({required String groupId}) async {
    await scheduleNext0800();
    final actor = await _resolveMonitorActor(groupId);
    if (actor == null) {
      return const MonitorTickResult(alertsCreated: 0, inboxProposals: []);
    }

    final orders = await _db.getOrdersForGroup(groupId);
    var totalAlertsCreated = 0;

    for (final order in orders) {
      if (order.status != OrderStatus.allocated.name &&
          order.status != OrderStatus.inProgress.name) {
        continue;
      }
      totalAlertsCreated += await _evaluateOrder(
        actor: actor,
        orderId: order.id,
      );
    }

    final inbox = await _loadPendingInbox(groupId);
    return MonitorTickResult(
      alertsCreated: totalAlertsCreated,
      inboxProposals: inbox,
    );
  }

  /// Immediate reaction on every progress save (`docs/19` ADR-23): supersedes
  /// stale proposals on the order and regenerates alerts/proposals if late.
  Future<MonitorTickResult> onProgressSaved({
    required String groupId,
    required String orderId,
  }) async {
    final actor = await _resolveMonitorActor(groupId);
    if (actor == null) {
      return const MonitorTickResult(alertsCreated: 0, inboxProposals: []);
    }

    await _gate.supersedePendingForOrder(
      orderId: orderId,
      groupId: groupId,
      profileId: actor.profileId,
    );

    final created = await _evaluateOrder(actor: actor, orderId: orderId);
    final inbox = await _loadPendingInbox(groupId);
    return MonitorTickResult(alertsCreated: created, inboxProposals: inbox);
  }

  Future<int> _evaluateOrder({
    required ToolActor actor,
    required String orderId,
  }) async {
    final monRes = await _tools.monitorOrder(
      actor: actor,
      input: <String, Object?>{'order_id': orderId},
    );
    if (monRes is! Ok<ToolResult<MonitorOutput>>) return 0;

    final output = monRes.value.data;
    final openAlerts = await _db.getDelayAlertsForOrder(orderId);
    final hasOpenAlert = openAlerts.any((a) => a.status == 'open');

    if (output.forecast.alertRequired || hasOpenAlert) {
      final existingProps = await _db.getProposalsForOrder(orderId);
      final hasPendingReassignment = existingProps.any(
        (p) =>
            p.status == ProposalStatus.pending.name &&
            p.kind == ProposalKind.reassignment.name,
      );
      if (!hasPendingReassignment) {
        await _tools.proposeReassignmentTool(
          actor: actor,
          input: <String, Object?>{'order_id': orderId},
        );
      }
    }
    return output.openAlertsCreated;
  }

  Future<ToolActor?> _resolveMonitorActor(String groupId) async {
    final members = await _db.getMembersForGroup(groupId);
    if (members.isEmpty) return null;
    final leader =
        members.where((m) => m.role == Role.leader.name).firstOrNull ??
        members.first;
    return ToolActor(
      profileId: leader.id,
      groupId: groupId,
      role: Role.values.firstWhere(
        (r) => r.name == leader.role,
        orElse: () => Role.leader,
      ),
    );
  }

  Future<List<Proposal<Object?>>> _loadPendingInbox(String groupId) async {
    final rows = await _db.getPendingProposalsForGroup(groupId);
    return [for (final r in rows) proposalFromRow(r)];
  }
}

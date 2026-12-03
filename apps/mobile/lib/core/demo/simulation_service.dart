import 'dart:io';

import 'package:kuralvi_domain/kuralvi_domain.dart' as dom;
import 'package:kuralvi_mobile/core/agent/monitor.dart';
import 'package:kuralvi_mobile/core/auth/argon2id.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';
import 'package:kuralvi_mobile/core/demo/demo_scenario_generator.dart';
import 'package:kuralvi_mobile/core/oplog/op_writer.dart';

/// Debug & demo simulation controls (`docs/20` step 4, Phase 6 #6):
/// - Time travel N days forward for forecast/expiry checks
/// - "Make Jaya behind" to trigger delay alert & reassignment proposal
/// - "Reset demo" via the Phase 4A [DemoScenarioGenerator]
/// Never registered in release builds (`kDebugMode` / demo flavour only).
final class DemoSimulationService {
  DemoSimulationService({
    required KuralviDatabase db,
    required OpWriter opWriter,
    required OrderMonitor monitor,
    required File demoWorldFile,
    this.pinParams = const Argon2Params(),
    void Function(int offsetDays)? onTimeOffsetChanged,
  }) : _db = db,
       _opWriter = opWriter,
       _monitor = monitor,
       _demoWorldFile = demoWorldFile,
       _onTimeOffsetChanged = onTimeOffsetChanged;

  final KuralviDatabase _db;
  final OpWriter _opWriter;
  final OrderMonitor _monitor;
  final File _demoWorldFile;
  final Argon2Params pinParams;
  final void Function(int offsetDays)? _onTimeOffsetChanged;

  int _offsetDays = 0;
  int get offsetDays => _offsetDays;

  Future<DemoScenarioSummary> resetDemo() async {
    _offsetDays = 0;
    _onTimeOffsetChanged?.call(0);
    await _db.clearAllTablesForDemo();
    final generator = DemoScenarioGenerator(
      db: _db,
      opWriter: _opWriter,
      pinParams: pinParams,
    );
    return generator.seedFromFile(_demoWorldFile);
  }

  Future<MonitorTickResult> timeTravelDays(
    int days, {
    String groupId = 'grp_mullai',
  }) async {
    _offsetDays += days;
    _onTimeOffsetChanged?.call(_offsetDays);
    return _monitor.runOnAppOpen(groupId: groupId);
  }

  Future<MonitorTickResult> makeJayaBehind({
    String groupId = 'grp_mullai',
  }) async {
    final orders = await _db.getOrdersForGroup(groupId);
    final active = orders
        .where(
          (o) =>
              o.status == dom.OrderStatus.allocated.name ||
              o.status == dom.OrderStatus.inProgress.name,
        )
        .firstOrNull;
    if (active != null) {
      final alerts = await _db.getDelayAlertsForOrder(active.id);
      final hasOpenJayaAlert = alerts.any(
        (a) => a.status == 'open' && a.memberId == 'mem_jaya',
      );
      if (!hasOpenJayaAlert) {
        await _opWriter.createDelayAlert(
          profileId: 'mem_kavitha',
          groupId: groupId,
          orderId: active.id,
          memberId: 'mem_jaya',
          forecastFinish: '2026-12-27',
          daysLate: 7,
          severity: 'high',
        );
      }
    }
    return _monitor.runOnAppOpen(groupId: groupId);
  }
}

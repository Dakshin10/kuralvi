import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';

/// Persistence port used by our mock repository so offline edits survive
/// app restarts while keeping unit tests fast and deterministic.
abstract interface class DemoSnapshotStore {
  Future<String?> read();
  Future<void> write(String jsonPayload, {required int updatedAtMs});
  Future<void> clear();
}

final class DatabaseSnapshotStore implements DemoSnapshotStore {
  DatabaseSnapshotStore(
    KuralviDatabase db, {
    this.snapshotKey = defaultSnapshotKey,
  }) : _db = db;

  static const String defaultSnapshotKey = 'kuralvi_demo_repo_snapshot_v1';

  final KuralviDatabase _db;
  final String snapshotKey;

  @override
  Future<String?> read() => _db.getLocalSnapshot(snapshotKey);

  @override
  Future<void> write(String jsonPayload, {required int updatedAtMs}) =>
      _db.saveLocalSnapshot(
        key: snapshotKey,
        jsonPayload: jsonPayload,
        updatedAtMs: updatedAtMs,
      );

  @override
  Future<void> clear() => _db.deleteLocalSnapshot(snapshotKey);
}

final class InMemorySnapshotStore implements DemoSnapshotStore {
  String? _payload;

  @override
  Future<String?> read() async => _payload;

  @override
  Future<void> write(String jsonPayload, {required int updatedAtMs}) async {
    _payload = jsonPayload;
  }

  @override
  Future<void> clear() async {
    _payload = null;
  }
}

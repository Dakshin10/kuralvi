import 'dart:async';

enum ConflictResolution { keepLocal, acceptServer }

enum SyncConflictSource { pushStaleVersion, pullDeferred }

/// Represents a sync version/value conflict surfaced to L14 Sync Center
/// (`docs/09` §4, `docs/13` L14: "Your phone: 40 / Server: 35 - choose").
final class SyncConflict {
  const SyncConflict({
    required this.entity,
    required this.entityId,
    required this.source,
    required this.localVersion,
    required this.serverVersion,
    required this.localData,
    required this.serverData,
    required this.detectedAtMs,
    this.opId,
  });

  final String? opId;
  final String entity;
  final String entityId;
  final SyncConflictSource source;
  final int localVersion;
  final int serverVersion;
  final Map<String, Object?> localData;
  final Map<String, Object?> serverData;
  final int detectedAtMs;

  String get promptEn {
    final localVal = _extractComparableValue(localData, localVersion);
    final serverVal = _extractComparableValue(serverData, serverVersion);
    return 'Your phone: $localVal / Server: $serverVal - choose';
  }

  String get promptTa {
    final localVal = _extractComparableValue(localData, localVersion);
    final serverVal = _extractComparableValue(serverData, serverVersion);
    return 'உங்கள் கைபேசி: $localVal / சர்வர்: $serverVal - தேர்ந்தெடுக்கவும்';
  }

  static String _extractComparableValue(
    Map<String, Object?> data,
    int fallbackVersion,
  ) {
    for (final key in const ['units', 'quantity', 'status', 'amount_paise']) {
      final val = data[key];
      if (val != null) {
        return '$val';
      }
    }
    return 'v$fallbackVersion';
  }
}

/// Registry for unresolved sync conflicts requiring leader/user choice (L14).
abstract interface class ConflictHandler {
  Stream<List<SyncConflict>> get conflictsStream;

  List<SyncConflict> get pendingConflicts;

  Future<void> recordConflict(SyncConflict conflict);

  Future<void> clearConflict(String entity, String entityId);
}

final class InMemoryConflictHandler implements ConflictHandler {
  final Map<String, SyncConflict> _byKey = <String, SyncConflict>{};
  final StreamController<List<SyncConflict>> _controller =
      StreamController<List<SyncConflict>>.broadcast();

  static String _keyFor(String entity, String entityId) => '$entity:$entityId';

  @override
  Stream<List<SyncConflict>> get conflictsStream => _controller.stream;

  @override
  List<SyncConflict> get pendingConflicts =>
      List<SyncConflict>.unmodifiable(_byKey.values);

  @override
  Future<void> recordConflict(SyncConflict conflict) async {
    _byKey[_keyFor(conflict.entity, conflict.entityId)] = conflict;
    if (!_controller.isClosed) {
      _controller.add(pendingConflicts);
    }
  }

  @override
  Future<void> clearConflict(String entity, String entityId) async {
    if (_byKey.remove(_keyFor(entity, entityId)) != null &&
        !_controller.isClosed) {
      _controller.add(pendingConflicts);
    }
  }

  Future<void> dispose() => _controller.close();
}

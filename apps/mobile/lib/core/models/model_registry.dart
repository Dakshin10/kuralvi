import 'dart:async';
import 'dart:io';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/services.dart';
import 'package:kuralvi_domain/kuralvi_domain.dart';
import 'package:kuralvi_mobile/core/db/kuralvi_database.dart';

enum DeviceTier { t1, t2, t3 }

enum ModelKind { stt, slm, tts }

final class WifiRequiredException implements Exception {
  const WifiRequiredException(this.modelName);

  final String modelName;

  @override
  String toString() =>
      'Wi-Fi connection required to download model pack $modelName';
}

final class ModelChecksumMismatchException implements Exception {
  const ModelChecksumMismatchException({
    required this.modelName,
    required this.expected,
    required this.actual,
  });

  final String modelName;
  final String expected;
  final String actual;

  @override
  String toString() =>
      'Checksum mismatch for $modelName: expected $expected, got $actual';
}

final class ModelPackSpec {
  const ModelPackSpec({
    required this.name,
    required this.kind,
    required this.version,
    required this.minTier,
    required this.downloadUrl,
    required this.expectedSha256,
    required this.expectedSizeBytes,
    required this.relativeFileName,
  });

  final String name;
  final ModelKind kind;
  final String version;
  final DeviceTier minTier;
  final Uri downloadUrl;
  final String expectedSha256;
  final int expectedSizeBytes;
  final String relativeFileName;
}

typedef ChunkFetcher = Future<List<int>> Function(Uri uri, int byteOffset);
typedef UnloadCallback = Future<void> Function();

const MethodChannel _deviceInfoChannel = MethodChannel('kuralvi/device_info');

/// Built-in default catalogue descriptors (`docs/06` §2 & §6).
List<ModelPackSpec> defaultModelCatalogue() => <ModelPackSpec>[
  ModelPackSpec(
    name: 'indicconformer-ta-int8',
    kind: ModelKind.stt,
    version: '1.0.0',
    minTier: DeviceTier.t1,
    downloadUrl: Uri.parse(
      'https://github.com/kuralvi/models/releases/download/v1/'
      'indicconformer-ta-int8.onnx',
    ),
    expectedSha256: 'VERIFY_UPSTREAM_SHA256',
    expectedSizeBytes: 130 * 1024 * 1024,
    relativeFileName: 'indicconformer-ta-int8.onnx',
  ),
  ModelPackSpec(
    name: 'gemma-3-1b-int4',
    kind: ModelKind.slm,
    version: '1.0.0',
    minTier: DeviceTier.t2,
    downloadUrl: Uri.parse(
      'https://github.com/kuralvi/models/releases/download/v1/'
      'gemma-3-1b-int4.task',
    ),
    expectedSha256: 'VERIFY_UPSTREAM_SHA256',
    expectedSizeBytes: 550 * 1024 * 1024,
    relativeFileName: 'gemma-3-1b-int4.task',
  ),
];

/// Manages local STT/SLM/TTS model packs, RAM tiers, downloads & mutual
/// exclusion (`docs/06` §1, §6).
final class ModelRegistry {
  ModelRegistry({
    required KuralviDatabase db,
    required Directory modelsRootDir,
    Future<int> Function()? totalRamMbProvider,
    Future<bool> Function()? isWifiProvider,
    ChunkFetcher? chunkFetcher,
    DateTime Function()? nowProvider,
    this.idleTimeout = const Duration(seconds: 60),
  }) : _db = db,
       _modelsRootDir = modelsRootDir,
       _totalRamMbProvider = totalRamMbProvider ?? _defaultTotalRamMb,
       _isWifiProvider = isWifiProvider ?? _defaultIsWifi,
       _chunkFetcher = chunkFetcher ?? _defaultChunkFetcher,
       _nowProvider = nowProvider ?? DateTime.now;

  final KuralviDatabase _db;
  final Directory _modelsRootDir;
  final Future<int> Function() _totalRamMbProvider;
  final Future<bool> Function() _isWifiProvider;
  final ChunkFetcher _chunkFetcher;
  final DateTime Function() _nowProvider;
  final Duration idleTimeout;

  DeviceTier? _cachedTier;
  String? _loadedSttModel;
  String? _loadedSlmModel;
  DateTime? _sttLastUsedAt;
  DateTime? _slmLastUsedAt;
  UnloadCallback? _sttUnloadCallback;
  UnloadCallback? _slmUnloadCallback;
  Timer? _idleTimer;

  String? get loadedSttModel => _loadedSttModel;
  String? get loadedSlmModel => _loadedSlmModel;

  static DeviceTier detectTier(int totalRamMb) {
    if (totalRamMb < 4096) return DeviceTier.t1;
    if (totalRamMb < 8192) return DeviceTier.t2;
    return DeviceTier.t3;
  }

  static Future<int> _defaultTotalRamMb() async {
    try {
      final mb = await _deviceInfoChannel.invokeMethod<int>('getTotalRamMb');
      if (mb != null && mb > 0) return mb;
    } on Object {
      // Fallback conservatively when device info channel is unavailable.
    }
    return 4096;
  }

  static Future<bool> _defaultIsWifi() async {
    final results = await Connectivity().checkConnectivity();
    return results.contains(ConnectivityResult.wifi) ||
        results.contains(ConnectivityResult.ethernet);
  }

  static Future<List<int>> _defaultChunkFetcher(Uri uri, int offset) async {
    final client = HttpClient();
    try {
      final req = await client.getUrl(uri);
      if (offset > 0) {
        req.headers.add(HttpHeaders.rangeHeader, 'bytes=$offset-');
      }
      final resp = await req.close();
      if (resp.statusCode >= 400) {
        throw HttpException('Failed to fetch model ($uri): ${resp.statusCode}');
      }
      final bytes = <int>[];
      await for (final chunk in resp) {
        bytes.addAll(chunk);
      }
      return bytes;
    } finally {
      client.close();
    }
  }

  Future<DeviceTier> detectDeviceTier() async {
    final ramMb = await _totalRamMbProvider();
    final tier = detectTier(ramMb);
    _cachedTier = tier;
    return tier;
  }

  Future<String?> resolveReadyModelPath(String modelName) async {
    final row = await _db.getModelRegistryEntry(modelName);
    if (row == null || row.status != 'ready') return null;
    if (!File(row.path).existsSync()) return null;
    return row.path;
  }

  /// Wi-Fi-only resumable download with SHA-256 verification.
  Future<String> downloadPack(
    ModelPackSpec spec, {
    bool wifiOnly = true,
    void Function(int receivedBytes, int totalBytes)? onProgress,
  }) async {
    if (wifiOnly) {
      final onWifi = await _isWifiProvider();
      if (!onWifi) {
        throw WifiRequiredException(spec.name);
      }
    }

    if (!_modelsRootDir.existsSync()) {
      _modelsRootDir.createSync(recursive: true);
    }
    final partFile = File(
      '${_modelsRootDir.path}/${spec.relativeFileName}.part',
    );
    final finalFile = File('${_modelsRootDir.path}/${spec.relativeFileName}');

    final existingOffset = partFile.existsSync() ? partFile.lengthSync() : 0;
    await _db.upsertModelRegistryEntry(
      name: spec.name,
      kind: spec.kind.name,
      version: spec.version,
      sha256: spec.expectedSha256,
      path: finalFile.path,
      sizeBytes: spec.expectedSizeBytes,
      status: 'downloading',
    );

    final bytes = await _chunkFetcher(spec.downloadUrl, existingOffset);
    final sink = partFile.openWrite(mode: FileMode.append);
    try {
      sink.add(bytes);
      await sink.flush();
    } finally {
      await sink.close();
    }
    final totalReceived = partFile.lengthSync();
    onProgress?.call(totalReceived, spec.expectedSizeBytes);

    final allBytes = partFile.readAsBytesSync();
    final actualSha = sha256Hex(allBytes);
    if (actualSha.toLowerCase() != spec.expectedSha256.toLowerCase()) {
      if (partFile.existsSync()) {
        partFile.deleteSync();
      }
      throw ModelChecksumMismatchException(
        modelName: spec.name,
        expected: spec.expectedSha256,
        actual: actualSha,
      );
    }

    if (finalFile.existsSync()) {
      finalFile.deleteSync();
    }
    partFile.renameSync(finalFile.path);

    await _db.upsertModelRegistryEntry(
      name: spec.name,
      kind: spec.kind.name,
      version: spec.version,
      sha256: actualSha,
      path: finalFile.path,
      sizeBytes: allBytes.length,
      status: 'ready',
    );
    return finalFile.path;
  }

  /// Imports a model pack from a village operator USB/SD directory after SHA-256 check.
  Future<String> sideLoadFromDirectory(
    ModelPackSpec spec,
    Directory sourceDir,
  ) async {
    final sourceFile = File('${sourceDir.path}/${spec.relativeFileName}');
    if (!sourceFile.existsSync()) {
      throw PathNotFoundException(
        sourceFile.path,
        const OSError('Model pack missing on SD/USB directory'),
      );
    }
    final bytes = sourceFile.readAsBytesSync();
    final actualSha = sha256Hex(bytes);
    if (actualSha.toLowerCase() != spec.expectedSha256.toLowerCase()) {
      throw ModelChecksumMismatchException(
        modelName: spec.name,
        expected: spec.expectedSha256,
        actual: actualSha,
      );
    }

    if (!_modelsRootDir.existsSync()) {
      _modelsRootDir.createSync(recursive: true);
    }
    final destFile = File('${_modelsRootDir.path}/${spec.relativeFileName}')
      ..writeAsBytesSync(bytes, flush: true);

    await _db.upsertModelRegistryEntry(
      name: spec.name,
      kind: spec.kind.name,
      version: spec.version,
      sha256: actualSha,
      path: destFile.path,
      sizeBytes: bytes.length,
      status: 'ready',
    );
    return destFile.path;
  }

  /// Marks STT or SLM resident and enforces T1/T2 mutual exclusion (`docs/06` §6).
  Future<void> markLoaded({
    required String name,
    required ModelKind kind,
    required UnloadCallback onUnload,
  }) async {
    final tier = _cachedTier ?? await detectDeviceTier();
    final mustKeepExclusive = tier == DeviceTier.t1 || tier == DeviceTier.t2;

    if (kind == ModelKind.stt) {
      if (mustKeepExclusive && _loadedSlmModel != null) {
        await unloadSlm();
      }
      _loadedSttModel = name;
      _sttUnloadCallback = onUnload;
      _sttLastUsedAt = _nowProvider();
    } else if (kind == ModelKind.slm) {
      if (mustKeepExclusive && _loadedSttModel != null) {
        await unloadStt();
      }
      _loadedSlmModel = name;
      _slmUnloadCallback = onUnload;
      _slmLastUsedAt = _nowProvider();
    }
    _armIdleTimer();
  }

  void touchUsage(ModelKind kind) {
    if (kind == ModelKind.stt && _loadedSttModel != null) {
      _sttLastUsedAt = _nowProvider();
    } else if (kind == ModelKind.slm && _loadedSlmModel != null) {
      _slmLastUsedAt = _nowProvider();
    }
    _armIdleTimer();
  }

  Future<void> unloadStt() async {
    final cb = _sttUnloadCallback;
    _loadedSttModel = null;
    _sttUnloadCallback = null;
    _sttLastUsedAt = null;
    if (cb != null) await cb();
  }

  Future<void> unloadSlm() async {
    final cb = _slmUnloadCallback;
    _loadedSlmModel = null;
    _slmUnloadCallback = null;
    _slmLastUsedAt = null;
    if (cb != null) await cb();
  }

  Future<void> evictIdleModels() async {
    final now = _nowProvider();
    if (_sttLastUsedAt != null &&
        now.difference(_sttLastUsedAt!) >= idleTimeout) {
      await unloadStt();
    }
    if (_slmLastUsedAt != null &&
        now.difference(_slmLastUsedAt!) >= idleTimeout) {
      await unloadSlm();
    }
  }

  void _armIdleTimer() {
    _idleTimer?.cancel();
    _idleTimer = Timer(idleTimeout, () {
      unawaited(evictIdleModels());
    });
  }

  Future<void> dispose() async {
    _idleTimer?.cancel();
    await unloadStt();
    await unloadSlm();
  }
}

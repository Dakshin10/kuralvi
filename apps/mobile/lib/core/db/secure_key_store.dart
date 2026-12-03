import 'dart:math';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class KeyStore {
  Future<String?> read(String key);
  Future<void> write(String key, String value);
}

/// Android Keystore-backed secure key storage (`docs/08`, `docs/16`).
final class FlutterSecureKeyStore implements KeyStore {
  FlutterSecureKeyStore([FlutterSecureStorage? storage])
      : _storage = storage ??
            const FlutterSecureStorage(
              aOptions: AndroidOptions(encryptedSharedPreferences: true),
            );

  final FlutterSecureStorage _storage;

  @override
  Future<String?> read(String key) => _storage.read(key: key);

  @override
  Future<void> write(String key, String value) =>
      _storage.write(key: key, value: value);
}

final class InMemoryKeyStore implements KeyStore {
  final Map<String, String> _map = {};

  @override
  Future<String?> read(String key) async => _map[key];

  @override
  Future<void> write(String key, String value) async {
    _map[key] = value;
  }
}

/// Manages the 256-bit SQLCipher key in `KeyStore`.
abstract final class DatabaseKeyProvider {
  static const String dbKeyName = 'kuralvi_sqlcipher_key_v1';

  static Future<String> getOrCreateKey(
    KeyStore store, {
    Random? random,
  }) async {
    final existing = await store.read(dbKeyName);
    if (existing != null && existing.length == 64) {
      return existing;
    }
    final rng = random ?? Random.secure();
    final bytes = List<int>.generate(32, (_) => rng.nextInt(256));
    final hex = bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
    await store.write(dbKeyName, hex);
    return hex;
  }
}

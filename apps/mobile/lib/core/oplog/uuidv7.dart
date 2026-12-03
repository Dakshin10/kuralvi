import 'dart:math';
import 'dart:typed_data';

/// RFC 9562 UUIDv7 generator (time-ordered, collision-safe offline).
abstract final class UuidV7 {
  static final Random _secureRandom = Random.secure();
  static int _lastMs = -1;
  static int _seq = 0;

  static String generate({DateTime? now, Random? random}) {
    final rng = random ?? _secureRandom;
    var ms = (now ?? DateTime.now()).toUtc().millisecondsSinceEpoch;
    if (ms == _lastMs) {
      _seq = (_seq + 1) & 0x0FFF;
      if (_seq == 0) {
        ms += 1;
      }
    } else {
      _lastMs = ms;
      _seq = rng.nextInt(0x0800);
    }

    final bytes = Uint8List(16);
    // 48-bit big-endian Unix timestamp in milliseconds
    bytes[0] = (ms >> 40) & 0xFF;
    bytes[1] = (ms >> 32) & 0xFF;
    bytes[2] = (ms >> 24) & 0xFF;
    bytes[3] = (ms >> 16) & 0xFF;
    bytes[4] = (ms >> 8) & 0xFF;
    bytes[5] = ms & 0xFF;

    // 4-bit version (0b0111 = 7) + 12-bit monotonic sequence rand_a
    bytes[6] = 0x70 | ((_seq >> 8) & 0x0F);
    bytes[7] = _seq & 0xFF;

    // 2-bit variant (0b10) + 62-bit rand_b
    bytes[8] = 0x80 | rng.nextInt(64);
    for (var i = 9; i < 16; i++) {
      bytes[i] = rng.nextInt(256);
    }

    String hex2(int b) => b.toRadixString(16).padLeft(2, '0');
    final h = bytes.map(hex2).join();
    return '${h.substring(0, 8)}-${h.substring(8, 12)}-'
        '${h.substring(12, 16)}-${h.substring(16, 20)}-${h.substring(20, 32)}';
  }

  static final RegExp _v7Pattern = RegExp(
    r'^[0-9a-f]{8}-[0-9a-f]{4}-7[0-9a-f]{3}-[89ab][0-9a-f]{3}-[0-9a-f]{12}$',
  );

  static bool isValidV7(String value) =>
      _v7Pattern.hasMatch(value.toLowerCase());
}

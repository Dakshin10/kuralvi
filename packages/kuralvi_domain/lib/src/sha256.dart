import 'dart:typed_data';

const _primes64 = <int>[
  2, 3, 5, 7, 11, 13, 17, 19, 23, 29, 31, 37, 41, 43, 47, 53,
  59, 61, 67, 71, 73, 79, 83, 89, 97, 101, 103, 107, 109, 113, 127, 131,
  137, 139, 149, 151, 157, 163, 167, 173, 179, 181, 191, 193, 197, 199,
  211, 223, 227, 229, 233, 239, 241, 251, 257, 263, 269, 271, 277, 281,
  283, 293, 307, 311,
];

final BigInt _mask32Big = BigInt.from(0xFFFFFFFF);
const int _mask32 = 0xFFFFFFFF;

int _fracSqrt32(int prime) {
  final target = BigInt.from(prime) << 64;
  var x = BigInt.one << 38;
  while (true) {
    final next = (x + target ~/ x) >> 1;
    if (next >= x) break;
    x = next;
  }
  while (x * x > target) {
    x -= BigInt.one;
  }
  return (x & _mask32Big).toInt();
}

int _fracCbrt32(int prime) {
  final target = BigInt.from(prime) << 96;
  var x = BigInt.one << 38;
  final two = BigInt.two;
  final three = BigInt.from(3);
  while (true) {
    final next = (two * x + target ~/ (x * x)) ~/ three;
    if (next >= x) break;
    x = next;
  }
  while (x * x * x > target) {
    x -= BigInt.one;
  }
  return (x & _mask32Big).toInt();
}

final List<int> _initHash = [
  for (var i = 0; i < 8; i++) _fracSqrt32(_primes64[i]),
];

final List<int> _roundK = [
  for (final p in _primes64) _fracCbrt32(p),
];

int _rotr(int x, int n) => ((x & _mask32) >>> n) | ((x << (32 - n)) & _mask32);

String sha256Hex(List<int> data) {
  final bitLen = data.length * 8;
  final paddedLen = ((data.length + 9 + 63) ~/ 64) * 64;
  final padded = Uint8List(paddedLen)..setAll(0, data);
  padded[data.length] = 0x80;
  for (var i = 0; i < 8; i++) {
    padded[paddedLen - 1 - i] = (bitLen >>> (i * 8)) & 0xFF;
  }

  final h = List<int>.from(_initHash);
  final w = Uint32List(64);

  for (var offset = 0; offset < paddedLen; offset += 64) {
    for (var i = 0; i < 16; i++) {
      final j = offset + i * 4;
      w[i] = (padded[j] << 24) |
          (padded[j + 1] << 16) |
          (padded[j + 2] << 8) |
          padded[j + 3];
    }
    for (var i = 16; i < 64; i++) {
      final s0 = _rotr(w[i - 15], 7) ^
          _rotr(w[i - 15], 18) ^
          ((w[i - 15] & _mask32) >>> 3);
      final s1 = _rotr(w[i - 2], 17) ^
          _rotr(w[i - 2], 19) ^
          ((w[i - 2] & _mask32) >>> 10);
      w[i] = (w[i - 16] + s0 + w[i - 7] + s1) & _mask32;
    }

    var a = h[0];
    var b = h[1];
    var c = h[2];
    var d = h[3];
    var e = h[4];
    var f = h[5];
    var g = h[6];
    var hh = h[7];

    for (var i = 0; i < 64; i++) {
      final s1 = _rotr(e, 6) ^ _rotr(e, 11) ^ _rotr(e, 25);
      final ch = (e & f) ^ ((~e & _mask32) & g);
      final temp1 = (hh + s1 + ch + _roundK[i] + w[i]) & _mask32;
      final s0 = _rotr(a, 2) ^ _rotr(a, 13) ^ _rotr(a, 22);
      final maj = (a & b) ^ (a & c) ^ (b & c);
      final temp2 = (s0 + maj) & _mask32;

      hh = g;
      g = f;
      f = e;
      e = (d + temp1) & _mask32;
      d = c;
      c = b;
      b = a;
      a = (temp1 + temp2) & _mask32;
    }

    h[0] = (h[0] + a) & _mask32;
    h[1] = (h[1] + b) & _mask32;
    h[2] = (h[2] + c) & _mask32;
    h[3] = (h[3] + d) & _mask32;
    h[4] = (h[4] + e) & _mask32;
    h[5] = (h[5] + f) & _mask32;
    h[6] = (h[6] + g) & _mask32;
    h[7] = (h[7] + hh) & _mask32;
  }

  final buf = StringBuffer();
  for (final word in h) {
    buf.write(word.toRadixString(16).padLeft(8, '0'));
  }
  return buf.toString();
}

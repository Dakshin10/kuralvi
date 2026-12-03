import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

final class Argon2Params {
  const Argon2Params({
    this.memoryKiB = 16384,
    this.iterations = 3,
    this.parallelism = 1,
    this.hashLength = 32,
  });

  final int memoryKiB;
  final int iterations;
  final int parallelism;
  final int hashLength;
}

/// Pure-Dart RFC 9106 Argon2id implementation for 4-digit PIN hashing.
abstract final class Argon2id {
  static final Random _rng = Random.secure();

  static String hashPin(
    String pin, {
    Argon2Params params = const Argon2Params(),
    Uint8List? salt,
  }) {
    final s = salt ??
        Uint8List.fromList(List<int>.generate(16, (_) => _rng.nextInt(256)));
    final pwd = Uint8List.fromList(utf8.encode(pin));
    final tag = _compute(pwd, s, params);
    final saltB64 = base64Encode(s).replaceAll('=', '');
    final tagB64 = base64Encode(tag).replaceAll('=', '');
    return '\$argon2id\$v=19\$m=${params.memoryKiB},'
        't=${params.iterations},p=${params.parallelism}\$$saltB64\$$tagB64';
  }

  static bool verifyPin(String pin, String encoded) {
    final parts = encoded.split(r'$');
    if (parts.length != 6 || parts[1] != 'argon2id' || parts[2] != 'v=19') {
      return false;
    }
    final kv = <String, int>{};
    for (final item in parts[3].split(',')) {
      final pair = item.split('=');
      if (pair.length != 2) return false;
      final parsed = int.tryParse(pair[1]);
      if (parsed == null) return false;
      kv[pair[0]] = parsed;
    }
    final m = kv['m'];
    final t = kv['t'];
    final p = kv['p'];
    if (m == null || t == null || p == null || m < 8 || t < 1 || p < 1) {
      return false;
    }
    final salt = _decodeBase64NoPad(parts[4]);
    final expected = _decodeBase64NoPad(parts[5]);
    if (salt == null || expected == null) return false;

    final computed = _compute(
      Uint8List.fromList(utf8.encode(pin)),
      salt,
      Argon2Params(
        memoryKiB: m,
        iterations: t,
        parallelism: p,
        hashLength: expected.length,
      ),
    );
    return _constantTimeEquals(computed, expected);
  }

  static Uint8List? _decodeBase64NoPad(String input) {
    try {
      final padLen = (4 - (input.length % 4)) % 4;
      return base64Decode('$input${'=' * padLen}');
    } on FormatException {
      return null;
    }
  }

  static bool _constantTimeEquals(Uint8List a, Uint8List b) {
    if (a.length != b.length) return false;
    var diff = 0;
    for (var i = 0; i < a.length; i++) {
      diff |= a[i] ^ b[i];
    }
    return diff == 0;
  }

  static Uint8List _compute(
    Uint8List pwd,
    Uint8List salt,
    Argon2Params params,
  ) {
    final lanes = params.parallelism;
    final tagLen = params.hashLength;
    final passes = params.iterations;
    var memoryBlocks = params.memoryKiB;
    if (memoryBlocks < 8 * lanes) memoryBlocks = 8 * lanes;
    final segmentLen = memoryBlocks ~/ (4 * lanes);
    final laneLen = segmentLen * 4;
    final totalBlocks = laneLen * lanes;

    final h0Input = BytesBuilder()
      ..add(_le32(lanes))
      ..add(_le32(tagLen))
      ..add(_le32(totalBlocks))
      ..add(_le32(passes))
      ..add(_le32(0x13))
      ..add(_le32(2)) // Argon2id = 2
      ..add(_le32(pwd.length))
      ..add(pwd)
      ..add(_le32(salt.length))
      ..add(salt)
      ..add(_le32(0))
      ..add(_le32(0));
    final h0 = _blake2b(h0Input.toBytes(), 64);

    final blocks = List<Uint64List>.generate(
      totalBlocks,
      (_) => Uint64List(128),
    );

    for (var l = 0; l < lanes; l++) {
      for (var j = 0; j < 2; j++) {
        final seed = BytesBuilder()
          ..add(h0)
          ..add(_le32(j))
          ..add(_le32(l));
        final blockBytes = _blake2bLong(seed.toBytes(), 1024);
        blocks[l * laneLen + j] = blockBytes.buffer.asUint64List();
      }
    }

    final addressBlock = Uint64List(128);
    final inputBlock = Uint64List(128);
    final tmpBlock = Uint64List(128);

    for (var pass = 0; pass < passes; pass++) {
      for (var slice = 0; slice < 4; slice++) {
        for (var lane = 0; lane < lanes; lane++) {
          final dataIndependent = pass == 0 && slice < 2;
          var startIdx = 0;
          if (pass == 0 && slice == 0) {
            startIdx = 2;
            if (dataIndependent) {
              _initAddressBlock(
                inputBlock,
                pass,
                lane,
                slice,
                totalBlocks,
                passes,
              );
              _nextAddresses(addressBlock, inputBlock);
            }
          } else if (dataIndependent) {
            _initAddressBlock(
              inputBlock,
              pass,
              lane,
              slice,
              totalBlocks,
              passes,
            );
            _nextAddresses(addressBlock, inputBlock);
          }

          for (var idx = startIdx; idx < segmentLen; idx++) {
            final currOffset = lane * laneLen + slice * segmentLen + idx;
            final prevOffset = (currOffset % laneLen == 0)
                ? currOffset + laneLen - 1
                : currOffset - 1;

            int j1;
            int j2;
            if (dataIndependent) {
              final addrIdx = idx % 128;
              if (addrIdx == 0 && idx > 0) {
                _nextAddresses(addressBlock, inputBlock);
              }
              final v = addressBlock[addrIdx];
              j1 = v & 0xFFFFFFFF;
              j2 = (v >>> 32) & 0xFFFFFFFF;
            } else {
              final v = blocks[prevOffset][0];
              j1 = v & 0xFFFFFFFF;
              j2 = (v >>> 32) & 0xFFFFFFFF;
            }

            var refLane = j2 % lanes;
            if (pass == 0 && slice == 0) refLane = lane;

            final sameLane = refLane == lane;
            final refAreaSize = _referenceAreaSize(
              pass: pass,
              slice: slice,
              segmentLen: segmentLen,
              laneLen: laneLen,
              index: idx,
              sameLane: sameLane,
            );
            final relPos = _indexAlpha(j1, refAreaSize);
            final startPos = (pass == 0 || slice == 3)
                ? 0
                : (slice + 1) * segmentLen;
            final refIndex = (startPos + relPos) % laneLen;
            final refOffset = refLane * laneLen + refIndex;

            _compressG(
              blocks[prevOffset],
              blocks[refOffset],
              tmpBlock,
            );
            if (pass == 0) {
              blocks[currOffset].setAll(0, tmpBlock);
            } else {
              for (var w = 0; w < 128; w++) {
                blocks[currOffset][w] ^= tmpBlock[w];
              }
            }
          }
        }
      }
    }

    final finalBlock = Uint64List(128)..setAll(0, blocks[laneLen - 1]);
    for (var l = 1; l < lanes; l++) {
      final last = blocks[l * laneLen + laneLen - 1];
      for (var w = 0; w < 128; w++) {
        finalBlock[w] ^= last[w];
      }
    }
    return _blake2bLong(finalBlock.buffer.asUint8List(), tagLen);
  }

  static void _initAddressBlock(
    Uint64List input,
    int pass,
    int lane,
    int slice,
    int totalBlocks,
    int passes,
  ) {
    input.fillRange(0, 128, 0);
    input[0] = pass;
    input[1] = lane;
    input[2] = slice;
    input[3] = totalBlocks;
    input[4] = passes;
    input[5] = 2; // Argon2id
    input[6] = 0;
  }

  static void _nextAddresses(Uint64List addressBlock, Uint64List inputBlock) {
    inputBlock[6] += 1;
    final zero = Uint64List(128);
    final mid = Uint64List(128);
    _compressG(zero, inputBlock, mid);
    _compressG(zero, mid, addressBlock);
  }

  static int _referenceAreaSize({
    required int pass,
    required int slice,
    required int segmentLen,
    required int laneLen,
    required int index,
    required bool sameLane,
  }) {
    if (pass == 0) {
      if (slice == 0) return index - 1;
      if (sameLane) return slice * segmentLen + index - 1;
      return slice * segmentLen - (index == 0 ? 1 : 0);
    }
    if (sameLane) return laneLen - segmentLen + index - 1;
    return laneLen - segmentLen - (index == 0 ? 1 : 0);
  }

  static int _indexAlpha(int j1, int areaSize) {
    if (areaSize <= 1) return 0;
    final x = (j1 * j1) >>> 32;
    final y = (areaSize * x) >>> 32;
    return areaSize - 1 - y;
  }

  static void _compressG(Uint64List x, Uint64List y, Uint64List out) {
    final r = Uint64List(128);
    for (var i = 0; i < 128; i++) {
      r[i] = x[i] ^ y[i];
    }
    final z = Uint64List.fromList(r);

    // 8 rows of 16 words
    for (var i = 0; i < 8; i++) {
      final base = i * 16;
      _blakeRound(
        z,
        base,
        base + 1,
        base + 2,
        base + 3,
        base + 4,
        base + 5,
        base + 6,
        base + 7,
        base + 8,
        base + 9,
        base + 10,
        base + 11,
        base + 12,
        base + 13,
        base + 14,
        base + 15,
      );
    }
    // 8 columns of 16 words
    for (var i = 0; i < 8; i++) {
      final b = i * 2;
      _blakeRound(
        z,
        b,
        b + 1,
        b + 16,
        b + 17,
        b + 32,
        b + 33,
        b + 48,
        b + 49,
        b + 64,
        b + 65,
        b + 80,
        b + 81,
        b + 96,
        b + 97,
        b + 112,
        b + 113,
      );
    }

    for (var i = 0; i < 128; i++) {
      out[i] = z[i] ^ r[i];
    }
  }

  static void _blakeRound(
    Uint64List v,
    int i0,
    int i1,
    int i2,
    int i3,
    int i4,
    int i5,
    int i6,
    int i7,
    int i8,
    int i9,
    int i10,
    int i11,
    int i12,
    int i13,
    int i14,
    int i15,
  ) {
    _gArgon(v, i0, i4, i8, i12);
    _gArgon(v, i1, i5, i9, i13);
    _gArgon(v, i2, i6, i10, i14);
    _gArgon(v, i3, i7, i11, i15);
    _gArgon(v, i0, i5, i10, i15);
    _gArgon(v, i1, i6, i11, i12);
    _gArgon(v, i2, i7, i8, i13);
    _gArgon(v, i3, i4, i9, i14);
  }

  static void _gArgon(Uint64List v, int a, int b, int c, int d) {
    v[a] = _fBlaMka(v[a], v[b]);
    v[d] = _rotr64(v[d] ^ v[a], 32);
    v[c] = _fBlaMka(v[c], v[d]);
    v[b] = _rotr64(v[b] ^ v[c], 24);
    v[a] = _fBlaMka(v[a], v[b]);
    v[d] = _rotr64(v[d] ^ v[a], 16);
    v[c] = _fBlaMka(v[c], v[d]);
    v[b] = _rotr64(v[b] ^ v[c], 63);
  }

  static int _fBlaMka(int x, int y) {
    final xLo = x & 0xFFFFFFFF;
    final yLo = y & 0xFFFFFFFF;
    return x + y + 2 * (xLo * yLo);
  }

  static int _rotr64(int x, int n) => (x >>> n) | (x << (64 - n));

  static Uint8List _le32(int v) => Uint8List.fromList([
        v & 0xFF,
        (v >> 8) & 0xFF,
        (v >> 16) & 0xFF,
        (v >> 24) & 0xFF,
      ]);

  static Uint8List _blake2bLong(Uint8List input, int outLen) {
    if (outLen <= 64) {
      final buf = BytesBuilder()
        ..add(_le32(outLen))
        ..add(input);
      return _blake2b(buf.toBytes(), outLen);
    }
    final out = BytesBuilder();
    final seed = BytesBuilder()
      ..add(_le32(outLen))
      ..add(input);
    var v = _blake2b(seed.toBytes(), 64);
    out.add(v.sublist(0, 32));
    var remaining = outLen - 32;
    while (remaining > 64) {
      v = _blake2b(v, 64);
      out.add(v.sublist(0, 32));
      remaining -= 32;
    }
    out.add(_blake2b(v, remaining));
    return out.toBytes();
  }

  static const List<int> _b2bIv = [
    (0x6a09e667 << 32) | 0xf3bcc908,
    (0xbb67ae85 << 32) | 0x84caa73b,
    (0x3c6ef372 << 32) | 0xfe94f82b,
    (0xa54ff53a << 32) | 0x5f1d36f1,
    (0x510e527f << 32) | 0xade682d1,
    (0x9b05688c << 32) | 0x2b3e6c1f,
    (0x1f83d9ab << 32) | 0xfb41bd6b,
    (0x5be0cd19 << 32) | 0x137e2179,
  ];

  static const List<List<int>> _b2bSigma = [
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
    [14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3],
    [11, 8, 12, 0, 5, 2, 15, 13, 10, 14, 3, 6, 7, 1, 9, 4],
    [7, 9, 3, 1, 13, 12, 11, 14, 2, 6, 5, 10, 4, 0, 15, 8],
    [9, 0, 5, 7, 2, 4, 10, 15, 14, 1, 11, 12, 6, 8, 3, 13],
    [2, 12, 6, 10, 0, 11, 8, 3, 4, 13, 7, 5, 15, 14, 1, 9],
    [12, 5, 1, 15, 14, 13, 4, 10, 0, 7, 6, 3, 9, 2, 8, 11],
    [13, 11, 7, 14, 12, 1, 3, 9, 5, 0, 15, 4, 8, 6, 2, 10],
    [6, 15, 14, 9, 11, 3, 0, 8, 12, 2, 13, 7, 1, 4, 10, 5],
    [10, 2, 8, 4, 7, 6, 1, 5, 15, 11, 9, 14, 3, 12, 13, 0],
    [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15],
    [14, 10, 4, 8, 9, 15, 13, 6, 1, 12, 0, 2, 11, 7, 5, 3],
  ];

  static Uint8List _blake2b(Uint8List input, int outLen) {
    final h = Uint64List.fromList(_b2bIv);
    h[0] ^= 0x01010000 ^ outLen;

    final blocksCount = input.isEmpty ? 1 : ((input.length + 127) ~/ 128);
    var tLow = 0;

    for (var blk = 0; blk < blocksCount; blk++) {
      final start = blk * 128;
      final end = (start + 128 < input.length) ? start + 128 : input.length;
      final isLast = blk == blocksCount - 1;
      tLow += end - start;

      final padded = Uint8List(128);
      if (end > start) {
        padded.setRange(0, end - start, input, start);
      }
      final m = padded.buffer.asUint64List();

      final v = Uint64List(16)
        ..setRange(0, 8, h)
        ..setRange(8, 16, _b2bIv);
      v[12] ^= tLow;
      if (isLast) v[14] = ~v[14];

      for (var r = 0; r < 12; r++) {
        final s = _b2bSigma[r];
        _b2bG(v, 0, 4, 8, 12, m[s[0]], m[s[1]]);
        _b2bG(v, 1, 5, 9, 13, m[s[2]], m[s[3]]);
        _b2bG(v, 2, 6, 10, 14, m[s[4]], m[s[5]]);
        _b2bG(v, 3, 7, 11, 15, m[s[6]], m[s[7]]);
        _b2bG(v, 0, 5, 10, 15, m[s[8]], m[s[9]]);
        _b2bG(v, 1, 6, 11, 12, m[s[10]], m[s[11]]);
        _b2bG(v, 2, 7, 8, 13, m[s[12]], m[s[13]]);
        _b2bG(v, 3, 4, 9, 14, m[s[14]], m[s[15]]);
      }

      for (var i = 0; i < 8; i++) {
        h[i] ^= v[i] ^ v[i + 8];
      }
    }

    return h.buffer.asUint8List(0, outLen);
  }

  static void _b2bG(
    Uint64List v,
    int a,
    int b,
    int c,
    int d,
    int x,
    int y,
  ) {
    v[a] = v[a] + v[b] + x;
    v[d] = _rotr64(v[d] ^ v[a], 32);
    v[c] = v[c] + v[d];
    v[b] = _rotr64(v[b] ^ v[c], 24);
    v[a] = v[a] + v[b] + y;
    v[d] = _rotr64(v[d] ^ v[a], 16);
    v[c] = v[c] + v[d];
    v[b] = _rotr64(v[b] ^ v[c], 63);
  }
}

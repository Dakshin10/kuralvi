// Benchmark script for tuning Argon2id parameters on target devices.
// ignore_for_file: avoid_print

import 'package:kuralvi_mobile/core/auth/argon2id.dart';

void main() {
  const configs = [
    Argon2Params(memoryKiB: 4096, iterations: 2),
    Argon2Params(memoryKiB: 8192),
    Argon2Params(),
  ];

  for (final cfg in configs) {
    final sw = Stopwatch()..start();
    final hash = Argon2id.hashPin('4729', params: cfg);
    final hashMs = sw.elapsedMilliseconds;

    sw
      ..reset()
      ..start();
    final ok = Argon2id.verifyPin('4729', hash);
    final verifyMs = sw.elapsedMilliseconds;

    print(
      'm=${cfg.memoryKiB}KiB t=${cfg.iterations} p=${cfg.parallelism} '
      '-> hash=${hashMs}ms verify=${verifyMs}ms ok=$ok',
    );
  }
}

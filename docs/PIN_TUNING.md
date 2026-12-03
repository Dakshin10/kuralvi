# PIN Hashing Tuning (`Argon2id`)

Kuralvi hashes per-profile 4-digit PINs locally using RFC 9106 **Argon2id** (`apps/mobile/lib/core/auth/argon2id.dart`) so shared-phone profiles remain protected even if a device's storage is inspected, combined with a 3-strike / 30-second lockout (`PinAuthService`).

## Default Parameters
- **Default (`Argon2Params`):** `memoryKiB = 16384` (16 MiB), `iterations = 3`, `parallelism = 1`, `hashLength = 32`
- **Target unlock latency on 4 GB Android phone:** `150–400 ms` (perceptible security pause without feeling laggy).

## Measured Benchmarks (`dart run apps/mobile/tool/bench_pin.dart`)

| Config (`m`, `t`, `p`) | Desktop Dart VM (`windows_x64`) Hash / Verify | Physical 4 GB Android Phone | Notes |
|---|---|---|---|
| `m=4096 KiB, t=2, p=1` | `88 ms` / `53 ms` | *[Pending hardware run]* | Fallback for 3 GB T1 phones if 16 MiB exceeds 500 ms |
| `m=8192 KiB, t=3, p=1` | `75 ms` / `77 ms` | *[Pending hardware run]* | Lightweight balance |
| `m=16384 KiB, t=3, p=1` (default) | `150 ms` / `147 ms` | *[Pending hardware run]* | Recommended default for 4 GB target phones |

> [!NOTE]
> Re-run `apps/mobile/tool/bench_pin.dart` (or a release profile on the borrowed 4 GB target Android phone) before locking the final mobile release parameters in Phase 7.

# Phase 1 (M1) — Deterministic Domain Engine, Golden Fixtures & Parity

**Commit:** `251c27a` (`feat(domain): implement integer-paise domain engine, golden fixtures, property tests, and parity CI`)

## 1. Objective
Implement Kuralvi's money, allocation, costing, forecasting, reassignment, ledger, and quorum logic strictly deterministically using integer paise (`int` only — zero `double`/`float` in money maths) identically in both Dart (offline phone & web) and Python (authoritative server verification).

## 2. Tech Added
- **Dart (`packages/kuralvi_domain/`):** Zero runtime dependencies (`pubspec.yaml`); `glados: ^1.1.7` dev dependency for property-based testing; standalone pure-Dart `sha256.dart` implementation.
- **Python (`server/app/domain/`):** Pure Python modules + `hypothesis` property test suite.
- **Cross-Language Parity Tooling:** `packages/kuralvi_domain/tool/parity_dump.dart` and `scripts/check_parity.py`.

## 3. Features & Modules Added
- **Money & Hashing:** `money.dart` / `money.py`, `sha256.dart` (canonical JSON hashing so device and server ledger hashes match byte-for-byte, `T-LED-8`).
- **Order Lifecycle (`order_state_machine.dart`):** Validated state transitions (`draft -> confirmed -> allocated ... -> approved -> paid`, server-only `paid` transition guard).
- **Costing (`costing.dart` / `costing.py`):** BOM, unit cost breakdown, thin-margin & loss warnings (`T-COST-1..3`).
- **Capacity & Fair Allocation (`allocation.dart` / `allocation.py`):** Proportional capacity-tiered allocation guaranteeing `sum(allocated) == quantity` (`T-ALLOC-1..5`).
- **Forecasting & Reassignment (`forecast.dart` / `reassignment.dart`):** Progress velocity forecasts with non-infinite handling when zero progress is reported (`T-FC-1..2`) and spare-capacity reassignment paid by accepted units (`T-RE-1..3`).
- **Ledger & Quorum (`ledger.dart` / `quorum.dart`):** Pool calculation, partial acceptance (`110/120`), advance deductions requiring explicit `approval_id`, zero-unit handling, dispute recomputation, percentage group fund with explicit rounding line (`T-LED-1..8`), and quorum checks forbidding leader == second approver and withdrawing ack on open dispute (`T-Q-1..3`).
- **Fixtures & Property Suites:**
  - `shared/fixtures/golden/`: 24 golden fixtures (`alloc_01..05`, `cost_01..03`, `forecast_01..02`, `ledger_01..08`, `quorum_01..03`, `reassign_01..03`), each containing `input`, `expected`, and independent `derivation`.
  - `shared/fixtures/demo_world.json`: Canonical **Mullai SHG** scenario (leader Kavitha, second approver Selvi, 15 members across 3 capacity tiers, 2-minute dispute window).

# Deviations from Design Specifications

Per `CLAUDE.md`, any intentional deviation from `docs/` is logged here with its rationale.

| Date | Area | Spec (`docs/`) | Deviation | Why |
|---|---|---|---|---|
| 2026-12-03 | Status colour contrast | `docs/15-design-system.md` §1 (`--warning-500: #B76E00`, `--success-500: #1E8E5A`, `--info-500: #2D6CDF`) | Adjusted `warning500` to `#945700` (5.80:1 on white, 5.27:1 on `warning100`), `success500` / `moneyPaid` to `#156E44` (6.28:1 on white, 5.54:1 on `success100`), and `info500` to `#2458B8` (5.68:1 on `info100`). | Running a WCAG 2.1 contrast checker as directed by `docs/15` §1 showed the draft hexes measured 4.00:1, 3.66:1, and 4.16:1 respectively (below the 4.5:1 NFR in `docs/01` §5 and `docs/15` §1). |
| 2026-12-03 | `docs/26-amendments.md` | `docs/28` | `ADR-18..ADR-25` rows created as `[Pending docs/28]` placeholders. | `docs/28` and `docs/design/*.png` were not present in the repository when scaffolded. |
| 2026-12-05 | Flutter Web renderer for Tamil | `docs/08-tech-stack.md` | Built `apps/dashboard_web` using Flutter 3.38.3 default CanvasKit/Skia web build (with passing Wasm dry run) rather than deprecated HTML renderer. | Flutter 3.38 removed the legacy HTML renderer flag; CanvasKit renders bundled `NotoSansTamil` and `BalooThambi2` conjunct glyphs consistently across desktop/mobile browsers without OS font substitution. |

# PISONET Adventures - Dula Protection

This guard keeps the already-working Dula implementation frozen while Suroy evolves independently.

## Protected baseline

The SHA-256 baseline protects only Dula-owned implementation and Dula-facing tests:

- every file under `lib/features/dula/**`;
- Dula / Local Dula / Dula-vs-AI contract and regression tests that are intentionally part of the frozen Dula baseline.

Suroy source files and Suroy tests are **not** Dula-protected files. Suroy owns its own court, renderer, HUD, runtime, tests, and milestone contracts.

The baseline lives at:

`tools/dula_protection/DULA_BASELINE_SHA256.tsv`

## Mandatory Suroy installer boundary

Every Suroy installer must:

1. verify the Dula baseline before any write;
2. reject any target under `lib/features/dula/**`;
3. apply only Suroy-owned changes (plus explicitly audited guard/document cleanup when required);
4. verify the Dula baseline again after the patch.

A normal Suroy milestone does **not** need to rerun Dula gameplay tests when no Dula file changed. The hash guard is the regression boundary. Dula tests are run only for explicit Dula work or when there is concrete evidence of a Dula regression.

If any protected Dula hash differs, the Suroy installer must stop.

## Verification

Run the hash check when needed:

```powershell
powershell.exe -NoProfile -ExecutionPolicy Bypass `
  -File ".\tools\dula_protection\VERIFY_DULA_BASELINE.ps1" `
  -Target "C:\projects\PISONET\b2_105_1"
```

`RUN_DULA_SENTINELS.ps1` remains a manual Dula verification tool. It is not a required step for ordinary Suroy milestones.

## Re-baselining

There is deliberately no automatic re-baseline command.

Changing a genuine Dula-protected hash requires explicit game-director authorization. A Suroy milestone must never rewrite genuine Dula hashes just because verification fails.

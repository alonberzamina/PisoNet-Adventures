# B2.35.2 — Legacy/Test Tray Regression Alignment

This corrective milestone keeps the B2.35.1 application flow unchanged and repairs the regression suite to match the approved Play branching architecture.

- PLAY remains the branch screen with LEGACY TRAY and TEST TRAY.
- LEGACY TRAY retains the existing YOUR TRAY 12/12 flow and routes DULA to the legacy gameplay Court.
- TEST TRAY retains the copied YOUR TRAY 12/12 flow and routes DULA to the New Court development screen.
- No Test Tray redesign or gameplay changes are introduced here.
- Fixed timer source-string assertions so Dart does not interpolate the source-under-test expression.
- Retired obsolete B2.35 LAB/NEW COURT route expectations in favor of the approved Legacy/Test Tray branch.
- Updated older PLAY widget regressions to navigate through LEGACY TRAY before asserting YOUR TRAY/DULA/SUROY.

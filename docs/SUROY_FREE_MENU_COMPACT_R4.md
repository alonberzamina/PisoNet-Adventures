# SUROY FREE MENU COMPACT R4

Apply over the passed SUROY UI CONSISTENCY R3 installation.

The Free Suroy encounter selector now uses a compact responsive layout:

- Three encounter cards across on wide screens, two on intermediate widths,
  and one column on phones.
- Phone cards place encounter details beside a short PLAY action when there is
  adequate room. Narrow layouts or larger text stack details and the action.
- Difficulty sits beside the introduction on wide screens and below it otherwise.
- Smaller frame padding, gaps and concise help text reduce the page height.
- Content is aligned at the top, capped at 1100 logical pixels, and scrolls on
  smaller/shorter windows. Breakpoints account for text scale; text is not shrunk
  or clipped to force a fixed-height card.
- Shared Mythic headers, frames, colors and buttons remain in use.

Only the selector presentation changes. The encounter launch method, party and
battle rules, difficulty state/default, random seed, navigation, original control
keys, debug access, Story saves, assets and Dula remain unchanged.

New regressions cover 320/360-pixel phones, tablet, wide desktop, short landscape,
large text, card positioning, scroll access to Siquijor, and choosing difficulty.
Flutter/Dart/PowerShell are unavailable in the preparation environment. Source
structure/import checks, unchanged launch-code comparison, payload hashes, ZIP
integrity and all 140 protected Dula hashes are checked during preparation.
The installer runs analyzer, focused tests and the full suite on Windows.
Automated Flutter checks and visual acceptance remain pending.

Visual acceptance: open Suroy > FREE SUROY TEST and resize the window. On desktop,
all three choices should be visible together without scrolling. On phones, check
compact cards and readable difficulty choices; larger text/short landscape may
scroll. Confirm each encounter still starts with the chosen difficulty.

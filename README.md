# PisoNet Adventures B2.81

Current milestone: Intramuros Court 06. See `B2_81_MILESTONE.md`.

# PisoNet Adventures B2.80.1

Current milestone: Balete Drive Compiler Repair. See `B2_80_1_MILESTONE.md`.

# PisoNet Adventures B2.80

Current milestone: Balete Drive Court 05. See `B2_80_MILESTONE.md`.

# PisoNet Adventures B2.79.1

Current milestone: Mount Banahaw Regression Alignment. See `B2_79_1_MILESTONE.md`.

# PisoNet Adventures B2.79

Current milestone: Mount Banahaw Court 04. See `B2_79_MILESTONE.md`.

# PisoNet Adventures B2.78

Current milestone: Extensible Multi-Affinity System. See `B2_78_MILESTONE.md`.

# PisoNet Adventures B2.77

Current milestone: Fourteen-Court Expansion Catalog. See `B2_77_MILESTONE.md`.

# PisoNet Adventures B2.76.1

Current milestone: Const-Aware Historical Test Alignment. See `B2_76_1_MILESTONE.md`.

# PisoNet Adventures B2.76

Current milestone: Analyzer Hygiene and Warning Lock. See `B2_76_MILESTONE.md`.

# PisoNet Adventures B2.75.1

Current milestone: Timer Test Regression Alignment. See `B2_75_1_MILESTONE.md`.

# PisoNet Adventures B2.75

Current milestone: Turn Clock Production Lock. See `B2_75_MILESTONE.md`.

# PisoNet Adventures B2.74

Current milestone: Isolated Turn Clock and Round 20 Pressure. See `B2_74_MILESTONE.md`.

# PisoNet Adventures B2.73

Current milestone: Court Integrity Diagnostics. See `B2_73_MILESTONE.md`.

# PisoNet Adventures B2.72

Current milestone: Core Reference Court Lock. See `B2_72_MILESTONE.md`.

# PisoNet Adventures B2.71

Current milestone: Canonical Named Court Services. See `B2_71_MILESTONE.md`.

# PisoNet Adventures B2.70

Current milestone: Runtime Court Affinity Resolution. See `B2_70_MILESTONE.md`.

# PisoNet Adventures B2.69

Current milestone: Data-Driven Court Visual Architecture. See `B2_69_MILESTONE.md`.

# PisoNet Adventures B2.68

Current milestone: Biringan Visual Refinement. See `B2_68_MILESTONE.md`.

# PisoNet Adventures B2.67.1

Current milestone: Biringan Biome Isolation Regression Repair. See `B2_67_1_MILESTONE.md`.

# PisoNet Adventures B2.67

Current milestone: Biringan Court 03. See `B2_67_MILESTONE.md`.

# PisoNet Adventures B2.66

Current milestone: Siquijor Jumping Fish. See `B2_66_MILESTONE.md`.

# PisoNet Adventures B2.65.2

Current milestone: Shared Siquijor Foreground Architecture. See `B2_65_2_MILESTONE.md`.

# PisoNet Adventures B2.65.1

Current milestone: Davao Terrain and Front Accent Alignment. See `B2_65_1_MILESTONE.md`.

# PisoNet Adventures B2.65

Current milestone: Davao Court Rearrangement. See `B2_65_MILESTONE.md`.

# PisoNet Adventures B2.64.1

Current milestone: Davao Front Biome Accents. See `B2_64_1_MILESTONE.md`.

# PisoNet Adventures B2.64

Current milestone: Davao Visual Consistency Recovery. See `B2_64_MILESTONE.md`.

# PisoNet Adventures B2.62.1

Current milestone: Davao Court Regression Repair. See `B2_62_1_MILESTONE.md`.

# PisoNet Adventures B2.62

Current milestone: Davao Court 02 — Mount Apo Foothills. See `B2_62_MILESTONE.md`.

# PisoNet Adventures B2.44.1

Interactive How to Play Tutorial compile hotfix.

B2.41 — New Court Being Combat Polish

# PisoNet Adventures — B2.38.1

B2.38.1 aligns historical coin-art regression tests with the shared real-asset `CoinArt` architecture introduced in B2.38. No feature or gameplay changes.

# Current milestone: B2.37.1 — Real Coin Asset Presentation Fix

See `B2_37_1_MILESTONE.md`.

# Current milestone: B2.35.2 — Legacy/Test Tray Regression Alignment

See `B2_35_2_MILESTONE.md`. Application behavior is unchanged from B2.35.1; this release aligns the tests with the approved branch flow.

# B2.34 — Development Battle Tray Gameplay Activation

Baseline: B2.33 Court + approved artwork mappings.

## Milestone
Connect the Development Battle Tray carried from PLAY > YOUR TRAY into the existing approved Dula gameplay already implemented in the Court/controller.

- PLAY still passes `YOUR TRAY` into `DulaCourtScreen`.
- Dula Battle Tray shows only remaining Being/Trap coins from that carried tray.
- Neutral default: no coin is armed at Court entry.
- First tap focuses/selects a Being or deployable Trap coin.
- Second tap on the already-selected coin opens its gameplay action sheet.
- Long-press remains a shortcut to the same gameplay action sheet.
- Being action: SUMMON through the existing ALLAN rules; successful summon consumes one battle copy, spends ALLAN Charge, and manifests at the current player's Home zone.
- Round 1 remains Deployment Only; PASS finishes that player's deployment turn.
- Trap action: DEPLOY enters the existing legal-zone placement flow; successful deployment consumes one trap copy and its configured cost.
- Existing reactive/manual trap resolution, movement, attack, 3-action turns after setup, 3:00 timer, 5 Hearts, ALLAN, PASS, and Court geometry are preserved.
- No B2.32 Court scale-cap behavior is reintroduced.

## Windows
Extract to:
`C:\projects\PISONET\b2_34`

Then run:
`flutter create .`
`flutter pub get`
`flutter analyze`
`flutter test`
`flutter run`


## B2.35 — Isolated Gameplay Migration Lab

Adds a separate **B2.35 LAB** route from PLAY. The normal DULA route is unchanged.
The lab uses the new B2 Court/HUD presentation while reading real DulaMatchController
round, turn, actions, ALLAN charge, timer, PASS state, and the current PLAY tray loadout.
This is intentionally an isolated migration surface so summon/trap/movement/combat can
be connected in later parity passes without destabilizing the approved DULA screen.

## B2.35.1
PLAY now branches to Legacy Tray and Test Tray. Test Tray copies YOUR TRAY and routes DULA to the New Court development screen.

## B2.36 Test Tray Folklore Coin Art Pass
Test Tray now uses descriptive flat folklore coin art with the label and inventory count inside each coin. Legacy Tray is unchanged.

## B2.37 — Real Coin Artwork Assets
Test Tray now uses real PNG assets from the approved 9-coin artwork sheet. Labels and inventory quantities remain rendered by Flutter inside each coin. Legacy Tray is unchanged.


## B2.37.2 — Real Coin Asset Regression Alignment
Corrective pass: fixed the nine-real-asset regression path assertion and removed the obsolete generated folklore painter. No gameplay or visual redesign.


## B2.38
Unified real coin artwork across Test Tray, New Court Battle Tray, Collection, and Coin Details. See `B2_38_MILESTONE.md`.

## B2.38.2
The Test Tray → DULA New Court development screen now renders its compact Battle Tray with the same shared real PNG coin artwork used by Collection/Test Tray/Details. See `B2_38_2_MILESTONE.md`.


## B2.39
See `B2_39_MILESTONE.md` for Coin Action Ring, Home-only summon placement, 2D Being action figures, ownership direction/base, HP display, and Flutter combat-feedback animation foundation.


## B2.39.1
Summon Placement regression alignment. Normal hex selection remains selection-only; Home-zone summon placement is validated as its own interaction state.


## B2.40

New Court interaction package: Coin/Being Action Rings, in-coin ALLAN requirement orbs, Home-zone summon placement, bottom-anchored clipped 2D action figures, player-side occupied-hex glow, vertical backside HP gauge, legal movement/attack highlighting, and Flutter lunge/recoil/damage feedback wiring.


## B2.41.1
Court overlay wiring correction. Adds the missing `_SeamlessSiquijorCourt` parameters/callback fields needed by the top-layer Being Action Ring and Attack Choice Ring. No gameplay or visual redesign. See `B2_41_1_MILESTONE.md`.

## B2.42.2
New Court interaction/direct-attack correction: routine MOVE/SUMMON/ATTACK instruction banners removed; invalid field taps are non-blocking; direct Player attacks complete Heart resolution even when the legacy pre-B2.43 reactive hand window would otherwise stall; Player HUD shows animated -1 Heart feedback; Action Ring safe positioning improved; supplied Siquijor mellow track is the looping New Court BGM; event-driven Battle SFX hooks added. Exact-hex hidden Traps remain B2.43.


## B2.42.3
See `B2_42_3_MILESTONE.md` for the approved battle state, victory, and audio polish scope.

## B2.43
Hidden exact-hex Trap deployment and Activation Protocol. Snare Wire and Ipo-ipo are New Court deployed hex traps; Guardian Veil remains a tray-only reactive defense. Includes owner-only hidden markers, non-pausing activation prompts, activation-only opponent feedback, and BGM/SFX audio-focus mixing.

## B2.43.1
Regression alignment and cleanup only: updates the B2.39 Coin Action Ring test for the B2.43 SUMMON / DEPLOY / REACTIVE states and removes the unused `_cancelSummon` helper. Gameplay is unchanged.

## B2.44.4
Court Tutorial Guidance Pass: readable Coach Card, explicit DO THIS instructions, animated target arrow, and step-by-step Court orientation/guidance.

## B2.44.4.1
Test-only hotfix for the B2.44.4 Court tutorial guidance regression test. Corrects literal `$action` matching; gameplay and tutorial behavior are unchanged. See `B2_44_4_1_MILESTONE.md`.


## B2.44.4.4
Tutorial Flow Completion Fix. See `B2_44_4_4_MILESTONE.md`.

## B2.44.4.5
Tutorial target/camera/coach hotfix: Snare Wire target correction, finisher Aswang auto-pan, compact auto-hiding Coach Card with reopen icon. B2.43.1 gameplay remains protected.

## B2.47.3
Responsive architecture correction: bootstrap orientation reset, post-frame phone/tablet policy, true tablet physical rotation, full-width tablet landscape Tray, non-shrinking top-layer focused Coin, continuous side-Coin rail, and compact landscape actions/nav. See `B2_47_3_MILESTONE.md`.


## B2.47.4 — Regression Cleanup Hotfix
See `B2_47_4_MILESTONE.md`. This patch only aligns regression tests and removes dead carousel-arrow code; runtime UI/gameplay behavior is unchanged.

## B2.47.5 — Tablet Orientation + Carousel Gesture Architecture Fix
See `B2_47_5_MILESTONE.md`. Removes the static Android landscape activity lock so tablets can follow physical rotation, keeps route-aware phone orientation policy, and moves Test Tray horizontal dragging to the full carousel showcase so swipes can begin directly on the focused Coin.


## B2.47.6 — Root Tablet Orientation + Crisp Swipe Fix
See `B2_47_6_MILESTONE.md`. Tablet detection now uses the full physical display and explicitly allows all rotations; Test Tray browsing changes from free-follow drag to one-Coin threshold swipes while preserving flip/SFX and long-press Action Ring.


## B2.48
See `B2_48_MILESTONE.md` for the Coin depth and Test Tray label/pagination cleanup milestone.

## B2.49
Physical Coin depth pass: thicker extruded rim, slight perspective at rest, grounded shadow, and true thick edge during full-token flip. Based on B2.48.

## B2.49.2
Coin face clip fix: artwork is strictly clipped to the inner circular face so it cannot bleed into or outside the rim.

## B2.50.4
Transparent New Court Battle Tray: removes only the dark tray background/border; ALLAN, Coins and PASS remain unchanged.

## B2.50.5
New Court live gameplay now renders the Court world underneath the transparent Battle Tray; tray controls remain fixed overlays. Legacy/tutorial framing is unchanged.

## B2.50.7
Tablet live-New-Court Battle Tray Coins are 45% larger; phone and protected tutorial/prototype layouts are unchanged.

## B2.50.8
Live New Court Battle Tray ALLAN presentation changed to five standalone elemental orbs: no ALLAN text, no numeric counter, no enclosing panel/outline. Resource behavior is unchanged. PASS remains unchanged.

## B2.50.9 — Elemental ALLAN Orb Regression Alignment
Regression-only milestone. Aligns legacy B2.26–B2.30 tests with the approved B2.50.8 five standalone elemental ALLAN orb presentation. No production UI/gameplay behavior changed.


## B2.50.10
Final transparent Battle Tray regression alignment; production behavior unchanged.

## B2.51 — New Court AOE Mechanics
Live New Court now wires the existing AOE domain mechanics into field gameplay with legal-primary-zone highlighting, first-tap footprint preview, second-tap commit, multi-Being damage feedback, and preserved HOME-primary Player-damage rules. Legacy and tutorial/prototype behavior remain protected. See `B2_51_MILESTONE.md`.

## B2.52.1 — Snare Compile Repair
Repairs the B2.52 undefined `roundLimitAttacker` compile error and routes Snare attack-disable enforcement through the actual Being/AOE/Player attack paths. AOE attack usage is also recorded for repeat-attack enforcement. No visual changes.

## B2.53
New Court HUD & Day/Night redesign: 3 red Turn/Action orbs above 5 blue ALLAN orbs, identical dimensions; compact half-Sun/half-Moon 3-Day/2-Night environmental cycle; larger gold PASS. Gameplay foundation remains B2.52.1.

## B2.53.1
Regression alignment for the two obsolete B2.16 HUD presentation assertions after the approved B2.53 New Court HUD redesign. Production source is unchanged from B2.53.


## B2.54
See `B2_54_MILESTONE.md` for Zoom Lock and local Continue Dula foundation.

## B2.55
Navigation-friendly Zoom Lock: locked scale + locked vertical drag, horizontal Court navigation preserved.

## B2.56
Summon available-hex camera focus, Zone Affinity Healing v1, and approved 12/12 Test Tray roster. See `B2_56_MILESTONE.md`.

## B2.56.1 — Summon Camera & Confirmation Repair
See `B2_56_1_MILESTONE.md`.


## B2.57
See `B2_57_MILESTONE.md`.

## B2.58 — Court Interaction & Animation Polish
Trap DEPLOY legal-hex focus, small-screen camera defaults, responsive HUD overflow repair, Being move animation, and continuous/burst Zone Affinity healing visuals. See `B2_58_MILESTONE.md`.

## B2.59 — Living Court: Time & Weather
Adds the five-stage Morning → Midday → Afternoon → Dark Night → Dawn Court presentation cycle plus independent Clear / Cloudy / Rainy weather. Weather persists for multiple rounds and Continue Dula restores the environmental state. Weather is visual-only in this milestone. See `B2_59_MILESTONE.md`.

## B2.60 — Playable Tiyanak
Adds Tiyanak as a Collection/Test Tray/Battle Tray Being with Village Affinity, Move +1, Ally-Zone Movement, Kagat, Tae Throw and Cry team mobility. Ipo-ipo enemy-entry activation is enabled without inventing its still-unapproved displacement geometry.


## B2.60.2
Tiyanak balance update: 39 max HP and Kagat 10 damage. See B2_60_2_MILESTONE.md.

## B2.61 — Multi-Court Foundation
The current Siquijor battlefield is now Court 01 in a reusable Court registry. Position, biome and terrain affinity tags are data-defined so future Courts can reuse the same Dula engine without copying the gameplay screen. See `B2_61_MILESTONE.md`.

## B2.61.1
Multi-Court UI & Regression Alignment: visible registry-driven Test Tray Court selector (currently SIQUIJOR — COURT 01) plus legacy Court 01 regression-test alignment. No Court 02 content.
# B2.79 — Mount Banahaw Court 04

See `B2_79_MILESTONE.md` for the production Court, multi-affinity, visual,
animation, cultural-boundary, and 14-Court catalog contract.

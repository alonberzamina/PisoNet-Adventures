# B2.60.1 — Animated Court Test Repair

Regression-only patch on top of B2.60.

- Replaces the obsolete `pumpAndSettle()` call in `b2_connected_court_cardinality_test.dart` with bounded pumping.
- Preserves the actual B2.16.1 structural contract: five connected zone meshes, each with six playable hexes.
- No production Dart code, gameplay mechanics, artwork, Living Court animation, or Tiyanak behavior is changed.

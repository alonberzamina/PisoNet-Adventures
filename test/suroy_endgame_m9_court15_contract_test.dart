import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M9 uses the Suroy-owned exact-hex Siquijor court implementation', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();
    final bridge = File(
      'lib/features/suroy/presentation/suroy_endgame_court_bridge.dart',
    ).readAsStringSync();
    final foundation = File(
      'lib/features/suroy/court/domain/suroy_court_3x10_foundation.dart',
    ).readAsStringSync();

    expect(screen.contains('SuroyHexRules.hexCount'), isTrue);
    expect(screen.contains('SuroyHexRules.coordinates'), isTrue);
    expect(screen.contains('COURT 15 — SIQUIJOR'), isTrue);
    expect(bridge.contains("'siquijor_hex_15'"), isTrue);
    expect(foundation.contains('class SuroyCourt3x10Foundation'), isTrue);

    for (final source in <String>[screen, bridge, foundation]) {
      expect(source.contains('/dula/'), isFalse);
      expect(source.contains('HexEngagementRules'), isFalse);
    }
  });
}

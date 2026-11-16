import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M19 actual Adventure map runtime remains fully Suroy-owned', () {
    final catalog = File(
      'lib/features/suroy/domain/suroy_adventure_map_catalog.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    for (final source in <String>[catalog, screen]) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('local_dula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
      expect(source.contains('/dula/'), isFalse);
      expect(source.contains('HexEngagementRules'), isFalse);
    }

    expect(screen, contains("import '../court/domain/suroy_court_3x10_foundation.dart';"));
    expect(screen, contains("import '../court/domain/suroy_hex_rules.dart';"));
    expect(screen, contains("import '../court/presentation/suroy_court_3x10_renderer.dart';"));

    // The map catalog remains completely Dula-independent as well.
    expect(catalog.contains('/dula/'), isFalse);
  });
}

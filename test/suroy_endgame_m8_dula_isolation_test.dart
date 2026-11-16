import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M8 bridge is fully Suroy-owned and imports no Dula court/runtime code', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_endgame_court_bridge.dart',
    ).readAsStringSync();

    expect(source.contains('suroy_endgame_court_catalog.dart'), isTrue);
    expect(source.contains('suroy_hex_rules.dart'), isTrue);
    expect(source.contains('/dula/'), isFalse);
    expect(source.contains('court_definition.dart'), isFalse);
    expect(source.contains('court_exact_hex_terrain_resolver.dart'), isFalse);
    expect(source.contains('hex_engagement_rules.dart'), isFalse);
    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('dula_match_controller'), isFalse);
    expect(source.contains('local_dula'), isFalse);
    expect(source.contains('DulaMatchSnapshotCodec'), isFalse);
    expect(source.contains('local_dula_match_sync'), isFalse);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M55 Story Court centralizes Pagaspas terrain interaction resolution', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('SuroyCrossBeingInteractionRuntime().resolvePagaspasTerrain'),
    );
    expect(source, contains('_kapreSkillState = terrain.kapreState'));
    expect(source, contains('_sirenaSkillState = terrain.sirenaState'));
  });
}

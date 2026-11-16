import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M34.0.1 GABA turn derives accessible hexes from Story access profile', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source.contains('_definition.hexes'), isFalse);
    expect(
      source,
      contains('_activeProfile.canEnter(hex, _activeStoryFlags)'),
    );
    expect(source, contains('for (var hex = 0; hex < _hexCount; hex++)'));
  });
}

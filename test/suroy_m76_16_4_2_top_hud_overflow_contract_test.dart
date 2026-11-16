import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.4.2 status override width matches copied top HUD slots', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'final hasStatusOverride=\n'
        '            mayaStatusOverride!=null || diegoStatusOverride!=null;',
      ),
    );
    expect(
      source,
      contains(
        '((hasStatusOverride || aiPlayerId!=null)?176.0:126.0)*uiScale',
      ),
    );
    expect(
      source,
      isNot(contains('(aiPlayerId==null?126.0:176.0)*uiScale')),
    );
  });
}

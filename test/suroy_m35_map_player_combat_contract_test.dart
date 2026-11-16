import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M35 Story Court uses allied Being combat instead of generic player damage', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyPlayerPartyState'));
    expect(source, contains('SuroyPlayerBeingCombatRuntime'));
    expect(source, contains('SuroyPlayerBeingMarker'));
    expect(source, contains('BEING ATTACK'));
    expect(source, contains('_selectedPlayerBeingId'));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.15 Kapre remains Suroy allied AI without Dula parity state', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('being.kind == SuroyPlayerBeingKind.kapre'));
    expect(
      source,
      contains('KAPRE is allied AI and cannot receive player commands.'),
    );
    expect(source, isNot(contains('DulaParityCourtControls')));
    expect(source, isNot(contains('ApprovedDulaCourtParity')));
  });
}

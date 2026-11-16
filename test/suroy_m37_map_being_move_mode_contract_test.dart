import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.6 Story Court uses copied Dula selected-Being movement', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_beingMoveMode'));
    expect(source, contains('_moveSelectedBeingTo(hex)'));
    expect(source, contains("Key('m37_move_being')"));
    expect(source, contains("'MOVE BEING'"));
    expect(source, contains('SuroyDulaGameplayParity'));
    expect(source, contains('_activeProfile.canEnter('));
    expect(source, contains('adjacency: _adjacency'));
  });
}

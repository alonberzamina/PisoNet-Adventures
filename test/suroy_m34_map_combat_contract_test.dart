import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M34 Story Court exposes minimal Suroy PvE combat hooks', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyPlayerBeingCombatRuntime'));
    expect(source, contains('SuroyPveEnemyTurnEngine'));
    expect(source, contains('m34_attack_gaba'));
    expect(source, contains('m34_gaba_turn'));
    expect(source, contains('_attackNearestGaba'));
    expect(source, contains('_runGabaTurn'));
  });
}

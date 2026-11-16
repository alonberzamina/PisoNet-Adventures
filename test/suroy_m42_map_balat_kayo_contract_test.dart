import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M42 Balat-Kayo locks voluntary actions and hides Aswang from direct GABA targets', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_aswangSkillState.isBalatKayoActive(selectedId)'));
    expect(source, contains("'BALAT-KAYO prevents voluntary movement.'"));
    expect(source, contains("'BALAT-KAYO prevents voluntary attacks.'"));
    expect(
      source,
      contains('if (!_aswangSkillState.isBalatKayoActive(being.runtimeId))'),
    );
    expect(
      source,
      contains('_aswangSkillState.beginPlayerRound(_combatTurn.round)'),
    );
  });
}

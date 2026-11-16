import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M47 Story Court passes active Usok into real GABA turn', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    // M76.24 preserves the live Kapre Usok state in a local turn-state variable
    // so allied-AI Kapre may update it before the hostile GABA phase resolves.
    expect(source, contains('var kapreSkillForGabaTurn = _kapreSkillState;'));
    expect(source, contains('usokState: kapreSkillForGabaTurn'));
    expect(source, contains('result.usokSuppressedEnemyIds'));
    expect(source, contains("' USOK suppressed "));
  });
}

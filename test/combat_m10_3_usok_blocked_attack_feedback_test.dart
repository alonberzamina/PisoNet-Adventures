import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('blocked Usok range choice explains the legal alternatives', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('match.isAttackSuppressedByUsok(attacker:being,attack:attack)'),
    );
    expect(source, contains('USOK — RANGE ATTACK BLOCKED'));
    expect(
      source,
      contains('Move outside the enemy Usok or use a Melee attack.'),
    );
    expect(source, contains('_battleAudio.invalidAction()'));

    final guard = source.indexOf(
      'match.isAttackSuppressedByUsok(attacker:being,attack:attack)',
    );
    final selection = source.indexOf('match.selectAttack(attack)', guard);
    expect(guard, greaterThanOrEqualTo(0));
    expect(selection, greaterThan(guard));
    expect(source.substring(guard, selection), contains('return;'));
  });
}

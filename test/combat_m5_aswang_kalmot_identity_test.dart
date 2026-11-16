import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/models/being_attack.dart';
import 'package:pisonet_adventures/data/prototype_combat_profiles.dart';

void main() {
  test('COMBAT-M5 gives Aswang the approved Kalmot identity', () {
    final kalmot = combatProfileFor('aswang').attacks
        .firstWhere((attack) => attack.id == 'aswang_claw');

    expect(kalmot.name, 'Kalmot');
    expect(kalmot.range, AttackRange.melee);
    expect(kalmot.area, AreaPattern.single);
    expect(kalmot.damage, 36);
    expect(kalmot.playerReach, isTrue);
    expect(kalmot.description, contains('Kalmot ng Aswang'));
    expect(kalmot.description, contains('no additional status'));
    expect(kalmot.description, contains('forced movement'));
  });

  test('action and tutorial surfaces use Kalmot without changing stable ID', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source, contains("attack.id!='aswang_claw'"));
    expect(source, contains('CHOOSE KALMOT'));
    expect(source, contains('TAP: KALMOT · MELEE'));
    expect(source, isNot(contains('CHOOSE CLAW')));
    expect(source, isNot(contains('TAP: CLAW · MELEE')));
  });
}

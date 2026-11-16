import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M44 Story Court wires Sipa, Ikot-Ikot, Hagis-Sanga and Paikot movement', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_activeTikbalangSkillRuntime.useSipa'));
    expect(source, contains('_activeTikbalangSkillRuntime.useIkotIkot'));
    expect(source, contains('_activeTikbalangSkillRuntime.useHagisSanga'));
    expect(source, contains('randomizedMoveEnemyIds:'));
    expect(source, contains('result.movedEnemyIds'));
    expect(source, contains("Key('m44_ikot_ikot')"));
    expect(source, contains("Key('m44_hagis_sanga')"));
    expect(source, contains("Key('m44_ligaw_na_landas_status')"));
    expect(source, contains("Key('m44_paikot_ikot_status')"));
  });
}

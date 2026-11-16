import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.6 copies Dula MOVE values and exact-hex movement rules', () {
    final rules = File(
      'lib/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(rules, contains('combatProfileFor(being.kind.name).move'));
    expect(rules, contains('for (var step = 1; step <= move; step++)'));
    expect(rules, contains('occupiedHexes.contains(candidate)'));
    expect(rules, contains('isEngagedAt('));

    expect(court, contains('CourtExactHexTerrainResolver.legalMovementHexes('));
    expect(court, contains('baseMove: combatProfileFor(visual.beingId).move'));
    expect(court, isNot(contains('SuroyPixelCourt3x10Foundation.adjacentHexes(origin)')));
  });

  test('M76.16.6 preserves Dula movement presentation ordering', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('_visualHexOverrides[id] = from'));
    expect(court, contains('Duration(milliseconds: 700)'));
    expect(court, contains('_visualHexOverrides.remove(id)'));
  });

  test('M76.16.6 uses Dula exact-hex attack distances', () {
    final rules = File(
      'lib/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart',
    ).readAsStringSync();

    expect(rules, contains('AttackRange.melee'));
    expect(rules, contains('AttackRange.range1'));
    expect(rules, contains('AttackRange.range2'));
    expect(rules, contains('return 1;'));
    expect(rules, contains('return 2;'));
    expect(rules, contains('return 3;'));
  });

  test('M76.16.6 ranged skill constants match copied Dula exact-hex tiers', () {
    final expectations = <String, List<String>>{
      'lib/features/suroy/pve/domain/suroy_aswang_skill_contract.dart': [
        'tikTikRange = 2',
      ],
      'lib/features/suroy/pve/domain/suroy_duwende_skill_contract.dart': [
        'pitikBatoRange = 2',
        'punsoRange = 2',
      ],
      'lib/features/suroy/pve/domain/suroy_kapre_skill_contract.dart': [
        'usokRange = 3',
      ],
      'lib/features/suroy/pve/domain/suroy_manananggal_skill_contract.dart': [
        'hagupitRange = 2',
      ],
      'lib/features/suroy/pve/domain/suroy_sirena_skill_contract.dart': [
        'flashFloodRange = 2',
        'luringSongRange = 3',
      ],
      'lib/features/suroy/pve/domain/suroy_tikbalang_skill_contract.dart': [
        'ikotIkotRange = 2',
        'hagisSangaRange = 3',
      ],
      'lib/features/suroy/pve/domain/suroy_tiyanak_skill_contract.dart': [
        'taeThrowRange = 2',
      ],
    };

    for (final entry in expectations.entries) {
      final source = File(entry.key).readAsStringSync();
      for (final needle in entry.value) {
        expect(source, contains(needle), reason: entry.key);
      }
    }
  });

  test('M76.16.6 remains independent from live Dula', () {
    for (final path in <String>[
      'lib/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart',
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    ]) {
      final source = File(path).readAsStringSync();
      expect(source, isNot(contains('features/dula/')));
    }
  });
}

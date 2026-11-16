import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';

void main() {
  test('M77.35.3 ordinary GABA roster does not invent Manananggal', () {
    expect(
      SuroyGabaBeingKind.values.map((kind) => kind.name).toSet(),
      <String>{
        'duwende',
        'aswang',
        'tiyanak',
        'tikbalang',
        'sirena',
        'kapre',
      },
    );
    expect(
      SuroyGabaBeingKind.values.map((kind) => kind.name),
      isNot(contains('manananggal')),
    );
  });

  test('M77.35.3 Manananggal belongs to the Book 1 endgame boss model', () {
    expect(
      SuroyBook1EndgameBoss.values.map((boss) => boss.name).toSet(),
      containsAll(<String>{'tiyanak', 'manananggal', 'sirena'}),
    );
    expect(
      SuroyBook1EndgameSiegeContract.bosses[
        SuroyBook1EndgameCourt.biringan
      ],
      SuroyBook1EndgameBoss.manananggal,
    );
  });

  test('M77.35.3 enemy engine preserves validated GABA Kapre AOE only', () {
    final source = File(
      'lib/features/suroy/pve/domain/suroy_pve_enemy_turn_engine.dart',
    ).readAsStringSync();

    expect(source, contains('M77.34.2: AOE-capable GABA choose the best legal Hampas primary'));
    expect(source, contains("attackId: 'kapre_heavy_strike'"));
    expect(source, isNot(contains('SuroyGabaBeingKind.manananggal')));
    expect(source, isNot(contains('forcedMoveHexByBeingId')));
    expect(source, isNot(contains('pagaspasOnCooldown')));
  });
}
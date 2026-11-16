import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';

void main() {
  const runtime = SuroySirenaSkillRuntime();
  const sirena = SuroyPlayerBeing(
    runtimeId: 'sirena',
    kind: SuroyPlayerBeingKind.sirena,
    hex: 1,
    maxHp: 45,
    hp: 45,
    attackDamage: 10,
    attackRange: 1,
  );
  final fullCourt = <int>[for (var i = 0; i < 30; i++) i];

  test('M77.29 Flash Flood mirrors Dula edge clipping instead of requiring seven hexes', () {
    final result = runtime.useFlashFlood(
      attacker: sirena,
      skillState: const SuroySirenaSkillState(),
      targetHex: 0,
      accessibleHexes: fullCourt,
    );

    expect(result.applied, isTrue);
    expect(result.affectedHexes, contains(0));
    expect(result.affectedHexes.length, lessThan(7));
    expect(
      result.skillState.hasActiveFlashFlood(sirena.runtimeId),
      isTrue,
    );
  });

  test('M77.29 center Flash Flood still produces the normal complete footprint', () {
    const centerSirena = SuroyPlayerBeing(
      runtimeId: 'sirena_center',
      kind: SuroyPlayerBeingKind.sirena,
      hex: 10,
      maxHp: 45,
      hp: 45,
      attackDamage: 10,
      attackRange: 1,
    );

    final result = runtime.useFlashFlood(
      attacker: centerSirena,
      skillState: const SuroySirenaSkillState(),
      targetHex: 13,
      accessibleHexes: fullCourt,
    );

    expect(result.applied, isTrue);
    expect(result.affectedHexes.length, 7);
    expect(
      SuroySirenaSkillContract.flashFloodMaximumHexes,
      7,
    );
    expect(
      SuroySirenaSkillContract.flashFloodDurationRoundTransitions,
      2,
    );
  });

  test('M77.29 target still must belong to the current legal Court hex set', () {
    final result = runtime.useFlashFlood(
      attacker: sirena,
      skillState: const SuroySirenaSkillState(),
      targetHex: 0,
      accessibleHexes: <int>[for (var i = 1; i < 30; i++) i],
    );

    expect(result.applied, isFalse);
    expect(result.kind, SuroySirenaSkillResultKind.blocked);
    expect(result.affectedHexes, isEmpty);
  });

  test('M77.29 Suroy copies frozen Dula distinction: Usok requires 7, Flash Flood does not', () {
    final dula = File(
      'lib/features/dula/domain/dula_match_controller.dart',
    ).readAsStringSync();
    final suroy = File(
      'lib/features/suroy/pve/domain/suroy_sirena_skill_runtime.dart',
    ).readAsStringSync();

    expect(dula, contains('smokeHexes.length != 7'));

    final dulaFloodStart = dula.indexOf("if (attack.id == 'sirena_water_lash')");
    final dulaNextSkill = dula.indexOf("if (attack.id == 'tikbalang_lost_trail')", dulaFloodStart);
    expect(dulaFloodStart, greaterThanOrEqualTo(0));
    expect(dulaNextSkill, greaterThan(dulaFloodStart));
    final dulaFloodBlock = dula.substring(dulaFloodStart, dulaNextSkill);
    expect(dulaFloodBlock, isNot(contains('length != 7')));

    expect(suroy, isNot(contains('flashFloodExpectedHexes')));
    expect(suroy, isNot(contains('complete seven-hex field')));
  });
}

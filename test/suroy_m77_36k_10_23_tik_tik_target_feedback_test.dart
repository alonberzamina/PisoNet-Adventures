import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

const _rules = SuroyDulaPveCombatRules();
const _runtime = SuroyAswangSkillRuntime(
  combat: SuroyPveCombatRuntime(rules: _rules),
);
const _aswang = SuroyPlayerBeing(
  runtimeId: 'ally',
  kind: SuroyPlayerBeingKind.aswang,
  hex: 8,
  maxHp: 50,
  hp: 30,
  attackDamage: 36,
  attackRange: 1,
);
const _party = SuroyPlayerPartyState(
  beings: <String, SuroyPlayerBeing>{'ally': _aswang},
);

SuroyPveEnemy _authoredTarget({
  required int wave,
  int hex = 2,
  int hp = 50,
  bool veiledFixture = false,
}) {
  final authored = SuroyBook1EndgameDavaoProfile.pressure.waves
      .singleWhere((entry) => entry.sequence == wave);
  final aswang = authored.entries
      .singleWhere((entry) => entry.being == SuroyGabaBeingKind.aswang);
  return SuroyPveEnemy(
    runtimeId: 'target',
    waveId: authored.id,
    being: aswang.being,
    // Explicit modifier fixture retains generic Veiled feedback coverage.
    // The authored Davao Aswang no longer carries this modifier.
    modifiers: veiledFixture
        ? const <SuroyGabaModifier>{SuroyGabaModifier.veiled}
        : aswang.modifiers,
    hex: hex,
    maxHp: 50,
    hp: hp,
  );
}

SuroyPveRuntimeState _state(SuroyPveEnemy enemy) => SuroyPveRuntimeState(
      enemies: <String, SuroyPveEnemy>{enemy.runtimeId: enemy},
      waves: <String, SuroyPveWaveState>{
        enemy.waveId: SuroyPveWaveState(
          waveId: enemy.waveId,
          sequence: SuroyBook1EndgameDavaoProfile.pressure.waves
              .singleWhere((wave) => wave.id == enemy.waveId)
              .sequence,
          enemyIds: <String>{enemy.runtimeId},
        ),
      },
      nextRuntimeOrdinal: 9,
    );

SuroyAswangTikTikResult _attack(
  SuroyPveRuntimeState state, {
  bool affinity = false,
  String targetId = 'target',
}) =>
    _runtime.useTikTik(
      attacker: _aswang,
      partyState: _party,
      pveState: state,
      targetId: targetId,
      amoyDugoAffinityActive: affinity,
    );

void _expectNoMutation(
  SuroyAswangTikTikResult result,
  SuroyPveRuntimeState state,
) {
  expect(result.applied, isFalse);
  expect(result.pveState, same(state));
  expect(result.partyState, same(_party));
  expect(result.damageApplied, 0);
  expect(result.healingApplied, 0);
  expect(result.amoyDugoBonusApplied, 0);
}

void main() {
  test('ordinary authored Aswang can be hit at the screenshot distance', () {
    final enemy = _authoredTarget(wave: 3);
    expect(enemy.modifiers, isNot(contains(SuroyGabaModifier.veiled)));
    expect(_rules.hexDistance3x10(_aswang.hex, enemy.hex), 2);
    final result = _attack(_state(enemy));
    expect(result.applied, isTrue);
    expect(result.damageApplied, 27);
    expect(result.pveState.enemies['target']!.hp, 23);
    expect(result.healingApplied, 8);
    expect(result.partyState.beings['ally']!.hp, 38);
  });

  test('explicit Veiled fixture retains in-range rejection feedback', () {
    final enemy = _authoredTarget(wave: 2, veiledFixture: true);
    expect(enemy.modifiers, contains(SuroyGabaModifier.veiled));
    expect(_rules.hexDistance3x10(_aswang.hex, enemy.hex), 2);
    final state = _state(enemy);
    final result = _attack(state);
    _expectNoMutation(result, state);
    expect(result.kind, SuroyAswangSkillResultKind.invalidTarget);
    expect(result.message,
        'This GABA Being is Veiled. Move adjacent to use Tik-tik.');
    expect(result.message, isNot(contains('out of range')));
  });

  test('adjacent Tik-tik still damages and heals against Veiled Aswang', () {
    final enemy = _authoredTarget(wave: 2, hex: 3, veiledFixture: true);
    expect(_rules.hexDistance3x10(_aswang.hex, enemy.hex), 1);
    final result = _attack(_state(enemy));
    expect(result.applied, isTrue);
    expect(result.damageApplied, 27);
    expect(result.healingApplied, 8);
    expect(result.pveState.enemies['target']!.hp, 23);
  });

  for (final wave in <int>[2, 3]) {
    test('Wave $wave target beyond two hexes reports genuine range failure', () {
      final enemy = _authoredTarget(wave: wave, hex: 20);
      expect(_rules.hexDistance3x10(_aswang.hex, enemy.hex), greaterThan(2));
      final state = _state(enemy);
      final result = _attack(state);
      _expectNoMutation(result, state);
      expect(result.kind, SuroyAswangSkillResultKind.outOfRange);
      expect(result.message, 'Tik-tik target is out of range.');
    });
  }

  test('a blocked wounded target gives neither affinity damage nor healing', () {
    final state = _state(_authoredTarget(wave: 2, hp: 40, veiledFixture: true));
    final result = _attack(state, affinity: true);
    _expectNoMutation(result, state);
    expect(result.message, contains('Veiled'));
  });

  test('missing and defeated targets retain the active-target message', () {
    final enemy = _authoredTarget(wave: 2).copyWith(
      hp: 0,
      status: SuroyPveUnitStatus.defeated,
    );
    final state = _state(enemy);
    for (final targetId in <String>['target', 'missing']) {
      final result = _attack(state, targetId: targetId);
      _expectNoMutation(result, state);
      expect(result.kind, SuroyAswangSkillResultKind.invalidTarget);
      expect(result.message, 'Choose an active GABA Being.');
    }
  });

  test('the injected Court geometry remains authoritative for Tik-tik', () {
    final enemy = _authoredTarget(wave: 3, hex: 12);
    expect(_rules.hexDistance3x10(_aswang.hex, enemy.hex), 2);
    expect(const SuroyPveCombatRules().hexDistance3x10(_aswang.hex, enemy.hex),
        greaterThan(2));
    expect(_attack(_state(enemy)).applied, isTrue);
  });
}

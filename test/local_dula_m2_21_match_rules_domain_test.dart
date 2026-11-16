import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_match_rules.dart';

void main() {
  test('M2.21 locks the approved Local Dula match-setting ranges', () {
    expect(LocalDulaMatchRules.allowedInitialEnergy, <int>[3, 4, 5]);
    expect(LocalDulaMatchRules.allowedEnergyGainPerRound, <int>[1, 2]);
    expect(
      LocalDulaMatchRules.allowedMaxMoveOrAttackPerBeing,
      <int>[2, 3],
    );
    expect(LocalDulaMatchRules.allowedMaxActionsPerTurn, <int>[3, 4, 5]);
    expect(
      LocalDulaMatchRules.allowedMaxSummonedBeingsPerGame,
      <int>[3, 4, 5],
    );
    expect(LocalDulaMatchRules.allowedBattleTrayCoinLimit, <int>[5, 8, 12]);
  });

  test('M2.21 defaults preserve current Quick 5 production behavior', () {
    expect(
      LocalDulaMatchRules.defaults,
      const LocalDulaMatchRules(
        initialEnergy: 3,
        energyGainPerRound: 1,
        maxMoveOrAttackPerBeing: 2,
        maxActionsPerTurn: 3,
        maxSummonedBeingsPerGame: 3,
        battleTrayCoinLimit: 5,
      ),
    );
    expect(LocalDulaMatchRules.defaults.valid, isTrue);
  });

  test('M2.21 accepts every approved setting dimension', () {
    const rules = LocalDulaMatchRules(
      initialEnergy: 5,
      energyGainPerRound: 2,
      maxMoveOrAttackPerBeing: 3,
      maxActionsPerTurn: 5,
      maxSummonedBeingsPerGame: 5,
      battleTrayCoinLimit: 12,
    );
    expect(rules.valid, isTrue);
  });

  test('M2.21 rejects out-of-contract values', () {
    expect(
      LocalDulaMatchRules.defaults.copyWith(initialEnergy: 6).valid,
      isFalse,
    );
    expect(
      LocalDulaMatchRules.defaults.copyWith(energyGainPerRound: 3).valid,
      isFalse,
    );
    expect(
      LocalDulaMatchRules.defaults.copyWith(maxMoveOrAttackPerBeing: 4).valid,
      isFalse,
    );
    expect(
      LocalDulaMatchRules.defaults.copyWith(maxActionsPerTurn: 2).valid,
      isFalse,
    );
    expect(
      LocalDulaMatchRules.defaults.copyWith(maxSummonedBeingsPerGame: 6).valid,
      isFalse,
    );
    expect(
      LocalDulaMatchRules.defaults.copyWith(battleTrayCoinLimit: 10).valid,
      isFalse,
    );
  });

  test('M2.21 JSON round trip preserves the exact host contract', () {
    const rules = LocalDulaMatchRules(
      initialEnergy: 4,
      energyGainPerRound: 2,
      maxMoveOrAttackPerBeing: 2,
      maxActionsPerTurn: 4,
      maxSummonedBeingsPerGame: 4,
      battleTrayCoinLimit: 8,
    );

    expect(LocalDulaMatchRules.tryFromJson(rules.toJson()), rules);
    expect(
      LocalDulaMatchRules.tryFromJson(<String, Object>{
        ...rules.toJson(),
        'battleTrayCoinLimit': 7,
      }),
      isNull,
    );
    expect(
      LocalDulaMatchRules.tryFromJson(<String, Object>{
        'initialEnergy': 4,
      }),
      isNull,
    );
  });

  test('M2.21 fingerprint is stable and changes with room requirements', () {
    const rules = LocalDulaMatchRules.defaults;
    final same = LocalDulaMatchRules.tryFromJson(rules.toJson());
    expect(same, isNotNull);
    expect(same!.fingerprint, rules.fingerprint);
    expect(
      rules.copyWith(battleTrayCoinLimit: 8).fingerprint,
      isNot(rules.fingerprint),
    );
  });
}

/// Neutral gameplay limits consumed by [DulaMatchController].
///
/// Production Local Dula and Dev/Test Dula may each translate their own
/// settings models into this domain object. The controller must not depend on
/// Local Dula UI/session state or on Dev/Test global scope semantics.
class DulaRuntimeRules {
  const DulaRuntimeRules({
    required this.initialEnergy,
    required this.energyGainPerRound,
    required this.maxMoveOrAttackPerBeing,
    required this.maxActionsPerTurn,
    required this.maxSummonedBeingsPerGame,
  });

  static const DulaRuntimeRules standard = DulaRuntimeRules(
    initialEnergy: 3,
    energyGainPerRound: 1,
    maxMoveOrAttackPerBeing: 2,
    maxActionsPerTurn: 3,
    maxSummonedBeingsPerGame: 3,
  );

  final int initialEnergy;
  final int energyGainPerRound;
  final int maxMoveOrAttackPerBeing;
  final int maxActionsPerTurn;
  final int maxSummonedBeingsPerGame;

  bool get valid =>
      const <int>[3, 4, 5].contains(initialEnergy) &&
      const <int>[1, 2].contains(energyGainPerRound) &&
      const <int>[2, 3].contains(maxMoveOrAttackPerBeing) &&
      const <int>[3, 4, 5].contains(maxActionsPerTurn) &&
      const <int>[3, 4, 5].contains(maxSummonedBeingsPerGame);

  Map<String, Object> toJson() => <String, Object>{
        'initialEnergy': initialEnergy,
        'energyGainPerRound': energyGainPerRound,
        'maxMoveOrAttackPerBeing': maxMoveOrAttackPerBeing,
        'maxActionsPerTurn': maxActionsPerTurn,
        'maxSummonedBeingsPerGame': maxSummonedBeingsPerGame,
      };

  static DulaRuntimeRules? tryFromJson(Object? raw) {
    if (raw is! Map) return null;
    final json = Map<String, dynamic>.from(raw);
    final rules = DulaRuntimeRules(
      initialEnergy: json['initialEnergy'] as int? ?? -1,
      energyGainPerRound: json['energyGainPerRound'] as int? ?? -1,
      maxMoveOrAttackPerBeing:
          json['maxMoveOrAttackPerBeing'] as int? ?? -1,
      maxActionsPerTurn: json['maxActionsPerTurn'] as int? ?? -1,
      maxSummonedBeingsPerGame:
          json['maxSummonedBeingsPerGame'] as int? ?? -1,
    );
    return rules.valid ? rules : null;
  }
}

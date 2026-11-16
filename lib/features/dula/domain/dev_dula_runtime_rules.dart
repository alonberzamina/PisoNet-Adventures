
class DevDulaRuntimeRules {
  const DevDulaRuntimeRules({
    required this.initialEnergy,
    required this.energyGainPerRound,
    required this.maxActionsPerTurn,
    this.maxMoveOrAttackPerBeing = 2,
    this.maxSummonedBeingsPerGame = 3,
  });

  final int initialEnergy;
  final int energyGainPerRound;
  final int maxActionsPerTurn;
  final int maxMoveOrAttackPerBeing;
  final int maxSummonedBeingsPerGame;

  bool get valid =>
      const <int>[3, 4, 5].contains(initialEnergy) &&
      const <int>[1, 2].contains(energyGainPerRound) &&
      const <int>[3, 4, 5].contains(maxActionsPerTurn) &&
      const <int>[2, 3].contains(maxMoveOrAttackPerBeing) &&
      const <int>[3, 4, 5].contains(maxSummonedBeingsPerGame);
}

/// One foreground Dev/Test Dula runtime may be active at a time.
///
/// The Test Tray explicitly begins this scope before opening the gameplay
/// migration lab and clears it after that route returns. Normal Dula routes
/// never begin this scope, so production controller behavior stays unchanged.
class DevDulaRuntimeScope {
  DevDulaRuntimeScope._();

  static DevDulaRuntimeRules? _active;

  static DevDulaRuntimeRules? get active => _active;
  static bool get enabled => _active != null;

  static void begin(DevDulaRuntimeRules rules) {
    if (!rules.valid) {
      throw ArgumentError('Invalid Dev Dula runtime rules');
    }
    _active = rules;
  }

  static void clear() => _active = null;
}

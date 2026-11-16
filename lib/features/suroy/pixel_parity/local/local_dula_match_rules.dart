import 'dart:convert';

import 'package:flutter/foundation.dart';

/// Production Local Dula match configuration selected by the host before a
/// room is created.
///
/// This deliberately does not depend on Dev Tray settings or process-global
/// runtime overrides. A Local Dula room will advertise and later snapshot one
/// concrete instance of this contract.
@immutable
class LocalDulaMatchRules {
  const LocalDulaMatchRules({
    required this.initialEnergy,
    required this.energyGainPerRound,
    required this.maxMoveOrAttackPerBeing,
    required this.maxActionsPerTurn,
    required this.maxSummonedBeingsPerGame,
    required this.battleTrayCoinLimit,
  });

  final int initialEnergy;
  final int energyGainPerRound;
  final int maxMoveOrAttackPerBeing;
  final int maxActionsPerTurn;
  final int maxSummonedBeingsPerGame;
  final int battleTrayCoinLimit;

  /// Preserves the current Local Dula opening behavior: Quick 5 with normal
  /// production combat limits.
  static const defaults = LocalDulaMatchRules(
    initialEnergy: 3,
    energyGainPerRound: 1,
    maxMoveOrAttackPerBeing: 2,
    maxActionsPerTurn: 3,
    maxSummonedBeingsPerGame: 3,
    battleTrayCoinLimit: 5,
  );

  static const allowedInitialEnergy = <int>[3, 4, 5];
  static const allowedEnergyGainPerRound = <int>[1, 2];
  static const allowedMaxMoveOrAttackPerBeing = <int>[2, 3];
  static const allowedMaxActionsPerTurn = <int>[3, 4, 5];
  static const allowedMaxSummonedBeingsPerGame = <int>[3, 4, 5];
  static const allowedBattleTrayCoinLimit = <int>[5, 8, 12];

  bool get valid =>
      allowedInitialEnergy.contains(initialEnergy) &&
      allowedEnergyGainPerRound.contains(energyGainPerRound) &&
      allowedMaxMoveOrAttackPerBeing.contains(maxMoveOrAttackPerBeing) &&
      allowedMaxActionsPerTurn.contains(maxActionsPerTurn) &&
      allowedMaxSummonedBeingsPerGame.contains(maxSummonedBeingsPerGame) &&
      allowedBattleTrayCoinLimit.contains(battleTrayCoinLimit);

  LocalDulaMatchRules copyWith({
    int? initialEnergy,
    int? energyGainPerRound,
    int? maxMoveOrAttackPerBeing,
    int? maxActionsPerTurn,
    int? maxSummonedBeingsPerGame,
    int? battleTrayCoinLimit,
  }) {
    return LocalDulaMatchRules(
      initialEnergy: initialEnergy ?? this.initialEnergy,
      energyGainPerRound: energyGainPerRound ?? this.energyGainPerRound,
      maxMoveOrAttackPerBeing:
          maxMoveOrAttackPerBeing ?? this.maxMoveOrAttackPerBeing,
      maxActionsPerTurn: maxActionsPerTurn ?? this.maxActionsPerTurn,
      maxSummonedBeingsPerGame:
          maxSummonedBeingsPerGame ?? this.maxSummonedBeingsPerGame,
      battleTrayCoinLimit: battleTrayCoinLimit ?? this.battleTrayCoinLimit,
    );
  }

  Map<String, int> toJson() => <String, int>{
        'initialEnergy': initialEnergy,
        'energyGainPerRound': energyGainPerRound,
        'maxMoveOrAttackPerBeing': maxMoveOrAttackPerBeing,
        'maxActionsPerTurn': maxActionsPerTurn,
        'maxSummonedBeingsPerGame': maxSummonedBeingsPerGame,
        'battleTrayCoinLimit': battleTrayCoinLimit,
      };

  /// Parses only a complete, approved rules contract.
  ///
  /// Returns null for missing, malformed, or out-of-range values so network
  /// code can reject an incompatible room instead of silently changing rules.
  static LocalDulaMatchRules? tryFromJson(Map<dynamic, dynamic> json) {
    int? read(String key, List<int> allowed) {
      final raw = json[key];
      final value = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
      if (value == null || !allowed.contains(value)) return null;
      return value;
    }

    final initialEnergy = read('initialEnergy', allowedInitialEnergy);
    final energyGainPerRound =
        read('energyGainPerRound', allowedEnergyGainPerRound);
    final maxMoveOrAttackPerBeing =
        read('maxMoveOrAttackPerBeing', allowedMaxMoveOrAttackPerBeing);
    final maxActionsPerTurn =
        read('maxActionsPerTurn', allowedMaxActionsPerTurn);
    final maxSummonedBeingsPerGame = read(
      'maxSummonedBeingsPerGame',
      allowedMaxSummonedBeingsPerGame,
    );
    final battleTrayCoinLimit =
        read('battleTrayCoinLimit', allowedBattleTrayCoinLimit);

    if (initialEnergy == null ||
        energyGainPerRound == null ||
        maxMoveOrAttackPerBeing == null ||
        maxActionsPerTurn == null ||
        maxSummonedBeingsPerGame == null ||
        battleTrayCoinLimit == null) {
      return null;
    }

    return LocalDulaMatchRules(
      initialEnergy: initialEnergy,
      energyGainPerRound: energyGainPerRound,
      maxMoveOrAttackPerBeing: maxMoveOrAttackPerBeing,
      maxActionsPerTurn: maxActionsPerTurn,
      maxSummonedBeingsPerGame: maxSummonedBeingsPerGame,
      battleTrayCoinLimit: battleTrayCoinLimit,
    );
  }

  /// Stable signature for room advertisements, readiness checks, reconnects,
  /// and future snapshot integrity checks.
  String get fingerprint => base64Url.encode(
        utf8.encode(jsonEncode(toJson())),
      );

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is LocalDulaMatchRules &&
          initialEnergy == other.initialEnergy &&
          energyGainPerRound == other.energyGainPerRound &&
          maxMoveOrAttackPerBeing == other.maxMoveOrAttackPerBeing &&
          maxActionsPerTurn == other.maxActionsPerTurn &&
          maxSummonedBeingsPerGame == other.maxSummonedBeingsPerGame &&
          battleTrayCoinLimit == other.battleTrayCoinLimit;

  @override
  int get hashCode => Object.hash(
        initialEnergy,
        energyGainPerRound,
        maxMoveOrAttackPerBeing,
        maxActionsPerTurn,
        maxSummonedBeingsPerGame,
        battleTrayCoinLimit,
      );
}

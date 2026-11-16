import 'dart:async';
import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';


class DevTrayRules {
  const DevTrayRules({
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

  static const defaults = DevTrayRules(
    initialEnergy: 3,
    energyGainPerRound: 1,
    maxMoveOrAttackPerBeing: 2,
    maxActionsPerTurn: 3,
    maxSummonedBeingsPerGame: 3,
    battleTrayCoinLimit: 12,
  );

  static const allowedInitialEnergy = <int>[3, 4, 5];
  static const allowedEnergyGainPerRound = <int>[1, 2];
  static const allowedMaxMoveOrAttackPerBeing = <int>[2, 3];
  static const allowedMaxActionsPerTurn = <int>[3, 4, 5];
  static const allowedMaxSummonedBeingsPerGame = <int>[3, 4, 5];
  static const allowedBattleTrayCoinLimit = <int>[5, 8, 12];

  DevTrayRules copyWith({
    int? initialEnergy,
    int? energyGainPerRound,
    int? maxMoveOrAttackPerBeing,
    int? maxActionsPerTurn,
    int? maxSummonedBeingsPerGame,
    int? battleTrayCoinLimit,
  }) {
    return DevTrayRules(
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

  bool get valid =>
      allowedInitialEnergy.contains(initialEnergy) &&
      allowedEnergyGainPerRound.contains(energyGainPerRound) &&
      allowedMaxMoveOrAttackPerBeing.contains(maxMoveOrAttackPerBeing) &&
      allowedMaxActionsPerTurn.contains(maxActionsPerTurn) &&
      allowedMaxSummonedBeingsPerGame.contains(maxSummonedBeingsPerGame) &&
      allowedBattleTrayCoinLimit.contains(battleTrayCoinLimit);
}

/// Development-only in-memory settings store.
///
/// This intentionally does not alter the production AppState or production
/// Dula rules. Dev/Test Tray launch code reads this snapshot explicitly.
class DevTrayRulesStore {
  DevTrayRulesStore._();

  static const String persistenceKey =
      'pisonet.dev_tray.rules.v1';
  static bool _restored = false;

  static DevTrayRules _current = DevTrayRules.defaults;
  static DevTrayRules get current => _current;

  static Future<void> restorePersisted() async {
    if (_restored) return;

    try {
      final preferences = await SharedPreferences.getInstance();
      final raw = preferences.getString(persistenceKey);
      if (raw != null && raw.isNotEmpty) {
        final decoded = jsonDecode(raw);
        if (decoded is Map) {
          final candidate = DevTrayRules(
            initialEnergy:
                _readAllowed(decoded, 'initialEnergy', DevTrayRules.allowedInitialEnergy) ??
                    DevTrayRules.defaults.initialEnergy,
            energyGainPerRound:
                _readAllowed(decoded, 'energyGainPerRound', DevTrayRules.allowedEnergyGainPerRound) ??
                    DevTrayRules.defaults.energyGainPerRound,
            maxMoveOrAttackPerBeing:
                _readAllowed(
                      decoded,
                      'maxMoveOrAttackPerBeing',
                      DevTrayRules.allowedMaxMoveOrAttackPerBeing,
                    ) ??
                    DevTrayRules.defaults.maxMoveOrAttackPerBeing,
            maxActionsPerTurn:
                _readAllowed(decoded, 'maxActionsPerTurn', DevTrayRules.allowedMaxActionsPerTurn) ??
                    DevTrayRules.defaults.maxActionsPerTurn,
            maxSummonedBeingsPerGame:
                _readAllowed(
                      decoded,
                      'maxSummonedBeingsPerGame',
                      DevTrayRules.allowedMaxSummonedBeingsPerGame,
                    ) ??
                    DevTrayRules.defaults.maxSummonedBeingsPerGame,
            battleTrayCoinLimit:
                _readAllowed(
                      decoded,
                      'battleTrayCoinLimit',
                      DevTrayRules.allowedBattleTrayCoinLimit,
                    ) ??
                    DevTrayRules.defaults.battleTrayCoinLimit,
          );
          if (candidate.valid) {
            _current = candidate;
          }
        }
      }
    } catch (_) {
      // Dev persistence must never block the test workflow.
    }

    _restored = true;
    await _persistCurrent();
  }

  static int? _readAllowed(
    Map<dynamic, dynamic> source,
    String key,
    List<int> allowed,
  ) {
    final raw = source[key];
    final parsed = raw is int ? raw : int.tryParse(raw?.toString() ?? '');
    if (parsed == null || !allowed.contains(parsed)) return null;
    return parsed;
  }

  static Future<void> _persistCurrent() async {
    try {
      final preferences = await SharedPreferences.getInstance();
      await preferences.setString(
        persistenceKey,
        jsonEncode(<String, int>{
          'initialEnergy': _current.initialEnergy,
          'energyGainPerRound': _current.energyGainPerRound,
          'maxMoveOrAttackPerBeing': _current.maxMoveOrAttackPerBeing,
          'maxActionsPerTurn': _current.maxActionsPerTurn,
          'maxSummonedBeingsPerGame': _current.maxSummonedBeingsPerGame,
          'battleTrayCoinLimit': _current.battleTrayCoinLimit,
        }),
      );
    } catch (_) {
      // Persistence failure must not block Dev testing.
    }
  }

  static void _persistSoon() {
    if (!_restored) return;
    unawaited(_persistCurrent());
  }

  static void clearRuntimeCacheForTest() {
    _restored = false;
    _current = DevTrayRules.defaults;
  }

  static void save(DevTrayRules next) {
    if (!next.valid) {
      throw ArgumentError('Invalid Dev Tray rules');
    }
    _current = next;
    _persistSoon();
  }

  static void reset() {
    _current = DevTrayRules.defaults;
    _persistSoon();
  }
}

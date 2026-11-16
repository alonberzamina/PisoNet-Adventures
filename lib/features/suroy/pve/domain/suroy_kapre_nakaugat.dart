import 'suroy_book1_hex_affinity_registry.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';

class SuroyKapreNakaugatRoundResult {
  const SuroyKapreNakaugatRoundResult({
    required this.partyState,
    this.healingByBeingId = const <String, int>{},
  });

  final SuroyPlayerPartyState partyState;
  final Map<String, int> healingByBeingId;

  int get totalHealing =>
      healingByBeingId.values.fold<int>(0, (sum, value) => sum + value);
}

class SuroyKapreNakaugat {
  const SuroyKapreNakaugat({
    this.partyRuntime = const SuroyPlayerPartyRuntime(),
  });

  static const int healPerNewRound = 8;

  final SuroyPlayerPartyRuntime partyRuntime;

  bool isActive({
    required SuroyPlayerBeing being,
    required String mapId,
  }) =>
      being.isActive &&
      being.kind == SuroyPlayerBeingKind.kapre &&
      SuroyBook1HexAffinityRegistry.hasForest(
        mapId: mapId,
        hex: being.hex,
      );

  bool isForcedMovementImmune({
    required SuroyPlayerBeing being,
    required String mapId,
  }) =>
      isActive(being: being, mapId: mapId);

  bool canBeForcedMoved({
    required SuroyPlayerBeing being,
    required String mapId,
  }) =>
      !isForcedMovementImmune(being: being, mapId: mapId);

  SuroyKapreNakaugatRoundResult applyNewRound({
    required SuroyPlayerPartyState partyState,
    required String mapId,
    int healPerRound = healPerNewRound,
  }) {
    var next = partyState;
    final healing = <String, int>{};

    final kapres = partyState.activeBeings
        .where((being) => being.kind == SuroyPlayerBeingKind.kapre)
        .toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    for (final kapre in kapres) {
      if (!isActive(being: kapre, mapId: mapId)) continue;

      final before = next.beings[kapre.runtimeId]?.hp ?? kapre.hp;
      next = partyRuntime.heal(
        state: next,
        runtimeId: kapre.runtimeId,
        amount: healPerRound < 0 ? 0 : healPerRound,
      );
      final after = next.beings[kapre.runtimeId]?.hp ?? before;
      final restored = after - before;
      if (restored > 0) {
        healing[kapre.runtimeId] = restored;
      }
    }

    return SuroyKapreNakaugatRoundResult(
      partyState: next,
      healingByBeingId: Map<String, int>.unmodifiable(healing),
    );
  }
}

import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'suroy_kapre_nakaugat.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';

/// Book 1 endgame-only healing aura centered on the active allied Kapre.
///
/// No zone state is stored. The footprint is derived from Kapre's current
/// gameplay hex every new round, so moving Kapre immediately changes which
/// allied Beings are eligible on the next healing trigger.
class SuroyBook1EndgameKapreHealingRuntime {
  const SuroyBook1EndgameKapreHealingRuntime({
    this.partyRuntime = const SuroyPlayerPartyRuntime(),
  });

  static const int healPerNewRound = 30;

  final SuroyPlayerPartyRuntime partyRuntime;

  SuroyKapreNakaugatRoundResult applyNewRound({
    required SuroyPlayerPartyState partyState,
    int healPerRound = healPerNewRound,
  }) {
    final activeKapres = partyState.activeBeings
        .where((being) => being.kind == SuroyPlayerBeingKind.kapre)
        .toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    if (activeKapres.isEmpty || healPerRound <= 0) {
      return SuroyKapreNakaugatRoundResult(partyState: partyState);
    }

    const siegeContract = SuroyBook1EndgameSiegeContract();
    final healingHexes = <int>{
      for (final kapre in activeKapres)
        ...siegeContract.healingAffinityHexes(
          kapreAnchorHex: kapre.hex,
          adjacentHexes: SuroyHexRules.adjacentHexes(kapre.hex),
        ),
    };

    var next = partyState;
    final healing = <String, int>{};
    final eligibleBeings = partyState.activeBeings.toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    for (final being in eligibleBeings) {
      if (!healingHexes.contains(being.hex)) continue;

      final before = next.beings[being.runtimeId]?.hp ?? being.hp;
      next = partyRuntime.heal(
        state: next,
        runtimeId: being.runtimeId,
        amount: healPerRound,
      );
      final after = next.beings[being.runtimeId]?.hp ?? before;
      final restored = after - before;
      if (restored > 0) healing[being.runtimeId] = restored;
    }

    return SuroyKapreNakaugatRoundResult(
      partyState: next,
      healingByBeingId: Map<String, int>.unmodifiable(healing),
    );
  }
}

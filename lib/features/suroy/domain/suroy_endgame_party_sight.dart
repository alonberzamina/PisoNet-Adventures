import '../court/domain/suroy_court_3x10_foundation.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../pve/domain/suroy_dula_gameplay_parity.dart';
import 'suroy_fog_of_war.dart';

/// The existing Story Court sight calculation, shared with encounter placement.
/// Discovery history does not make a currently unseen enemy visible.
class SuroyEndgamePartySight {
  const SuroyEndgamePartySight();

  static Map<int, Set<int>> get adjacency => <int, Set<int>>{
    for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
      hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
  };

  Set<int> visibleNow({required SuroyPlayerPartyState party,
      required int fallbackHex, Map<int, Set<int>>? adjacency}) {
    final graph = adjacency ?? SuroyEndgamePartySight.adjacency;
    Set<int> sight(int origin, int radius) => const SuroyHexVisibilityService()
        .visibleWithin(originHex: origin, radius: radius, adjacency: graph);
    return <int>{
      ...sight(fallbackHex, 1),
      for (final being in party.activeBeings)
        if (being.kind != SuroyPlayerBeingKind.kapre)
          ...const SuroyHexVisibilityService().visibleWithin(
            originHex: being.hex,
            radius: SuroyDulaGameplayParity.moveAllowance(being),
            adjacency: graph),
    };
  }
}

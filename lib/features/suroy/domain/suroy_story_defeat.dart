import 'suroy_book1_endgame_phase.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';

/// Combat losses only. Kapre's ambush and Tribute remain authored events.
class SuroyStoryDefeat {
  const SuroyStoryDefeat();

  static const companions = <SuroyPlayerBeingKind>{
    SuroyPlayerBeingKind.aswang,
    SuroyPlayerBeingKind.duwende,
    SuroyPlayerBeingKind.tikbalang,
  };
  static const combatPhases = <SuroyBook1EndgamePhase>{
    SuroyBook1EndgamePhase.ch16DavaoArrival,
    SuroyBook1EndgamePhase.ch16DavaoHoldGround,
    SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss,
    SuroyBook1EndgamePhase.ch16BiringanArrival,
    SuroyBook1EndgamePhase.ch16BiringanHoldGround,
    SuroyBook1EndgamePhase.ch16BiringanManananggalBoss,
    SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
    SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
  };

  SuroyPlayerBeingKind? defeatedCompanion({
    required bool storyMode,
    required SuroyBook1EndgamePhase? phase,
    required SuroyPlayerPartyState party,
  }) {
    if (!storyMode || !combatPhases.contains(phase)) return null;
    for (final being in party.beings.values) {
      if (companions.contains(being.kind) && (!being.isActive || being.hp <= 0)) {
        return being.kind;
      }
    }
    return null;
  }

  bool hasLivingTrio(SuroyPlayerPartyState party) => companions.every((kind) =>
      party.beings.values.any((b) => b.kind == kind && b.isActive && b.hp > 0));
}

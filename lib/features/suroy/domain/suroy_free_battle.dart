import 'suroy_book1_endgame_phase.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import '../pve/domain/suroy_player_party_runtime.dart';

enum SuroyFreeBattle { davao, biringan, siquijor }
enum SuroyFreeBattleOutcome { active, victory, defeat }

extension SuroyFreeBattleDefinition on SuroyFreeBattle {
  String get mapId => name;
  String get title => switch (this) {
    SuroyFreeBattle.davao => 'DAVAO',
    SuroyFreeBattle.biringan => 'BIRINGAN',
    SuroyFreeBattle.siquijor => 'SIQUIJOR',
  };
  String get bossName => switch (this) {
    SuroyFreeBattle.davao => 'TIYANAK',
    SuroyFreeBattle.biringan => 'MANANANGGAL',
    SuroyFreeBattle.siquijor => 'SIRENA',
  };
  String get bossId => 'book1_boss_${bossName.toLowerCase()}';
  SuroyBook1EndgamePhase get openingPhase => switch (this) {
    SuroyFreeBattle.davao => SuroyBook1EndgamePhase.ch16DavaoArrival,
    SuroyFreeBattle.biringan => SuroyBook1EndgamePhase.ch16BiringanArrival,
    SuroyFreeBattle.siquijor => SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
  };

  SuroyFreeBattleOutcome outcome({required SuroyPveRuntimeState pve,
      required SuroyPlayerPartyState party}) {
    // A simultaneous wipe is a defeat; victory cannot revive an ended party.
    if (party.activeBeings.isEmpty) return SuroyFreeBattleOutcome.defeat;
    final boss = pve.book1Bosses[bossId];
    if (boss != null && boss.isDefeated && pve.activeBook1Bosses.isEmpty &&
        pve.activeEnemies.isEmpty) return SuroyFreeBattleOutcome.victory;
    return SuroyFreeBattleOutcome.active;
  }
}

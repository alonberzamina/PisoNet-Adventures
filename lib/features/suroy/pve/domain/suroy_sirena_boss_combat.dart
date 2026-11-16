import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'suroy_book1_boss_combatant.dart';
import 'suroy_duwende_skill_state.dart';
import 'suroy_encounter_difficulty.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_status_state.dart';
import 'suroy_sirena_boss_pattern.dart';
import 'suroy_sirena_skill_contract.dart';
import 'suroy_sirena_skill_runtime.dart';

/// Boss-only damage tuning; the revision-1 warning/save format remains valid.
abstract final class SuroySirenaBossProfile {
  static const revision = 1;
  static const maxHp = 170;
  static const buntotHampasDamage = 56;
  static final balance = SuroySirenaBossBalance(surgeDamage: 50,
    normalAreaSize: 3, enragedAreaSize: 1, recoveryRounds: 2,
    majorSkillCooldownRounds: 3);
  static final difficulties = SuroySirenaBossDifficultyProfiles(balance);
}

enum SuroySirenaBossAction { none, song, surge, buntotHampas, waterTravel }

class SuroySirenaBossStep {
  const SuroySirenaBossStep({required this.action, required this.boss,
    required this.pattern, required this.party, required this.shields,
    this.damage = const {}, this.travelPath = const []});
  final SuroySirenaBossAction action;
  final SuroyBook1BossCombatant boss;
  final SuroySirenaBossPattern pattern;
  final SuroyPlayerPartyState party;
  final SuroyDuwendeSkillState shields;
  final Map<String, int> damage;
  final List<int> travelPath;
  // The existing shared hostile queue owns budget consumption, never this type.
  int get actionCost => action == SuroySirenaBossAction.none ? 0 : 1;
}

/// A single boss action adapter, with no turn loop, repository or Court caller.
/// Caller supplies current access, water terrain, target eligibility and physical
/// blockers. Never pass targetable bodies as the complete occupancy collection.
class SuroySirenaBossCombat {
  const SuroySirenaBossCombat();

  SuroySirenaBossStep resolve({required SuroyBook1BossCombatant boss,
      required SuroySirenaBossPattern pattern,
      required SuroyPlayerPartyState party,
      required SuroyDuwendeSkillState shields,
      required SuroyPveStatusState statuses,
      required Set<int> accessibleHexes, required Set<int> waterHexes,
      required Set<int> otherOccupiedHexes,
      required Set<String> targetableBeingIds,
      required int round, required int completedPlayerTurns,
      required SuroyEncounterDifficulty difficulty}) {
    var current = pattern;
    SuroySirenaBossStep idle() => SuroySirenaBossStep(
      action: SuroySirenaBossAction.none, boss: boss, pattern: current,
      party: party, shields: shields);
    if (boss.boss != SuroyBook1EndgameBoss.sirena || !boss.isActive ||
        round < 0 || completedPlayerTurns < 0 || difficulty != pattern.difficulty ||
        !SuroyHexRules.isValidHex(boss.hex) ||
        !accessibleHexes.contains(boss.hex)) return idle();
    final balance = SuroySirenaBossProfile.difficulties.forDifficulty(difficulty);
    current = current.afterRound(round);
    final targets = party.activeBeings.where((b) => b.hp > 0 &&
        targetableBeingIds.contains(b.runtimeId)).toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));
    final attackBlocked = statuses.attackDisabled(boss.runtimeId);
    final legal = accessibleHexes.where(SuroyHexRules.isValidHex).toSet();

    SuroySirenaBossStep hit(SuroySirenaBossAction action,
        Iterable<String> ids, int amount, SuroySirenaBossPattern next) {
      var nextParty = party;
      var nextShields = shields;
      final damage = <String, int>{};
      for (final id in ids.toSet()) {
        final victim = nextParty.beings[id];
        if (victim == null || !victim.isActive || victim.hp <= 0) continue;
        final absorption = nextShields.absorbDamage(runtimeId: id, damage: amount);
        nextShields = absorption.state;
        nextParty = const SuroyPlayerPartyRuntime().applyDamage(
          state: nextParty, runtimeId: id, damage: absorption.damageAfterShield);
        damage[id] = victim.hp - nextParty.beings[id]!.hp;
      }
      return SuroySirenaBossStep(action: action, boss: boss, pattern: next,
        party: nextParty, shields: nextShields, damage: Map.unmodifiable(damage));
    }

    if (current.stage == SuroySirenaBossStage.surge) {
      if (attackBlocked || !current.canSurge(completedPlayerTurns)) return idle();
      final areas = current.areas;
      // Reject incompatible restored marks rather than replacing their targets.
      final normal = areas.length == 1 && areas.single.length == 3 &&
          _connected(areas.single);
      final enraged = areas.length == 2 && areas.every((a) => a.length == 1);
      if ((!normal && !enraged) ||
          areas.expand((a) => a).any((hex) => !legal.contains(hex))) return idle();
      final marked = areas.expand((a) => a).toSet();
      return hit(SuroySirenaBossAction.surge,
        targets.where((b) => b.occupiedHexes.any(marked.contains))
            .map((b) => b.runtimeId), balance.surgeDamage,
        current.afterSuccessfulSurge(completedPlayerTurns));
    }
    if (targets.isEmpty) return idle();
    if (current.stage == SuroySirenaBossStage.song) {
      if (attackBlocked) return idle();
      final marks = _markAreas(legal, targets.expand((b) => b.occupiedHexes).toSet(),
          boss.hp * 2 < boss.maxHp);
      if (marks.isEmpty) return idle();
      return SuroySirenaBossStep(action: SuroySirenaBossAction.song,
        boss: boss, party: party, shields: shields,
        pattern: current.warn(markedAreas: marks, legalHexes: legal,
          hp: boss.hp, maxHp: boss.maxHp, completedPlayerTurns: completedPlayerTurns,
          round: round, balance: balance));
    }

    final adjacent = targets.where((b) => b.occupiedHexes.any((hex) =>
      SuroyHexRules.distance(boss.hex, hex) == SuroySirenaSkillContract.buntotHampasRange)).toList()
      ..sort((a,b) { final hp = a.hp.compareTo(b.hp);
        return hp != 0 ? hp : a.runtimeId.compareTo(b.runtimeId); });
    if (!attackBlocked && adjacent.isNotEmpty) {
      return hit(SuroySirenaBossAction.buntotHampas, [adjacent.first.runtimeId],
        SuroySirenaBossProfile.buntotHampasDamage,
        current.stage == SuroySirenaBossStage.hunt
            ? current.afterHunt(round: round, balance: balance) : current);
    }
    if (statuses.movementDisabled(boss.runtimeId)) return idle();
    final blocked = <int>{...otherOccupiedHexes,
      for (final b in party.activeBeings) ...b.occupiedHexes};
    final adjacency = <int, Set<int>>{
      for (final hex in legal) hex: SuroyHexRules.adjacentHexes(hex).intersection(legal)};
    final targetHexes = targets.expand((b) => b.occupiedHexes).toSet();
    int distance(int hex) => targetHexes.map((t) => SuroyHexRules.distance(hex,t))
        .reduce((a,b) => a < b ? a : b);
    final destinations = legal.where((hex) => hex != boss.hex &&
      !blocked.contains(hex) && distance(hex) < distance(boss.hex)).toList()
      ..sort((a,b) { final d=distance(a).compareTo(distance(b));
        return d != 0 ? d : SuroyHexRules.displayNumber(a).compareTo(SuroyHexRules.displayNumber(b)); });
    for (final hex in destinations) {
      final travel = const SuroySirenaSkillRuntime().validateWaterTravel(
        originHex: boss.hex, destinationHex: hex, adjacency: adjacency,
        waterHexes: waterHexes.intersection(legal), blockedHexes: blocked);
      if (!travel.allowed) continue;
      return SuroySirenaBossStep(action: SuroySirenaBossAction.waterTravel,
        boss: boss.copyWith(hex: hex), pattern: current, party: party,
        shields: shields, travelPath: travel.path);
    }
    // A blocked hunt ends without spending an action; it cannot trap the cycle.
    if (current.stage == SuroySirenaBossStage.hunt) {
      current = current.afterHunt(round: round, balance: balance);
    }
    return idle();
  }

  static bool _connected(List<int> area) {
    if (area.isEmpty) return false;
    final reached = <int>{area.first};
    var changed = true;
    while (changed) {
      changed = false;
      for (final hex in area) {
        if (!reached.contains(hex) &&
            SuroyHexRules.adjacentHexes(hex).any(reached.contains)) {
          reached.add(hex); changed = true;
        }
      }
    }
    return reached.length == area.length;
  }

  static List<List<int>> _markAreas(Set<int> legal, Set<int> targets, bool enraged) {
    final hexes = legal.toList()..sort((a,b) =>
      SuroyHexRules.displayNumber(a).compareTo(SuroyHexRules.displayNumber(b)));
    if (enraged) {
      hexes.sort((a,b) { final hit=(targets.contains(b) ? 1 : 0)
          .compareTo(targets.contains(a) ? 1 : 0);
        return hit != 0 ? hit : SuroyHexRules.displayNumber(a).compareTo(SuroyHexRules.displayNumber(b)); });
      return hexes.length < 2 ? [] : [[hexes[0]], [hexes[1]]];
    }
    List<int> best = []; var score = -1;
    for (var a=0; a<hexes.length; a++) {
      for (var b=a+1; b<hexes.length; b++) {
        for (var c=b+1; c<hexes.length; c++) {
          final area = [hexes[a],hexes[b],hexes[c]];
          if (!_connected(area)) continue;
          final hits = area.where(targets.contains).length;
          if (hits > score) { best = area; score = hits; }
        }
      }
    }
    return best.isEmpty ? [] : [best];
  }
}

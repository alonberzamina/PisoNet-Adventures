import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/battle_state.dart';
import '../../../../core/models/being.dart';
import '../../../../core/models/being_attack.dart';
import '../../../../core/models/dula_player.dart';
import '../../../../data/prototype_beings.dart';
import '../../../../data/siquijor_data.dart';

class DulaEngine {
  static const int maxActionsPerPlayerPerRound = 3;
  static const int maxCharge = 5;
  static const int maxActiveBeingsPerPlayer = 3;
  static const int playerHeartDamageThreshold = 20;

  BattleState createPrototypeBattle({
    String playerAName = 'Maya',
    String playerBName = 'Diego',
  }) {
    return BattleState(
      location: siquijorCourt01,
      playerA: DulaPlayer(id: 'player_a', name: playerAName),
      playerB: DulaPlayer(id: 'player_b', name: playerBName),
      round: 1,
      isStarted: true,
    );
  }

  List<Being> prototypeLoadout() => List<Being>.unmodifiable(prototypeBeings);

  bool canSummon({
    required int charge,
    required Being being,
    required int activeCount,
    required bool alreadySummoned,
  }) {
    return !alreadySummoned &&
        charge >= being.chargeCost &&
        activeCount < maxActiveBeingsPerPlayer;
  }

  int forwardDeltaFor(String playerId) => playerId == 'player_a' ? 1 : -1;

  int backDeltaFor(String playerId) => -forwardDeltaFor(playerId);

  bool canMove({
    required BattleBeingInstance being,
    required int destinationZoneIndex,
  }) {
    return (destinationZoneIndex - being.zoneIndex).abs() == 1 &&
        destinationZoneIndex >= 0 &&
        destinationZoneIndex < siquijorCourt01.zones.length;
  }

  int zoneDistance(int zoneA, int zoneB) => (zoneA - zoneB).abs();

  bool canAttackBeing({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
    required BeingAttack attack,
  }) {
    if (attacker.ownerId == target.ownerId ||
        attacker.isDefeated ||
        target.isDefeated) {
      return false;
    }

    final distance = zoneDistance(attacker.zoneIndex, target.zoneIndex);
    return attack.canReachZoneDistance(distance);
  }

  bool canDirectlyReachPlayer({
    required BattleBeingInstance attacker,
    required String targetPlayerId,
    required BeingAttack attack,
  }) {
    if (attacker.ownerId == targetPlayerId || attacker.isDefeated) return false;

    final targetHomeZone = targetPlayerId == 'player_a' ? 0 : 4;
    final distance = zoneDistance(attacker.zoneIndex, targetHomeZone);

    // The Player physically occupies HOME.
    // HOME: any normal attack type may directly target the Player.
    if (distance == 0) {
      return true;
    }

    // Adjacent NEAR: ranged attacks may directly target the Player.
    // Range +2 does not extend direct Player sniping from CENTER.
    return distance == 1 && attack.range != AttackRange.melee;
  }

  bool playerLosesHeartFromDamage(int finalDamage) =>
      finalDamage >= playerHeartDamageThreshold;

  int damageAfterAttack({
    required int currentHp,
    required BeingAttack attack,
  }) {
    final result = currentHp - attack.damage;
    return result < 0 ? 0 : result;
  }

  Set<int> affectedZones({
    required int targetedZone,
    required AreaPattern area,
  }) {
    switch (area) {
      case AreaPattern.single:
      case AreaPattern.zone:
        return {targetedZone};
      case AreaPattern.zoneAndAdjacent:
        return {
          if (targetedZone - 1 >= 0) targetedZone - 1,
          targetedZone,
          if (targetedZone + 1 < siquijorCourt01.zones.length)
            targetedZone + 1,
        };
    }
  }

  int regenerateCharge(int currentCharge) {
    final next = currentCharge + 1;
    return next > maxCharge ? maxCharge : next;
  }
}

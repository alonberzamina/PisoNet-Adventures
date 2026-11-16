import '../../../../core/models/battle_being_instance.dart';
import '../domain/dula_match_controller.dart';

enum DulaAiOpponent { maya, diego }

enum DulaAiDifficulty { baguhan, sanay, bihasa, dalubhasa }

class DulaAiBeingView {
  const DulaAiBeingView({
    required this.instanceId,
    required this.ownerId,
    required this.beingId,
    required this.zoneIndex,
    required this.hp,
    required this.maxHp,
    this.globalHex,
  });

  factory DulaAiBeingView.fromBattleBeing(BattleBeingInstance being,{int? globalHex}) =>
      DulaAiBeingView(
        instanceId: being.instanceId,
        ownerId: being.ownerId,
        beingId: being.being.id,
        zoneIndex: being.zoneIndex,
        hp: being.hp,
        maxHp: being.maxHp,
        globalHex:globalHex,
      );

  final String instanceId;
  final String ownerId;
  final String beingId;
  final int zoneIndex;
  final int hp;
  final int maxHp;
  final int? globalHex;
}

class DulaAiTrapView {
  const DulaAiTrapView({
    required this.instanceId,
    required this.ownerId,
    required this.trapId,
    required this.zoneIndex,
    required this.globalHex,
    required this.disabled,
  });

  final String instanceId;
  final String ownerId;
  final String trapId;
  final int zoneIndex;
  final int? globalHex;
  final bool disabled;
}

/// Information an ordinary opponent is permitted to know. Hidden enemy Traps
/// are omitted unless their instance id has already been revealed by gameplay.
class DulaAiStateView {
  const DulaAiStateView({
    required this.viewerPlayerId,
    this.courtId = 'siquijor_hex_15',
    required this.currentPlayerId,
    required this.round,
    required this.turnSequence,
    required this.currentActionsRemaining,
    required this.playerAAln,
    required this.playerBAln,
    required this.playerAHearts,
    required this.playerBHearts,
    required this.matchOver,
    required this.winnerPlayerId,
    required this.beings,
    required this.visibleTraps,
    required this.pendingManualTrap,
    required this.pendingReactiveTrap,
    required this.activeTiyanakCryZone,
    required this.viewerAln,
    required this.remainingBeingCopies,
  });

  factory DulaAiStateView.fromMatch({
    required DulaMatchController match,
    required String viewerPlayerId,
    Set<String> revealedEnemyTrapInstanceIds = const <String>{},
  }) {
    final traps = match.deployedTraps.where((trap) =>
        trap.ownerId == viewerPlayerId ||
        revealedEnemyTrapInstanceIds.contains(trap.instanceId));
    return DulaAiStateView(
      viewerPlayerId: viewerPlayerId,
      courtId: match.courtDefinition.id,
      currentPlayerId: match.currentPlayerId,
      round: match.round,
      turnSequence: match.turnSequence,
      currentActionsRemaining: match.currentActionsRemaining,
      playerAAln: match.allanEnergyFor('player_a'),
      playerBAln: match.allanEnergyFor('player_b'),
      playerAHearts: match.lifeFor('player_a'),
      playerBHearts: match.lifeFor('player_b'),
      matchOver: match.matchOver,
      winnerPlayerId: match.winnerPlayerId,
      beings: List<DulaAiBeingView>.unmodifiable(match.activeBeings
          .where((being) => !being.isDefeated)
          .map((being)=>DulaAiBeingView.fromBattleBeing(
            being,globalHex:match.exactHexByBeingInstance[being.instanceId],
          ))),
      visibleTraps: List<DulaAiTrapView>.unmodifiable(traps.map((trap) =>
          DulaAiTrapView(
            instanceId: trap.instanceId,
            ownerId: trap.ownerId,
            trapId: trap.trap.id,
            zoneIndex: trap.zoneIndex,
            globalHex: trap.globalHex,
            disabled: match.isTrapDisabled(trap.instanceId),
          ))),
      pendingManualTrap: match.hasPendingManualDeployedTrap,
      pendingReactiveTrap: match.hasPendingReactiveInterception,
      activeTiyanakCryZone:
          match.tiyanakCryTurnByPlayer[viewerPlayerId]==match.turnSequence
              ?match.tiyanakCryZoneByPlayer[viewerPlayerId]
              :null,
      viewerAln:match.allanEnergyFor(viewerPlayerId),
      remainingBeingCopies:<String,int>{
        for(final being in match.loadout)
          being.id:match.beingCopiesRemaining(viewerPlayerId,being.id),
      },
    );
  }

  final String viewerPlayerId;
  final String courtId;
  final String currentPlayerId;
  final int round;
  final int turnSequence;
  final int currentActionsRemaining;
  final int playerAAln;
  final int playerBAln;
  final int playerAHearts;
  final int playerBHearts;
  final bool matchOver;
  final String? winnerPlayerId;
  final List<DulaAiBeingView> beings;
  final List<DulaAiTrapView> visibleTraps;
  final bool pendingManualTrap;
  final bool pendingReactiveTrap;
  final int? activeTiyanakCryZone;
  final int viewerAln;
  final Map<String,int> remainingBeingCopies;
}

/// Small platform-independent generator with a stable sequence for fixed seeds.
class DulaAiRandom {
  DulaAiRandom(int seed) : _state = seed & 0x7fffffff;

  int _state;

  int nextInt(int upperBound) {
    if (upperBound <= 0) {
      throw ArgumentError.value(upperBound, 'upperBound', 'Must be positive.');
    }
    _state = (1103515245 * _state + 12345) & 0x7fffffff;
    return _state % upperBound;
  }
}

import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/being_attack.dart';
import '../../../../data/prototype_combat_profiles.dart';
import '../domain/dula_match_controller.dart';
import '../domain/hex_engagement_rules.dart';
import 'dula_ai_action.dart';
import 'dula_legal_action_enumerator.dart';

class DulaAiExecutionResult {
  const DulaAiExecutionResult({
    required this.ok,
    required this.message,
    required this.action,
    required this.previousPlayerId,
    required this.previousRound,
    this.stale = false,
    this.spawnedInstanceId,
    this.movedInstanceId,
    this.destinationHex,
    this.defeatedInstanceIds = const <String>{},
    this.damageByInstanceId = const <String, int>{},
    this.healingByInstanceId = const <String, int>{},
    this.heartLossPlayerIds = const <String>{},
  });

  final bool ok;
  final bool stale;
  final String message;
  final DulaAiAction action;
  final String previousPlayerId;
  final int previousRound;
  final String? spawnedInstanceId;
  final String? movedInstanceId;
  final int? destinationHex;
  final Set<String> defeatedInstanceIds;
  final Map<String, int> damageByInstanceId;
  final Map<String, int> healingByInstanceId;
  final Set<String> heartLossPlayerIds;
}

/// Executes AI-M3 core commands through the same public match-controller API
/// used by human Court interaction. Every command is freshly re-enumerated
/// immediately before mutation to reject stale or forged decisions.
class DulaAiActionExecutor {
  const DulaAiActionExecutor({
    this.enumerator = const DulaLegalActionEnumerator(),
  });

  final DulaLegalActionEnumerator enumerator;

  DulaAiExecutionResult execute({
    required DulaMatchController match,
    required String aiPlayerId,
    required int expectedTurnSequence,
    required DulaAiAction action,
    required Map<String, int> beingHexByInstance,
  }) {
    final previousPlayer = match.currentPlayerId;
    final previousRound = match.round;
    DulaAiExecutionResult rejected(String message, {bool stale = false}) =>
        DulaAiExecutionResult(
          ok: false,
          stale: stale,
          message: message,
          action: action,
          previousPlayerId: previousPlayer,
          previousRound: previousRound,
        );

    final ownsPendingDecision =
        (match.hasPendingReactiveInterception &&
            match.pendingDirectAttackTargetPlayerId == aiPlayerId) ||
        (match.hasPendingManualDeployedTrap &&
            match.pendingDeployedTrap?.ownerId == aiPlayerId);
    if (match.matchOver ||
        (!ownsPendingDecision && match.currentPlayerId != aiPlayerId) ||
        match.turnSequence != expectedTurnSequence) {
      return rejected('AI decision is stale.', stale: true);
    }

    final legal = enumerator.enumerate(
      match: match,
      playerId: aiPlayerId,
      occupiedHexes: beingHexByInstance.values.toSet(),
      courtHexes: List<int>.generate(30, (index) => index),
      beingHexByInstance:beingHexByInstance,
    );
    if (!legal.contains(action)) {
      return rejected('AI action is no longer legal.', stale: true);
    }

    final beforeAlive = <String>{
      for (final being in match.activeBeings)
        if (!being.isDefeated) being.instanceId,
    };
    final beforeHp = <String, int>{
      for (final being in match.activeBeings) being.instanceId: being.hp,
    };
    final beforeHearts = <String, int>{
      'player_a': match.lifeFor('player_a'),
      'player_b': match.lifeFor('player_b'),
    };
    String? spawnedId;
    String? movedId;
    int? destinationHex;
    late M3ActionResult result;

    switch (action.kind) {
      case DulaAiActionKind.summon:
        final being = match.loadout.firstWhere((item) => item.id == action.beingId);
        if(match.selectedCoinBeingId!=being.id){
          match.selectCoin(being);
        }
        // Protected legacy source contract: match.summonSelectedCoin()
        result = match.summonSelectedCoin(destinationHex:action.globalHex);
        if (result.ok) {
          final spawnedBeings = match.activeBeings
              .where((item) => !beforeAlive.contains(item.instanceId))
              .toList(growable: false);

          BattleBeingInstance? primarySpawn;
          for (final spawned in spawnedBeings) {
            if (!match.isManananggalLowerBody(spawned.instanceId)) {
              primarySpawn = spawned;
              break;
            }
          }
          primarySpawn ??=
              spawnedBeings.isEmpty ? null : spawnedBeings.first;

          spawnedId = primarySpawn?.instanceId;
          destinationHex = action.globalHex;

          // A Being coin can create more than one Court figure. Manananggal
          // creates linked Upper + Lower bodies, so publish every authoritative
          // exact-hex position instead of collapsing the summon to lastWhere().
          for (final spawned in spawnedBeings) {
            final authoritativeHex =
                match.exactHexByBeingInstance[spawned.instanceId] ??
                    destinationHex;
            if (authoritativeHex != null) {
              beingHexByInstance[spawned.instanceId] = authoritativeHex;
            }
          }
        }
        break;
      case DulaAiActionKind.move:
        final actor = _being(match, action.actorInstanceId!);
        _selectActor(match,actor);
        final destination = action.destinationZone!;
        final delta = destination - actor.zoneIndex;
        final forwardDelta = match.engine.forwardDeltaFor(aiPlayerId);
        final special = match.canSelectedBeingUseSpecialZoneMove(destination);
        if(match.courtDefinition.usesHexEngagement){
          final origin=beingHexByInstance[actor.instanceId];
          final target=action.globalHex;
          final exactSpecial=origin!=null && target!=null &&
              (actor.being.id=='tiyanak' || match.hasActiveTiyanakCry(aiPlayerId));
          result=origin==null || target==null
              ?const M3ActionResult(M3ActionResultType.illegal,'Exact-hex movement requires a destination.')
              :match.moveSelectedToExactHexZone(
                  destinationZone:destination,
                  steps:HexEngagementRules.distance(origin,target),
                  usesTiyanakMobility:exactSpecial,
                  destinationHex:target,
                );
        } else {
          result = special
              ? match.moveSelectedToZone(destination)
              : delta.sign == forwardDelta.sign
                  ? match.moveForward(delta.abs())
                  : match.moveBack(delta.abs());
        }
        if (result.ok) {
          movedId = actor.instanceId;
          destinationHex = action.globalHex!;
          beingHexByInstance[actor.instanceId] = destinationHex;
          final moved = _being(match, actor.instanceId);
          match.exactHexEntryTriggersTrap(
            moved,
            destinationHex,
            triggerRound: previousRound,
          );
        }
        break;
      case DulaAiActionKind.attackBeing:
        final actor = _being(match, action.actorInstanceId!);
        final target = _being(match, action.targetInstanceId!);
        final targetHexBefore = beingHexByInstance[target.instanceId];
        _selectActor(match,actor);
        final attack=_attack(actor, action.attackId!);
        match.selectAttack(attack);
        match.selectBattleBeing(target);
        var exactHexRangeValidated=false;
        if(match.courtDefinition.usesHexEngagement){
          final attackerHex=beingHexByInstance[actor.instanceId];
          final targetHex=beingHexByInstance[target.instanceId];
          if(attackerHex==null || targetHex==null || !HexEngagementRules.canAttack(
            attackerHex:attackerHex,targetHex:targetHex,attack:attack,
          )){
            return rejected('AI attack target is outside exact-hex range.',stale:true);
          }
          exactHexRangeValidated=true;
        }
        result = match.attackSelectedTarget(exactHexRangeValidated:exactHexRangeValidated);
        if (result.ok &&
            (attack.id == 'sirena_luring_song' ||
                attack.id == 'tikbalang_wild_kick')) {
          final forcedMoveHex =
              match.exactHexByBeingInstance[target.instanceId];
          if (forcedMoveHex != null && forcedMoveHex != targetHexBefore) {
            movedId = target.instanceId;
            destinationHex = forcedMoveHex;
            beingHexByInstance[target.instanceId] = forcedMoveHex;
          }
        }
        break;
      case DulaAiActionKind.attackZone:
        final actor = _being(match, action.actorInstanceId!);
        _selectActor(match,actor);
        match.selectAttack(_attack(actor, action.attackId!));
        if(action.attackId=='tiyanak_cry'){
          result=match.activateTiyanakCry();
        }else if(action.attackId=='duwende_tabi_tabi_po'){
          result=match.activateTabiTabiPo();
        }else if(action.attackId=='aswang_balat_kayo'){
          result=match.activateBalatKayo();
        }else{
          if(match.courtDefinition.usesHexEngagement && action.globalHex!=null){
            match.selectTargetHex(action.globalHex!);
          }else{
            match.selectTargetZone(action.targetZone!);
          }
          result = match.resolveSelectedAoe(
            attackerGlobalHex:beingHexByInstance[actor.instanceId],
          );
        }
        break;
      case DulaAiActionKind.attackPlayer:
        final actor = _being(match, action.actorInstanceId!);
        final attack = _attack(actor, action.attackId!);
        _selectActor(match,actor);
        match.selectAttack(attack);
        final attackerHex=beingHexByInstance[actor.instanceId];
        match.selectTargetPlayer(
          action.targetPlayerId!,
          attackerGlobalHex:attackerHex,
        );
        result = attack.area == AreaPattern.single
            ? match.attackSelectedPlayer(attackerGlobalHex:attackerHex)
            : match.resolveSelectedAoe(attackerGlobalHex:attackerHex);
        break;
      case DulaAiActionKind.deployTrap:
        final trap = match.trapById(action.trapId!);
        if (trap == null) {
          return rejected('AI Trap is no longer available.', stale: true);
        }
        if (match.selectedTrap?.id != trap.id) {
          match.selectTrap(trap.id);
        }
        result = match.deploySelectedTrapAtHex(action.globalHex!);
        break;
      case DulaAiActionKind.acceptTrap:
        result = match.acceptPendingDeployedTrap();
        break;
      case DulaAiActionKind.activatePower:
        result=match.activateIpoIpo();
        if (result.ok) {
          if (match.courtDefinition.usesHexEngagement) {
            for (final being
                in match.activeBeings.where((item) => !item.isDefeated)) {
              final authoritativeHex =
                  match.exactHexByBeingInstance[being.instanceId];
              if (authoritativeHex != null) {
                beingHexByInstance[being.instanceId] = authoritativeHex;
              }
            }
          } else {
            // Legacy zone Courts do not own authoritative exact-hex state.
            // Preserve the established runtime Home relocation map.
            final occupied = <int>{};
            for (final being
                in match.activeBeings.where((item) => !item.isDefeated)) {
              final home = match.homeZoneIndexFor(being.ownerId);
              final preferred =
                  (beingHexByInstance[being.instanceId] ?? home * 6) % 6;
              final localCandidates = <int>[
                preferred,
                for (var local = 0; local < 6; local++)
                  if (local != preferred) local,
              ];
              final local = localCandidates.firstWhere(
                (candidate) => !occupied.contains(home * 6 + candidate),
                orElse: () => preferred,
              );
              final hex = home * 6 + local;
              occupied.add(hex);
              beingHexByInstance[being.instanceId] = hex;
            }
          }
        }
        break;
      case DulaAiActionKind.declineTrap:
        result = match.hasPendingReactiveInterception
            ? match.declineReactiveTrapWindow()
            : match.declinePendingDeployedTrap();
        break;
      case DulaAiActionKind.activateReactiveTrap:
        result = match.activateReactiveTrap(action.trapId!);
        break;
      case DulaAiActionKind.endTurn:
        result = match.passAction();
        break;
    }

    final defeated = <String>{
      for (final being in match.activeBeings)
        if (beforeAlive.contains(being.instanceId) && being.isDefeated)
          being.instanceId,
    };
    final damage = <String, int>{
      for (final being in match.activeBeings)
        if ((beforeHp[being.instanceId] ?? being.hp) - being.hp > 0)
          being.instanceId: (beforeHp[being.instanceId] ?? being.hp) - being.hp,
    };
    final healing = <String, int>{
      for (final being in match.activeBeings)
        if (being.hp - (beforeHp[being.instanceId] ?? being.hp) > 0)
          being.instanceId: being.hp - (beforeHp[being.instanceId] ?? being.hp),
    };
    for (final split in match.manananggalSplitBodies.values) {
      if (damage.containsKey(split.upperInstanceId) &&
          damage.containsKey(split.lowerInstanceId)) {
        damage.remove(split.lowerInstanceId);
      }
      if (healing.containsKey(split.upperInstanceId) &&
          healing.containsKey(split.lowerInstanceId)) {
        healing.remove(split.lowerInstanceId);
      }
    }
    final heartLoss = <String>{
      for (final playerId in const <String>['player_a', 'player_b'])
        if (match.lifeFor(playerId) < beforeHearts[playerId]!) playerId,
    };
    return DulaAiExecutionResult(
      ok: result.ok,
      message: result.message,
      action: action,
      previousPlayerId: previousPlayer,
      previousRound: previousRound,
      spawnedInstanceId: spawnedId,
      movedInstanceId: movedId,
      destinationHex: destinationHex,
      defeatedInstanceIds: Set<String>.unmodifiable(defeated),
      damageByInstanceId: Map<String, int>.unmodifiable(damage),
      healingByInstanceId: Map<String, int>.unmodifiable(healing),
      heartLossPlayerIds: Set<String>.unmodifiable(heartLoss),
    );
  }

  BattleBeingInstance _being(DulaMatchController match, String instanceId) =>
      match.activeBeings.firstWhere(
        (being) => being.instanceId == instanceId && !being.isDefeated,
      );

  void _selectActor(DulaMatchController match,BattleBeingInstance actor){
    // The human-facing selector intentionally toggles an already selected
    // Being off. AI commands are declarative, so retain the actor when a
    // successful summon or another engine step already selected it.
    if(match.selectedBeingInstanceId!=actor.instanceId){
      match.selectBattleBeing(actor);
    }
  }

  BeingAttack _attack(BattleBeingInstance actor, String attackId) =>
      combatProfileFor(actor.being.id).attacks.firstWhere(
            (attack) => attack.id == attackId,
          );

}

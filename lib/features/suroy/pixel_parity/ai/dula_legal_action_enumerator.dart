import '../../../../core/models/being_attack.dart';
import '../../../../data/prototype_combat_profiles.dart';
import '../domain/dula_match_controller.dart';
import '../domain/hex_engagement_rules.dart';
import '../domain/court_exact_hex_terrain_resolver.dart';
import 'dula_ai_action.dart';

/// Enumerates commands without changing selection or battle state. The live
/// controller remains authoritative and will revalidate commands at execution.
class DulaLegalActionEnumerator {
  const DulaLegalActionEnumerator();

  List<DulaAiAction> enumerate({
    required DulaMatchController match,
    required String playerId,
    Set<int> occupiedHexes = const <int>{},
    Iterable<int> courtHexes = const <int>[],
    Map<String,int> beingHexByInstance = const <String,int>{},
  }) {
    if (match.matchOver) return const <DulaAiAction>[];

    final pending = _pendingActions(match, playerId);
    if (pending != null) return pending;
    if (match.currentPlayerId != playerId) return const <DulaAiAction>[];

    final actions = <DulaAiAction>[];
    _addSummons(
        actions, match, playerId, occupiedHexes, courtHexes);
    if (!match.isSetupRound) {
      _addMoves(actions, match, playerId, occupiedHexes, beingHexByInstance);
      _addAttacks(actions, match, playerId, beingHexByInstance);
      _addPowerCoins(actions, match, playerId);
    }
    _addTraps(actions, match, playerId, occupiedHexes, courtHexes);
    actions.add(const DulaAiAction(kind: DulaAiActionKind.endTurn));
    actions.sort();
    return List<DulaAiAction>.unmodifiable(actions);
  }

  List<DulaAiAction>? _pendingActions(
      DulaMatchController match, String playerId) {
    final pendingTrap = match.pendingDeployedTrap;
    if (pendingTrap != null) {
      if (pendingTrap.ownerId != playerId) return const <DulaAiAction>[];
      final result = <DulaAiAction>[
        const DulaAiAction(kind: DulaAiActionKind.declineTrap),
        if (match.hasPendingManualDeployedTrap)
          const DulaAiAction(kind: DulaAiActionKind.acceptTrap),
      ]..sort();
      return List<DulaAiAction>.unmodifiable(result);
    }
    if (match.hasPendingReactiveInterception) {
      if (match.pendingDirectAttackTargetPlayerId != playerId) {
        return const <DulaAiAction>[];
      }
      final result = <DulaAiAction>[
        const DulaAiAction(kind: DulaAiActionKind.declineTrap),
        for (final trap in match.eligibleReactiveTrapsFor(playerId))
          DulaAiAction(
            kind: DulaAiActionKind.activateReactiveTrap,
            trapId: trap.id,
          ),
      ]..sort();
      return List<DulaAiAction>.unmodifiable(result);
    }
    return null;
  }

  void _addSummons(
      List<DulaAiAction> actions,
      DulaMatchController match,
      String playerId,
      Set<int> occupiedHexes,
      Iterable<int> courtHexes) {
    final activeCount = match
        .beingsForPlayer(playerId)
        .where((being) => !match.isManananggalLowerBody(being.instanceId))
        .length;
    for (final being in match.loadout) {
      if (match.beingCopiesRemaining(playerId, being.id) <= 0) {
        continue;
      }
      if (!match.engine.canSummon(
        charge: match.chargeFor(playerId),
        being: being,
        activeCount: activeCount,
        alreadySummoned: false,
      )) {
        continue;
      }
      final homeZone = match.homeZoneIndexFor(playerId);
      final homeHexes = courtHexes.where((hex) =>
          hex ~/ 6 == homeZone && !occupiedHexes.contains(hex)).toList();
      if (courtHexes.isEmpty) {
        actions.add(DulaAiAction(
          kind: DulaAiActionKind.summon,
          beingId: being.id,
          destinationZone: homeZone,
        ));
      } else {
        for (final hex in homeHexes) {
          actions.add(DulaAiAction(
            kind: DulaAiActionKind.summon,
            beingId: being.id,
            destinationZone: homeZone,
            globalHex: hex,
          ));
        }
      }
    }
  }

  void _addMoves(List<DulaAiAction> actions, DulaMatchController match,
      String playerId, Set<int> occupiedHexes,
      Map<String,int> beingHexByInstance) {
    for (final being in match.beingsForPlayer(playerId)) {
      // Manananggal Lower Body is a linked stationary body, never an
      // independently actionable mover. Exclude it before legal MOVE
      // generation so AI scoring cannot repeatedly select an action that the
      // authoritative match controller must reject.
      if (match.isManananggalLowerBody(being.instanceId)) {
        continue;
      }
      if (match.isMovementDisabled(being.instanceId) ||
          match.hasMovedThisRound(being.instanceId)) {
        continue;
      }
      final profile = combatProfileFor(being.being.id);
      final maxDistance = match.summonedOnTurn[being.instanceId] ==
              match.turnSequence
          ? 1
          : profile.move;
      if(match.courtDefinition.usesHexEngagement){
        final origin=beingHexByInstance[being.instanceId];
        if(origin==null){
          continue;
        }
        final occupied=<int>{...occupiedHexes}..remove(origin);
        final enemies=<int>{
          for(final enemy in match.activeBeings)
            if(enemy.ownerId!=playerId && !enemy.isDefeated && beingHexByInstance[enemy.instanceId]!=null)
              beingHexByInstance[enemy.instanceId]!,
        };
        final forced=match.paikotIkotExactDestination(being);
        final destinations=match.hasPaikotIkot(being.instanceId)
          ?(forced==null?<int>{}:<int>{forced})
          :CourtExactHexTerrainResolver.legalMovementHexes(
          court:match.courtDefinition,
          beingId:being.being.id,
          origin:origin,
          baseMove:profile.move,
          newlySummoned:match.summonedOnTurn[being.instanceId]==match.turnSequence,
          occupiedHexes:occupied,
          enemyHexes:enemies,
          temporaryWaterAffinity:match.temporaryWaterHexes.contains(origin),
          temporaryWaterHexes:match.temporaryWaterHexes,
        );
        if(!match.hasPaikotIkot(being.instanceId) &&
            (!HexEngagementRules.isEngagedAt(origin,enemies) ||
            match.isSirenaWaterTravelActive(being))){
          final anchors=<int>{};
          if(being.being.id=='tiyanak'){
            for(final ally in match.beingsForPlayer(playerId)){
              if(ally.instanceId==being.instanceId || ally.isDefeated){
                continue;
              }
              final hex=beingHexByInstance[ally.instanceId];
              if(hex!=null)anchors.add(hex);
            }
          }
          if(match.hasActiveTiyanakCry(playerId)){
            for(final tiyanak in match.beingsForPlayer(playerId)){
              if(tiyanak.being.id!='tiyanak' || tiyanak.isDefeated){
                continue;
              }
              final hex=beingHexByInstance[tiyanak.instanceId];
              if(hex!=null)anchors.add(hex);
            }
          }
          for(final anchor in anchors){
            destinations.addAll(HexEngagementRules.adjacentHexes(anchor)
                .where((hex)=>hex>=0 && hex<30 && !occupied.contains(hex)));
          }
        }
        for(final hex in destinations){
          actions.add(DulaAiAction(kind:DulaAiActionKind.move,
            actorInstanceId:being.instanceId,destinationZone:hex~/6,globalHex:hex));
        }
        continue;
      }
      for (final forward in <bool>[false, true]) {
        final direction = forward
            ? match.engine.forwardDeltaFor(playerId)
            : match.engine.backDeltaFor(playerId);
        for (var distance = 1; distance <= maxDistance; distance++) {
          final destination = being.zoneIndex + direction * distance;
          if (destination < 0 || destination >= 5) {
            continue;
          }
          for (var local = 0; local < 6; local++) {
            final hex = destination * 6 + local;
            if (occupiedHexes.contains(hex)) {
              continue;
            }
            actions.add(DulaAiAction(
              kind: DulaAiActionKind.move,
              actorInstanceId: being.instanceId,
              destinationZone: destination,
              globalHex: hex,
            ));
          }
        }
      }
      for (var zone = 0; zone < 5; zone++) {
        final special = match.isTiyanakAllyZone(being, zone) ||
            match.hasTiyanakCryAccess(playerId, zone);
        if (special && zone != being.zoneIndex) {
          for (var local = 0; local < 6; local++) {
            final hex = zone * 6 + local;
            if (occupiedHexes.contains(hex)) {
              continue;
            }
            actions.add(DulaAiAction(
              kind: DulaAiActionKind.move,
              actorInstanceId: being.instanceId,
              destinationZone: zone,
              globalHex: hex,
            ));
          }
        }
      }
    }
  }

  void _addAttacks(List<DulaAiAction> actions, DulaMatchController match,
      String playerId, Map<String,int> beingHexByInstance) {
    final opponentId = playerId == 'player_a' ? 'player_b' : 'player_a';
    for (final attacker in match.beingsForPlayer(playerId)) {
      if (match.isManananggalLowerBody(attacker.instanceId)) {
        continue;
      }
      if (match.isAttackDisabled(attacker.instanceId) ||
          match.hasAttackedThisRound(attacker.instanceId)) {
        continue;
      }
      final profile = combatProfileFor(attacker.being.id);
      for (final attack in profile.attacks) {
        // Usok requires an exact primary hex plus all six neighbors.
        // Legacy zone Courts cannot represent that complete footprint.
        if (attack.id == 'kapre_smoke_burst' &&
            !match.courtDefinition.usesHexEngagement) {
          continue;
        }
        if (match.isAttackSuppressedByUsok(
          attacker: attacker,
          attack: attack,
        )) {
          continue;
        }
        if (attack.id == 'kapre_smoke_burst' &&
            match.hasActiveUsokForOwner(attacker.ownerId)) {
          continue;
        }
        if (attack.id == 'sirena_water_lash' &&
            match.hasActiveFlashFlood(attacker.instanceId)) {
          continue;
        }
        if (attack.id == 'tikbalang_lost_trail' &&
            match.isIkotIkotOnCooldown(attacker.instanceId)) {
          continue;
        }
        if(attack.id=='tiyanak_cry'){
          actions.add(DulaAiAction(
            kind:DulaAiActionKind.attackZone,
            actorInstanceId:attacker.instanceId,
            attackId:attack.id,
            targetZone:attacker.zoneIndex,
          ));
          continue;
        }
        if (attack.id == 'aswang_balat_kayo') {
          if (!match.hasMovedThisRound(attacker.instanceId) &&
              !match.isBalatKayoOnCooldown(attacker.instanceId) &&
              !match.isBalatKayoActive(attacker.instanceId) &&
              !(match.exactHexByBeingInstance[attacker.instanceId] != null &&
                match.temporaryWaterHexes.contains(
                  match.exactHexByBeingInstance[attacker.instanceId],
                ))) {
            actions.add(DulaAiAction(
              kind: DulaAiActionKind.attackZone,
              actorInstanceId: attacker.instanceId,
              attackId: attack.id,
              targetZone: attacker.zoneIndex,
              globalHex: beingHexByInstance[attacker.instanceId],
            ));
          }
          continue;
        }
        if (attack.id == 'duwende_tabi_tabi_po') {
          if (!match.isTabiTabiOnCooldown(attacker.instanceId)) {
            actions.add(DulaAiAction(
              kind: DulaAiActionKind.attackZone,
              actorInstanceId: attacker.instanceId,
              attackId: attack.id,
              targetZone: attacker.zoneIndex,
              globalHex: beingHexByInstance[attacker.instanceId],
            ));
          }
          continue;
        }
        if (attack.area == AreaPattern.single) {
          for (final target in match.beingsForPlayer(opponentId)) {
            if (match.isBalatKayoActive(target.instanceId) &&
                attack.id != 'sirena_luring_song') {
              continue;
            }
            final attackerHex=beingHexByInstance[attacker.instanceId];
            final targetHex=beingHexByInstance[target.instanceId];
            final legal=attack.id=='sirena_luring_song'
                ?match.canUseLuringSongOn(attacker:attacker,target:target)
                :match.courtDefinition.usesHexEngagement
                    ?attackerHex!=null && targetHex!=null && HexEngagementRules.canAttack(
                        attackerHex:attackerHex,targetHex:targetHex,attack:attack,
                      )
                    :match.engine.canAttackBeing(attacker:attacker,target:target,attack:attack);
            if (legal) {
              actions.add(DulaAiAction(
                kind: DulaAiActionKind.attackBeing,
                actorInstanceId: attacker.instanceId,
                attackId: attack.id,
                targetInstanceId: target.instanceId,
              ));
            }
          }
        } else {
          if(match.courtDefinition.usesHexEngagement){
            final attackerHex=beingHexByInstance[attacker.instanceId];
            if(attackerHex!=null){
              for(var hex=0;hex<HexEngagementRules.hexCount;hex++){
                if(!HexEngagementRules.canAttack(attackerHex:attackerHex,targetHex:hex,attack:attack)){
                  continue;
                }
                if((attack.id=='tikbalang_lost_trail' ||
                        attack.id=='kapre_smoke_burst') &&
                    HexEngagementRules.affectedHexes(
                      primaryHex:hex,
                      area:attack.area,
                    ).length!=7){
                  continue;
                }
                actions.add(DulaAiAction(
                  kind:DulaAiActionKind.attackZone,
                  actorInstanceId:attacker.instanceId,
                  attackId:attack.id,
                  targetZone:hex~/6,
                  globalHex:hex,
                ));
              }
            }
          }else{
            for (var zone = 0; zone < 5; zone++) {
              final distance = match.engine.zoneDistance(attacker.zoneIndex, zone);
              if (!attack.canReachZoneDistance(distance)){
                continue;
              }
              actions.add(DulaAiAction(
                kind: DulaAiActionKind.attackZone,
                actorInstanceId: attacker.instanceId,
                attackId: attack.id,
                targetZone: zone,
              ));
            }
          }
        }
        if (!match.hasHomeGuard(opponentId) &&
            match.canBeingDirectlyAttackPlayer(
              attacker: attacker,
              playerId: opponentId,
              attack: attack,
              attackerGlobalHex:beingHexByInstance[attacker.instanceId],
            )) {
          actions.add(DulaAiAction(
            kind: DulaAiActionKind.attackPlayer,
            actorInstanceId: attacker.instanceId,
            attackId: attack.id,
            targetPlayerId: opponentId,
          ));
        }
      }
    }
  }

  void _addTraps(
      List<DulaAiAction> actions,
      DulaMatchController match,
      String playerId,
      Set<int> occupiedHexes,
      Iterable<int> courtHexes) {
    for (final trap in match.battleTraps) {
      if (match.trapCopiesRemaining(playerId, trap.id) <= 0) {
        continue;
      }
      for (final hex in courtHexes) {
        if (occupiedHexes.contains(hex)) {
          continue;
        }
        if (match.canDeployTrap(
          playerId: playerId,
          trap: trap,
          zoneIndex: hex ~/ 6,
          globalHex: hex,
        )) {
          actions.add(DulaAiAction(
            kind: DulaAiActionKind.deployTrap,
            trapId: trap.id,
            globalHex: hex,
          ));
        }
      }
    }
  }

  void _addPowerCoins(List<DulaAiAction> actions, DulaMatchController match,
      String playerId) {
    if (match.powerCopiesRemaining(playerId, 'ipo_ipo') > 0 &&
        match.chargeFor(playerId) >= 4) {
      actions.add(const DulaAiAction(
        kind: DulaAiActionKind.activatePower,
        powerId: 'ipo_ipo',
      ));
    }
  }
}

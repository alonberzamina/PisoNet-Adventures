import '../../../../data/prototype_combat_profiles.dart';
import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/being_attack.dart';
import '../../../../core/models/trap_coin.dart';
import '../domain/dula_match_controller.dart';
import '../domain/dula_match_snapshot_codec.dart';
import '../domain/dula_turn_timer_rules.dart';
import '../domain/hex_engagement_rules.dart';
import '../domain/court_exact_hex_terrain_resolver.dart';
import 'local_dula_match_sync.dart';

/// Host-only reducer for the playable Local Dula action slices.
///
/// Every intent is replayed against the host's latest decoded match and
/// illegal destinations or targets are rejected before a new authoritative
/// revision is published.
class LocalDulaBasicActionReducer {
  const LocalDulaBasicActionReducer._();

  static Map<String, Object?>? reduce(
    Map<String, Object?> currentState,
    LocalDulaSyncAction action,
  ) {
    final rawMatch = currentState['match'];
    if (rawMatch is! Map) return null;
    final match = DulaMatchSnapshotCodec.decode(
      Map<String, dynamic>.from(rawMatch),
    );
    final guardianDecision = action.kind == LocalDulaSyncActionKind.activateTrap &&
        action.payload['trapId'] == 'guardian_veil' &&
        match.hasPendingReactiveInterception &&
        match.pendingDirectAttackTargetPlayerId == action.playerId;
    if (match.matchOver ||
        (!guardianDecision && match.currentPlayerId != action.playerId)) {
      return null;
    }
    final deployedBefore = <String, DeployedTrapInstance>{
      for (final trap in match.deployedTraps) trap.instanceId: trap,
    };
    final exactHexBefore = Map<String, int>.from(match.exactHexByBeingInstance);
    final previousPlayerId = match.currentPlayerId;
    final accepted = switch (action.kind) {
      LocalDulaSyncActionKind.summon => _summon(match, action),
      LocalDulaSyncActionKind.move => _move(match, action),
      LocalDulaSyncActionKind.attackBeing => _attackBeing(match, action),
      LocalDulaSyncActionKind.attackPlayer => _attackPlayer(match, action),
      LocalDulaSyncActionKind.deployTrap => _deployTrap(match, action),
      LocalDulaSyncActionKind.activateTrap =>
        _resolveGuardianVeil(match, action),
      LocalDulaSyncActionKind.activatePower => _activatePower(match, action),
      LocalDulaSyncActionKind.pass => match.passAction().ok,
      LocalDulaSyncActionKind.surrender =>
        match.surrenderPlayer(action.playerId).ok,
    };
    if (!accepted) return null;
    match.evaluateBeingEliminationVictory();
    DeployedTrapInstance? triggeredTrap;
    for (final entry in deployedBefore.entries) {
      if (entry.value.trap.id == 'snare_wire' &&
          !match.deployedTraps.any((trap) => trap.instanceId == entry.key)) {
        triggeredTrap = entry.value;
        break;
      }
    }
    final previousSeconds = currentState['turnSeconds'];
    final turnSeconds = match.currentPlayerId == previousPlayerId &&
            previousSeconds is int
        ? previousSeconds
        : DulaTurnTimerRules.durationForRound(match.round);
    return <String, Object?>{
      ...currentState,
      'match': DulaMatchSnapshotCodec.encode(match),
      'currentPlayerId': match.currentPlayerId,
      'turnSeconds': turnSeconds,
      'lastAction': <String, Object?>{
        'kind': action.kind.name,
        'playerId': action.playerId,
        ...action.payload,
        if (triggeredTrap != null) ...<String, Object?>{
          'triggeredTrapId': triggeredTrap.trap.id,
          'triggeredTrapHex': triggeredTrap.globalHex,
          'triggeredBeingInstanceId': action.payload['beingInstanceId'] ??
              action.payload['targetBeingInstanceId'],
        },
        if (action.kind == LocalDulaSyncActionKind.attackBeing &&
            action.payload['attackId'] == 'sirena_luring_song' &&
            match.exactHexByBeingInstance[action.payload['targetBeingInstanceId']] !=
                exactHexBefore[action.payload['targetBeingInstanceId']]) ...<String, Object?>{
          'pulledBeingInstanceId': action.payload['targetBeingInstanceId'],
          'pulledDestinationHex':
              match.exactHexByBeingInstance[action.payload['targetBeingInstanceId']],
        },
      },
    };
  }

  static bool _summon(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    final beingId = action.payload['beingId'];
    final destinationHex = action.payload['destinationHex'];
    if (beingId is! String || destinationHex is! int) return false;
    if (!HexEngagementRules.isValidHex(destinationHex) ||
        destinationHex ~/ 6 != match.homeZoneIndexFor(action.playerId) ||
        match.exactHexByBeingInstance.values.contains(destinationHex)) {
      return false;
    }
    final candidates = match.loadout.where((being) => being.id == beingId);
    if (candidates.isEmpty) return false;
    if (match.selectedCoinBeingId != beingId) {
      match.selectCoin(candidates.first);
    }
    if (match.selectedCoinBeingId != beingId) return false;
    return match.summonSelectedCoin(destinationHex: destinationHex).ok;
  }

  static bool _move(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    final instanceId = action.payload['beingInstanceId'];
    final destinationHex = action.payload['destinationHex'];
    if (instanceId is! String || destinationHex is! int) return false;
    final candidates = match.activeBeings.where(
      (being) => being.instanceId == instanceId &&
          being.ownerId == action.playerId &&
          !being.isDefeated,
    );
    if (candidates.isEmpty) return false;
    final being = candidates.first;
    final origin = match.exactHexByBeingInstance[instanceId];
    if (origin == null || !_legalMoveHexes(match, being, origin).contains(destinationHex)) {
      return false;
    }
    if (match.selectedBeingInstanceId != instanceId) {
      match.selectBattleBeing(being);
    }
    if (match.selectedBeingInstanceId != instanceId) return false;
    final special = _tiyanakMoveHexes(match, being).contains(destinationHex);
    final triggerRound = match.round;
    final result = match.moveSelectedToExactHexZone(
      destinationZone: destinationHex ~/ 6,
      steps: HexEngagementRules.distance(origin, destinationHex),
      usesTiyanakMobility: special,
      destinationHex: destinationHex,
    );
    if (!result.ok) return false;
    match.exactHexEntryTriggersTrap(
      being,
      destinationHex,
      triggerRound: triggerRound,
    );
    return true;
  }

  static bool _deployTrap(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    final trapId = action.payload['trapId'];
    final destinationHex = action.payload['destinationHex'];
    if (trapId is! String || destinationHex is! int) return false;
    if (!HexEngagementRules.isValidHex(destinationHex) ||
        match.exactHexByBeingInstance.values.contains(destinationHex)) {
      return false;
    }
    final trap = match.trapById(trapId);
    if (trap == null || !trap.canDeploy) return false;
    if (match.selectedTrap?.id != trapId) match.selectTrap(trapId);
    if (match.selectedTrap?.id != trapId ||
        !match.isLegalTrapDeploymentHex(
          destinationHex,
          occupiedHexes: match.exactHexByBeingInstance.values.toSet(),
        )) {
      return false;
    }
    return match.deploySelectedTrapAtHex(destinationHex).ok;
  }

  static bool _activatePower(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    if (action.payload['powerId'] != 'ipo_ipo') return false;
    final oldHexes = Map<String, int>.from(match.exactHexByBeingInstance);
    final result = match.activateIpoIpo();
    if (!result.ok) return false;

    final occupied = <int>{};
    final relocated = <String, int>{};
    for (final being in match.activeBeings.where((being) => !being.isDefeated)) {
      final home = match.homeZoneIndexFor(being.ownerId);
      final preferred = (oldHexes[being.instanceId] ?? 0) % 6;
      final locals = <int>[
        preferred,
        for (var index = 0; index < 6; index++)
          if (index != preferred) index,
      ];
      final local = locals.firstWhere(
        (index) => !occupied.contains(home * 6 + index),
        orElse: () => preferred,
      );
      final destinationHex = home * 6 + local;
      occupied.add(destinationHex);
      relocated[being.instanceId] = destinationHex;
    }
    match.exactHexByBeingInstance
      ..clear()
      ..addAll(relocated);
    return true;
  }

  static bool _attackBeing(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    final attackerId = action.payload['attackerInstanceId'];
    final attackId = action.payload['attackId'];
    if (attackerId is! String || attackId is! String) return false;
    final attackers = match.activeBeings.where(
      (being) => being.instanceId == attackerId &&
          being.ownerId == action.playerId &&
          !being.isDefeated,
    );
    if (attackers.isEmpty) return false;
    final attacker = attackers.first;
    final attacks = combatProfileFor(attacker.being.id).attacks.where(
      (attack) => attack.id == attackId,
    );
    if (attacks.isEmpty) return false;
    final attack = attacks.first;
    if (match.selectedBeingInstanceId != attackerId) {
      match.selectBattleBeing(attacker);
    }
    if (match.selectedBeingInstanceId != attackerId) return false;
    match.selectAttack(attack);
    if (match.selectedAttack?.id != attackId) return false;

    if (attackId == 'tiyanak_cry') {
      return match.activateTiyanakCry().ok;
    }
    if (attackId == 'duwende_tabi_tabi_po') {
      return match.activateTabiTabiPo().ok;
    }
    if (attackId == 'aswang_balat_kayo') {
      return match.activateBalatKayo().ok;
    }
    final attackerHex = match.exactHexByBeingInstance[attackerId];
    if (attackerHex == null) return false;
    if (attackId == 'manananggal_pagaspas') {
      return match.resolveSelectedAoe(attackerGlobalHex: attackerHex).ok;
    }
    if (attack.area != AreaPattern.single) {
      final primaryHex = action.payload['primaryHex'];
      if (primaryHex is! int || !match.isLegalTargetHex(primaryHex)) {
        return false;
      }
      if (match.selectedTargetHexIndex != primaryHex) {
        match.selectTargetHex(primaryHex);
      }
      if (match.selectedTargetHexIndex != primaryHex) return false;
      return match.resolveSelectedAoe(attackerGlobalHex: attackerHex).ok;
    }

    final targetId = action.payload['targetBeingInstanceId'];
    if (targetId is! String) return false;
    final targets = match.activeBeings.where(
      (being) => being.instanceId == targetId &&
          being.ownerId != action.playerId &&
          !being.isDefeated,
    );
    if (targets.isEmpty) return false;
    final target = targets.first;
    final targetHex = match.exactHexByBeingInstance[targetId];
    if (targetHex == null ||
        !HexEngagementRules.canAttack(
          attackerHex: attackerHex,
          targetHex: targetHex,
          attack: attack,
        )) {
      return false;
    }
    if (match.selectedTargetInstanceId != targetId) {
      match.selectBattleBeing(target);
    }
    if (match.selectedTargetInstanceId != targetId) return false;
    return match.attackSelectedTarget(exactHexRangeValidated: true).ok;
  }

  static bool _attackPlayer(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    final attackerId = action.payload['attackerInstanceId'];
    final attackId = action.payload['attackId'];
    final targetPlayerId = action.payload['targetPlayerId'];
    if (attackerId is! String ||
        attackId is! String ||
        targetPlayerId is! String ||
        targetPlayerId == action.playerId ||
        targetPlayerId != match.opponentPlayerId) {
      return false;
    }
    final attackers = match.activeBeings.where(
      (being) => being.instanceId == attackerId &&
          being.ownerId == action.playerId &&
          !being.isDefeated,
    );
    if (attackers.isEmpty) return false;
    final attacker = attackers.first;
    final attacks = combatProfileFor(attacker.being.id).attacks.where(
      (attack) => attack.id == attackId,
    );
    if (attacks.isEmpty) return false;
    final attack = attacks.first;
    final attackerHex = match.exactHexByBeingInstance[attackerId];
    if (attackerHex == null) return false;
    if (match.selectedBeingInstanceId != attackerId) {
      match.selectBattleBeing(attacker);
    }
    if (match.selectedBeingInstanceId != attackerId) return false;
    match.selectAttack(attack);
    if (match.selectedAttack?.id != attackId ||
        !match.canSelectedAttackTargetPlayer(
          targetPlayerId,
          attackerGlobalHex: attackerHex,
        )) {
      return false;
    }
    match.selectTargetPlayer(
      targetPlayerId,
      attackerGlobalHex: attackerHex,
    );
    if (match.selectedTargetPlayerId != targetPlayerId) return false;
    if (attack.area != AreaPattern.single) {
      return match.resolveSelectedAoe(attackerGlobalHex: attackerHex).ok;
    }
    return match.attackSelectedPlayer(attackerGlobalHex: attackerHex).ok;
  }

  static bool _resolveGuardianVeil(
    DulaMatchController match,
    LocalDulaSyncAction action,
  ) {
    if (action.payload['trapId'] != 'guardian_veil' ||
        action.payload['activate'] is! bool ||
        !match.hasPendingReactiveInterception ||
        match.pendingDirectAttackTargetPlayerId != action.playerId) {
      return false;
    }
    return action.payload['activate'] as bool
        ? match.activateReactiveTrap('guardian_veil').ok
        : match.declineReactiveTrapWindow().ok;
  }

  static Set<int> _legalMoveHexes(
    DulaMatchController match,
    BattleBeingInstance being,
    int origin,
  ) {
    if (match.isSetupRound ||
        match.hasMovedThisRound(being.instanceId) ||
        match.isMovementDisabled(being.instanceId)) {
      return const <int>{};
    }
    final occupied = match.exactHexByBeingInstance.entries
        .where((entry) => entry.key != being.instanceId)
        .map((entry) => entry.value)
        .toSet();
    final enemyHexes = <int>{
      for (final enemy in match.activeBeings)
        if (enemy.ownerId != being.ownerId &&
            !enemy.isDefeated &&
            match.exactHexByBeingInstance[enemy.instanceId] != null)
          match.exactHexByBeingInstance[enemy.instanceId]!,
    };
    final forced = match.paikotIkotExactDestination(being);
    if (match.hasPaikotIkot(being.instanceId)) {
      return forced == null ? const <int>{} : <int>{forced};
    }
    return CourtExactHexTerrainResolver.legalMovementHexes(
      court:match.courtDefinition,
      beingId: being.being.id,
      origin: origin,
      baseMove: combatProfileFor(being.being.id).move,
      newlySummoned:
          match.summonedOnTurn[being.instanceId] == match.turnSequence,
      occupiedHexes: occupied,
      enemyHexes: enemyHexes,
      temporaryWaterAffinity: match.temporaryWaterHexes.contains(origin),
      temporaryWaterHexes: match.temporaryWaterHexes,
    )
      ..addAll(_tiyanakMoveHexes(match, being));
  }

  static Set<int> _tiyanakMoveHexes(
    DulaMatchController match,
    BattleBeingInstance being,
  ) {
    final occupied = match.exactHexByBeingInstance.entries
        .where((entry) => entry.key != being.instanceId)
        .map((entry) => entry.value)
        .toSet();
    final anchors = <int>{};
    if (being.being.id == 'tiyanak') {
      for (final ally in match.activeBeings) {
        if (ally.ownerId != being.ownerId ||
            ally.instanceId == being.instanceId ||
            ally.isDefeated) {
          continue;
        }
        final hex = match.exactHexByBeingInstance[ally.instanceId];
        if (hex != null) anchors.add(hex);
      }
    }
    if (match.hasActiveTiyanakCry(being.ownerId)) {
      for (final tiyanak in match.activeBeings) {
        if (tiyanak.ownerId != being.ownerId ||
            tiyanak.being.id != 'tiyanak' ||
            tiyanak.isDefeated) {
          continue;
        }
        final hex = match.exactHexByBeingInstance[tiyanak.instanceId];
        if (hex != null) anchors.add(hex);
      }
    }
    return <int>{
      for (final anchor in anchors)
        ...HexEngagementRules.adjacentHexes(anchor).where(
          (hex) => !occupied.contains(hex),
        ),
    };
  }
}

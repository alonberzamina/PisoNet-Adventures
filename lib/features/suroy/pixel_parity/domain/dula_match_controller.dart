import '../../../../core/models/battle_being_instance.dart';
import '../../../../core/models/being.dart';
import '../../../../core/models/being_attack.dart';
import '../../../../core/models/trap_coin.dart';
import '../../../../core/models/being_combat_profile.dart';
import '../../../../core/enums/affinity_type.dart';
import '../../../../data/prototype_beings.dart';
import '../../../../data/prototype_traps.dart';
import '../../../../data/prototype_powers.dart';
import '../../../../data/prototype_combat_profiles.dart';
import 'dula_engine.dart';
import 'court_definition.dart';
import 'pisonet_court_services.dart';
import 'affinity_effect_type.dart';
import 'dev_dula_runtime_rules.dart';
import 'dula_runtime_rules.dart';
import 'hex_engagement_rules.dart';
import 'court_exact_hex_terrain_resolver.dart';
import 'personalized_combat_foundation.dart';

enum M3ActionResultType { success, illegal }

enum DulaRuleset { defaultClassic, allanDeployment }

class M3ActionResult {
  const M3ActionResult(this.type, this.message);

  final M3ActionResultType type;
  final String message;

  bool get ok => type == M3ActionResultType.success;
}

class DulaMatchController {
  DulaMatchController({
    DulaEngine? engine,
    this.ruleset = DulaRuleset.defaultClassic,
    this.courtDefinition = BibayCourtManifest.siquijorCourt01,
    Map<String, int>? beingTrayQuantities,
    Map<String, int>? trapTrayQuantities,
    Map<String, int>? powerTrayQuantities,
    Map<String,int>? playerABeingTrayQuantities,
    Map<String,int>? playerBBeingTrayQuantities,
    Map<String,int>? playerATrapTrayQuantities,
    Map<String,int>? playerBTrapTrayQuantities,
    Map<String,int>? playerAPowerTrayQuantities,
    Map<String,int>? playerBPowerTrayQuantities,
    this.beingEliminationVictoryEnabled=true,
    this.affinityEffectType=AffinityEffectType.type1,
    this.runtimeRules,
  })  : beingTrayQuantities = Map<String, int>.from(
          beingTrayQuantities ?? const <String, int>{},
        ),
        trapTrayQuantities = Map<String, int>.from(
          trapTrayQuantities ?? const <String, int>{},
        ),
        powerTrayQuantities = Map<String, int>.from(
          powerTrayQuantities ?? const <String, int>{},
        ),
        playerABeingTrayQuantities=Map<String,int>.from(playerABeingTrayQuantities??beingTrayQuantities??const <String,int>{}),
        playerBBeingTrayQuantities=Map<String,int>.from(playerBBeingTrayQuantities??beingTrayQuantities??const <String,int>{}),
        playerATrapTrayQuantities=Map<String,int>.from(playerATrapTrayQuantities??trapTrayQuantities??const <String,int>{}),
        playerBTrapTrayQuantities=Map<String,int>.from(playerBTrapTrayQuantities??trapTrayQuantities??const <String,int>{}),
        playerAPowerTrayQuantities=Map<String,int>.from(playerAPowerTrayQuantities??powerTrayQuantities??const <String,int>{}),
        playerBPowerTrayQuantities=Map<String,int>.from(playerBPowerTrayQuantities??powerTrayQuantities??const <String,int>{}),
        engine = engine ?? DulaEngine() {
    if (this.runtimeRules != null && !this.runtimeRules!.valid) {
      throw ArgumentError('Invalid Dula runtime rules');
    }
    _applyRuntimeInitialEnergy();
  }

  final DulaEngine engine;
  final DulaRuleset ruleset;
  final CourtDefinition courtDefinition;
  final AffinityEffectType affinityEffectType;
  final Map<String, int> beingTrayQuantities;
  final Map<String, int> trapTrayQuantities;
  final Map<String, int> powerTrayQuantities;
  final Map<String,int> playerABeingTrayQuantities;
  final Map<String,int> playerBBeingTrayQuantities;
  final Map<String,int> playerATrapTrayQuantities;
  final Map<String,int> playerBTrapTrayQuantities;
  final Map<String,int> playerAPowerTrayQuantities;
  final Map<String,int> playerBPowerTrayQuantities;
  final bool beingEliminationVictoryEnabled;
  /// Explicit production/runtime rules. When null, Dev/Test scope remains the
  /// legacy opt-in override for developer tools only.
  final DulaRuntimeRules? runtimeRules;

  DulaRuntimeRules? get effectiveRuntimeRules {
    final explicit = runtimeRules;
    if (explicit != null) return explicit;
    final dev = DevDulaRuntimeScope.active;
    if (dev == null) return null;
    return DulaRuntimeRules(
      initialEnergy: dev.initialEnergy,
      energyGainPerRound: dev.energyGainPerRound,
      maxMoveOrAttackPerBeing: dev.maxMoveOrAttackPerBeing,
      maxActionsPerTurn: dev.maxActionsPerTurn,
      maxSummonedBeingsPerGame: dev.maxSummonedBeingsPerGame,
    );
  }
  final Map<String, int> playerABeingCopiesUsed = <String, int>{};
  final Map<String, int> playerBBeingCopiesUsed = <String, int>{};
  final Map<String, int> playerATrapCopiesUsed = <String, int>{};
  final Map<String, int> playerBTrapCopiesUsed = <String, int>{};
  final Map<String, int> playerAPowerCopiesUsed = <String, int>{};
  final Map<String, int> playerBPowerCopiesUsed = <String, int>{};
  final List<TemporaryTerrainEffect> temporaryTerrainEffects =
      <TemporaryTerrainEffect>[];
  final Map<String, ManananggalSplitBodyState> manananggalSplitBodies =
      <String, ManananggalSplitBodyState>{};

  int? manananggalUpperSpawnHex({
    required String ownerId,
    required int lowerHex,
    required Set<int> occupiedHexes,
  }) {
    if (!HexEngagementRules.isValidHex(lowerHex)) return null;
    final centerColumn = (HexEngagementRules.columnCount - 1) / 2;
    final candidates = HexEngagementRules.adjacentHexes(lowerHex)
        .where((hex) => !occupiedHexes.contains(hex))
        .toList()
      ..sort((a, b) {
        final ac = HexEngagementRules.coordinates(a);
        final bc = HexEngagementRules.coordinates(b);
        final aCenter = (ac.$2 - centerColumn).abs();
        final bCenter = (bc.$2 - centerColumn).abs();
        final byCenter = aCenter.compareTo(bCenter);
        if (byCenter != 0) return byCenter;
        return a.compareTo(b);
      });
    return candidates.isEmpty ? null : candidates.first;
  }

  bool canManananggalBodyMove(ManananggalBodyPart part) =>
      part == ManananggalBodyPart.upper;

  int manananggalMoveAllowance(ManananggalBodyPart part) =>
      part == ManananggalBodyPart.upper ? 3 : 0;

  ManananggalSplitBodyState? splitBodyForInstance(String instanceId) {
    for (final state in manananggalSplitBodies.values) {
      if (state.upperInstanceId == instanceId || state.lowerInstanceId == instanceId) {
        return state;
      }
    }
    return null;
  }

  bool isManananggalLowerBody(String instanceId) =>
      splitBodyForInstance(instanceId)?.lowerInstanceId == instanceId;

  bool canUseManananggalAttack(
    BattleBeingInstance attacker,
    BeingAttack attack,
  ) => attacker.being.id != 'manananggal' ||
      (!isManananggalLowerBody(attacker.instanceId) &&
          (attack.id == 'manananggal_talon_slash' ||
              attack.id == 'manananggal_viscera_lash' ||
              attack.id == 'manananggal_pagaspas'));

  /// Routes incoming damage through Manananggal's shared HP pool.
  /// Damage received through the Lower Body is increased by 50%, rounded up.
  /// Returns the amount actually removed from the target's HP pool.
  int applyDamageToBeingAtIndex({
    required int targetIndex,
    required int baseDamage,
  }) {
    if (targetIndex < 0 || targetIndex >= activeBeings.length || baseDamage <= 0) {
      return 0;
    }
    final target = activeBeings[targetIndex];
    final split = splitBodyForInstance(target.instanceId);
    final bodyPart = split?.lowerInstanceId == target.instanceId
        ? ManananggalBodyPart.lower
        : ManananggalBodyPart.upper;
    final incomingDamage = split != null && bodyPart == ManananggalBodyPart.lower
        ? (baseDamage * 3 + 1) ~/ 2
        : baseDamage;
    final shield = tabiTabiShieldByBeing.remove(target.instanceId) ?? 0;
    final damageAfterShield =
        (incomingDamage - shield).clamp(0, incomingDamage).toInt();
    if (shield > 0) {
      personalizedCombatStatuses.removeWhere(
        (status) =>
            status.kind == PersonalizedCombatStatusKind.tabiTabiShield &&
            status.targetInstanceId == target.instanceId,
      );
      battleLog.add(
        'TABI-TABI PO protected ${target.being.name}: '
        '${incomingDamage - damageAfterShield} damage blocked.',
      );
    }
    if (split == null) {
      final nextHp =
          (target.hp - damageAfterShield).clamp(0, target.maxHp).toInt();
      activeBeings[targetIndex] = target.copyWith(hp: nextHp);
      return target.hp - nextHp;
    }

    final updated = ManananggalSplitBodyState(
      linkId: split.linkId,
      ownerId: split.ownerId,
      upperInstanceId: split.upperInstanceId,
      lowerInstanceId: split.lowerInstanceId,
      sharedHp: (split.sharedHp - damageAfterShield)
          .clamp(0, split.maxHp)
          .toInt(),
      maxHp: split.maxHp,
    );
    manananggalSplitBodies[split.linkId] = updated;
    for (var index = 0; index < activeBeings.length; index++) {
      final being = activeBeings[index];
      if (being.instanceId == split.upperInstanceId ||
          being.instanceId == split.lowerInstanceId) {
        activeBeings[index] = being.copyWith(hp: updated.sharedHp);
      }
    }
    if (updated.sharedHp <= 0) {
      releaseDefeatedBeingHexes();
    }
    return split.sharedHp - updated.sharedHp;
  }

  bool get usesAllanDeploymentRules =>
      ruleset == DulaRuleset.allanDeployment;
  bool get isSetupRound => usesAllanDeploymentRules && round == 1;

  bool beingHasZoneAffinity(BattleBeingInstance being,{int? zoneIndex}){
    final index=zoneIndex??being.zoneIndex;
    if(index<0 || index>=courtDefinition.zones.length)return false;
    if(courtDefinition.usesHexEngagement && zoneIndex==null){
      return DudayAffinityResolver.matchesAffinities(
        being:being.being,
        affinities:affinitiesForBeingPosition(being),
      );
    }
    final hasTemporaryWater=
        temporaryWaterHexes.any((hex)=>hex~/6==index);
    if(!hasTemporaryWater){
      return DudayAffinityResolver.matches(
        being:being.being,
        zone:courtDefinition.zones[index],
      );
    }
    final affinities=<AffinityType>{
      ...courtDefinition.zones[index].effectiveAffinities,
      AffinityType.water,
    };
    return DudayAffinityResolver.matchesAffinities(
      being:being.being,
      affinities:affinities,
    );
  }

  int round = 1;
  String currentPlayerId = 'player_a';

  int playerACharge = 3;
  int playerBCharge = 3;
  int playerAActions = 0;
  int playerBActions = 0;

  int playerALife = 5;
  int playerBLife = 5;

  bool matchOver = false;
  String? winnerPlayerId;

  final List<BattleBeingInstance> activeBeings = [];
  int turnSequence = 1;
  final Map<String, int> summonedOnTurn = <String, int>{};
  // B2.56: most recent start-of-round Zone Affinity heals, keyed by Being instance.
  final Map<String, int> lastZoneAffinityHeals = <String, int>{};
  final Map<String, int> affinityHealingRoundByBeing=<String,int>{};
  final Map<String, int> lastMovedRoundByBeing = <String, int>{};
  final Map<String, int> lastAttackedRoundByBeing = <String, int>{};
  final Map<String, int> luringSongLastUsedRoundByBeing = <String, int>{};
  final Map<String, int> ikotIkotLastUsedRoundByBeing = <String, int>{};
  final Map<String, int> pagaspasLastUsedRoundByBeing = <String, int>{};
  final Map<String, int> punsoLastUsedRoundByBeing = <String, int>{};
  final Map<String, int> tabiTabiLastUsedRoundByBeing = <String, int>{};
  final Map<String, int> balatKayoLastUsedRoundByBeing = <String, int>{};
  final Map<String, int> tabiTabiShieldByBeing = <String, int>{};
  final List<PersonalizedCombatStatus> personalizedCombatStatuses =
      <PersonalizedCombatStatus>[];
  final Map<String, int> exactHexByBeingInstance = <String, int>{};
  final Map<String, int> movementDisabledThroughRoundByBeing = <String, int>{};
  final Map<String, int> attackDisabledThroughRoundByBeing = <String, int>{};
  final Map<String, int> tiyanakCryZoneByPlayer = <String, int>{};
  final Map<String, int> tiyanakCryTurnByPlayer = <String, int>{};

  final Map<String, int> devBeingActionTurnByInstance = <String, int>{};
  final Map<String, int> devBeingActionCountByInstance = <String, int>{};
  final Map<String, int> _devBeingLastRecordedSerial = <String, int>{};
  int _devBeingActionSerial = 0;

  int get devMaxMoveOrAttackPerBeing =>
      effectiveRuntimeRules?.maxMoveOrAttackPerBeing ?? 2;

  int get devMaxSummonedBeingsPerGame =>
      effectiveRuntimeRules?.maxSummonedBeingsPerGame ?? 3;

  int devBeingActionsThisTurn(String instanceId) {
    if (devBeingActionTurnByInstance[instanceId] != turnSequence) {
      return 0;
    }
    return devBeingActionCountByInstance[instanceId] ?? 0;
  }

  bool devBeingActionLimitReached(String instanceId) {
    final rules = effectiveRuntimeRules;
    if (rules == null) return false;
    return devBeingActionsThisTurn(instanceId) >=
        rules.maxMoveOrAttackPerBeing;
  }

  void _recordDevBeingAction(String instanceId) {
    if (effectiveRuntimeRules == null) return;

    // Several established skills set both MOVE and ATTACK round markers for
    // one command. The serial makes those multiple markers count as one
    // successful Being command.
    if (_devBeingLastRecordedSerial[instanceId] == _devBeingActionSerial) {
      return;
    }
    _devBeingLastRecordedSerial[instanceId] = _devBeingActionSerial;

    if (devBeingActionTurnByInstance[instanceId] != turnSequence) {
      devBeingActionTurnByInstance[instanceId] = turnSequence;
      devBeingActionCountByInstance[instanceId] = 0;
    }
    devBeingActionCountByInstance[instanceId] =
        (devBeingActionCountByInstance[instanceId] ?? 0) + 1;
  }

  int summonedBeingsThisGame(String playerId) {
    final used = playerId == 'player_a'
        ? playerABeingCopiesUsed
        : playerBBeingCopiesUsed;
    return used.values.fold<int>(0, (total, count) => total + count);
  }

  bool devSummonLimitReached(String playerId) {
    final rules = effectiveRuntimeRules;
    if (rules == null) return false;
    return summonedBeingsThisGame(playerId) >=
        rules.maxSummonedBeingsPerGame;
  }

  bool _runtimeBeingMoveUsed(String instanceId) =>
      lastMovedRoundByBeing[instanceId] == round;

  bool _runtimeBeingAttackUsed(String instanceId) =>
      lastAttackedRoundByBeing[instanceId] == round;

  bool _runtimeBeingBonusUnlocked(String instanceId) {
    final rules = effectiveRuntimeRules;
    if (rules == null || rules.maxMoveOrAttackPerBeing != 3) return false;
    return devBeingActionsThisTurn(instanceId) >= 2 &&
        _runtimeBeingMoveUsed(instanceId) &&
        _runtimeBeingAttackUsed(instanceId);
  }

  bool hasMovedThisRound(String instanceId) {
    final rules = effectiveRuntimeRules;
    if (rules == null) {
      return lastMovedRoundByBeing[instanceId] == round;
    }

    final moved = _runtimeBeingMoveUsed(instanceId);
    if (!moved) return false;

    if (rules.maxMoveOrAttackPerBeing == 2) return true;

    if (devBeingActionsThisTurn(instanceId) >= 3) return true;
    return !_runtimeBeingBonusUnlocked(instanceId);
  }

  bool hasAttackedThisRound(String instanceId) {
    final rules = effectiveRuntimeRules;
    if (rules == null) {
      return lastAttackedRoundByBeing[instanceId] == round;
    }

    final attacked = _runtimeBeingAttackUsed(instanceId);
    if (!attacked) return false;

    if (rules.maxMoveOrAttackPerBeing == 2) return true;

    if (devBeingActionsThisTurn(instanceId) >= 3) return true;
    return !_runtimeBeingBonusUnlocked(instanceId);
  }

  bool isMovementDisabled(String instanceId) =>
      (movementDisabledThroughRoundByBeing[instanceId] ?? 0) >= round;

  bool isAttackDisabled(String instanceId) =>
      (attackDisabledThroughRoundByBeing[instanceId] ?? 0) >= round;

  /// Luring Song used in Round R is blocked in R+1 and available again in R+2.
  bool isLuringSongOnCooldown(String instanceId) {
    final lastUsedRound = luringSongLastUsedRoundByBeing[instanceId];
    return lastUsedRound != null && round < lastUsedRound + 2;
  }

  bool isIkotIkotOnCooldown(String instanceId) {
    final lastUsedRound = ikotIkotLastUsedRoundByBeing[instanceId];
    return lastUsedRound != null && round < lastUsedRound + 2;
  }

  bool isPagaspasOnCooldown(String instanceId) {
    final lastUsedRound = pagaspasLastUsedRoundByBeing[instanceId];
    return lastUsedRound != null && round < lastUsedRound + 2;
  }

  bool isPunsoOnCooldown(String instanceId) {
    final lastUsedRound = punsoLastUsedRoundByBeing[instanceId];
    return lastUsedRound != null && round < lastUsedRound + 2;
  }

  bool isTabiTabiOnCooldown(String instanceId) {
    final lastUsedRound = tabiTabiLastUsedRoundByBeing[instanceId];
    return lastUsedRound != null && round < lastUsedRound + 2;
  }

  bool isBalatKayoOnCooldown(String instanceId) {
    final lastUsedRound = balatKayoLastUsedRoundByBeing[instanceId];
    return lastUsedRound != null && round < lastUsedRound + 2;
  }

  bool isBalatKayoActive(String instanceId) => personalizedCombatStatuses.any(
        (status) =>
            status.kind == PersonalizedCombatStatusKind.balatKayo &&
            status.targetInstanceId == instanceId,
      );

  bool isStandingInFlashFlood(BattleBeingInstance being) {
    if (!courtDefinition.usesHexEngagement) return false;
    final hex = exactHexByBeingInstance[being.instanceId];
    return hex != null && temporaryWaterHexes.contains(hex);
  }

  String? balatKayoUnavailableMessage(BattleBeingInstance aswang) {
    if (isBalatKayoActive(aswang.instanceId)) {
      return 'BALAT-KAYO — DISGUISE ALREADY ACTIVE';
    }
    if (hasMovedThisRound(aswang.instanceId)) {
      return 'BALAT-KAYO — CANNOT USE AFTER MOVING';
    }
    if (hasAttackedThisRound(aswang.instanceId)) {
      return 'BALAT-KAYO — ATTACK ALREADY USED';
    }
    if (isAttackDisabled(aswang.instanceId)) {
      return 'BALAT-KAYO — ATTACK IS DISABLED';
    }
    if (isStandingInFlashFlood(aswang)) {
      return 'BALAT-KAYO — FLASH FLOOD WATER REVEALS ASWANG';
    }
    if (isBalatKayoOnCooldown(aswang.instanceId)) {
      final available = balatKayoLastUsedRoundByBeing[aswang.instanceId]! + 2;
      return 'BALAT-KAYO — UNAVAILABLE · READY IN ROUND $available';
    }
    return null;
  }

  String? flashFloodUnavailableMessage(BattleBeingInstance sirena) {
    if (hasActiveFlashFlood(sirena.instanceId)) {
      return 'FLASH FLOOD — ALREADY ACTIVE';
    }
    if (hasAttackedThisRound(sirena.instanceId)) {
      return 'FLASH FLOOD — ATTACK ALREADY USED';
    }
    if (isAttackDisabled(sirena.instanceId)) {
      return 'FLASH FLOOD — ATTACK IS DISABLED';
    }
    return null;
  }

  M3ActionResult activateBalatKayo() {
    final aswang = selectedBeing;
    final attack = selectedAttack;
    if (matchOver || isSetupRound || aswang == null ||
        aswang.ownerId != currentPlayerId || aswang.being.id != 'aswang' ||
        attack?.id != 'aswang_balat_kayo') {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'BALAT-KAYO — unavailable.',
      );
    }
    final unavailable = balatKayoUnavailableMessage(aswang);
    if (unavailable != null) {
      return M3ActionResult(M3ActionResultType.illegal, unavailable);
    }
    personalizedCombatStatuses.add(PersonalizedCombatStatus(
      kind: PersonalizedCombatStatusKind.balatKayo,
      sourceInstanceId: aswang.instanceId,
      targetInstanceId: aswang.instanceId,
      expiryClock: CombatExpiryClock.sourceTurnStart,
      remainingTicks: 1,
    ));
    balatKayoLastUsedRoundByBeing[aswang.instanceId] = round;
    lastMovedRoundByBeing[aswang.instanceId] = round;
    _recordDevBeingAction(aswang.instanceId);
    _recordDevBeingAction(aswang.instanceId);
    movementDisabledThroughRoundByBeing[aswang.instanceId] = round;
    lastAttackedRoundByBeing[aswang.instanceId] = round;
    _recordDevBeingAction(aswang.instanceId);
    _recordDevBeingAction(aswang.instanceId);
    battleLog.add('${aswang.being.name} used Balat-Kayo and cannot MOVE or ATTACK this Round.');
    _consumeActionAndAdvance();
    return const M3ActionResult(
      M3ActionResultType.success,
      'BALAT-KAYO · DISGUISED · DIRECT TARGETING BLOCKED',
    );
  }

  int tabiTabiShieldFor(String instanceId) =>
      tabiTabiShieldByBeing[instanceId] ?? 0;

  Set<String> tabiTabiEligibleBeingIds(BattleBeingInstance duwende) {
    if (duwende.being.id != 'duwende' || duwende.isDefeated) return <String>{};
    if (!courtDefinition.usesHexEngagement) {
      return activeBeings
          .where((being) =>
              being.ownerId == duwende.ownerId &&
              !being.isDefeated &&
              being.zoneIndex == duwende.zoneIndex)
          .map((being) => being.instanceId)
          .toSet();
    }
    final origin = exactHexByBeingInstance[duwende.instanceId];
    if (origin == null) return <String>{};
    final protectedHexes = <int>{
      origin,
      ...HexEngagementRules.adjacentHexes(origin),
    };
    return activeBeings
        .where((being) =>
            being.ownerId == duwende.ownerId &&
            !being.isDefeated &&
            protectedHexes.contains(exactHexByBeingInstance[being.instanceId]))
        .map((being) => being.instanceId)
        .toSet();
  }

  M3ActionResult activateTabiTabiPo() {
    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Match is already over.',
      );
    }
    final duwende = selectedBeing;
    final attack = selectedAttack;
    if (duwende == null ||
        duwende.ownerId != currentPlayerId ||
        duwende.being.id != 'duwende' ||
        attack?.id != 'duwende_tabi_tabi_po') {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select Duwende and Tabi-Tabi Po.',
      );
    }
    if (usesAllanDeploymentRules && isAttackDisabled(duwende.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Attack is disabled by Snare Wire for this Round.',
      );
    }
    if (usesAllanDeploymentRules && hasAttackedThisRound(duwende.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'This Being has already attacked this Round.',
      );
    }
    if (isTabiTabiOnCooldown(duwende.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'TABI-TABI PO — COOLDOWN',
      );
    }
    final protectedIds = tabiTabiEligibleBeingIds(duwende);
    for (final targetId in protectedIds) {
      tabiTabiShieldByBeing[targetId] = 8;
      personalizedCombatStatuses.removeWhere(
        (status) =>
            status.kind == PersonalizedCombatStatusKind.tabiTabiShield &&
            status.targetInstanceId == targetId,
      );
      personalizedCombatStatuses.add(
        PersonalizedCombatStatus(
          kind: PersonalizedCombatStatusKind.tabiTabiShield,
          sourceInstanceId: duwende.instanceId,
          targetInstanceId: targetId,
          expiryClock: CombatExpiryClock.sourceTurnStart,
          remainingTicks: 1,
        ),
      );
    }
    tabiTabiLastUsedRoundByBeing[duwende.instanceId] = round;
    if (usesAllanDeploymentRules) {
      lastAttackedRoundByBeing[duwende.instanceId] = round;
    _recordDevBeingAction(duwende.instanceId);
    _recordDevBeingAction(duwende.instanceId);
    }
    battleLog.add(
      '${duwende.being.name} used Tabi-Tabi Po: '
      '${protectedIds.length} allied Being(s) receive an 8-damage shield.',
    );
    _consumeActionAndAdvance();
    return M3ActionResult(
      M3ActionResultType.success,
      'TABI-TABI PO · ${protectedIds.length} SHIELDED · 8 DAMAGE BLOCK',
    );
  }

  void _expireTabiTabiShieldsForOwner(String ownerId) {
    final expiringSources = activeBeings
        .where((being) => being.ownerId == ownerId && being.being.id == 'duwende')
        .map((being) => being.instanceId)
        .toSet();
    if (expiringSources.isEmpty) return;
    final expiringTargets = personalizedCombatStatuses
        .where((status) =>
            status.kind == PersonalizedCombatStatusKind.tabiTabiShield &&
            expiringSources.contains(status.sourceInstanceId))
        .map((status) => status.targetInstanceId)
        .toSet();
    for (final targetId in expiringTargets) {
      tabiTabiShieldByBeing.remove(targetId);
    }
    personalizedCombatStatuses.removeWhere(
      (status) =>
          status.kind == PersonalizedCombatStatusKind.tabiTabiShield &&
          expiringSources.contains(status.sourceInstanceId),
    );
  }

  Set<int> pagaspasAffectedHexes(BattleBeingInstance manananggal) {
    final origin = exactHexByBeingInstance[manananggal.instanceId];
    if (origin == null || !HexEngagementRules.isValidHex(origin)) return <int>{};
    return <int>{origin, ...HexEngagementRules.adjacentHexes(origin)};
  }

  int? pagaspasPushDestination({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
  }) {
    if (target.ownerId == attacker.ownerId ||
        target.isDefeated ||
        isForcedMovementImmune(target)) {
      return null;
    }
    final origin = exactHexByBeingInstance[attacker.instanceId];
    final targetHex = exactHexByBeingInstance[target.instanceId];
    if (origin == null || targetHex == null) return null;
    final occupied = exactHexByBeingInstance.entries
        .where((entry) => entry.key != target.instanceId)
        .map((entry) => entry.value)
        .toSet();
    final distance = HexEngagementRules.distance(origin, targetHex);
    final candidates = HexEngagementRules.adjacentHexes(targetHex)
        .where((hex) =>
            !occupied.contains(hex) &&
            HexEngagementRules.distance(origin, hex) == distance + 1)
        .toList()
      ..sort();
    return candidates.isEmpty ? null : candidates.first;
  }

  bool hasPaikotIkot(String instanceId) => personalizedCombatStatuses.any(
        (status) =>
            status.kind == PersonalizedCombatStatusKind.paikotIkot &&
            status.targetInstanceId == instanceId,
      );

  void _removePaikotIkot(String instanceId) {
    personalizedCombatStatuses.removeWhere(
      (status) =>
          status.kind == PersonalizedCombatStatusKind.paikotIkot &&
          status.targetInstanceId == instanceId,
    );
  }

  void advancePersonalizedStatusesForNewRound() {
    final advanced = <PersonalizedCombatStatus>[];
    for (final status in personalizedCombatStatuses) {
      if (status.expiryClock != CombatExpiryClock.roundTransition) {
        advanced.add(status);
        continue;
      }
      final remaining = status.remainingTicks - 1;
      if (remaining > 0) advanced.add(status.withRemainingTicks(remaining));
    }
    personalizedCombatStatuses
      ..clear()
      ..addAll(advanced);
  }

  void _expireSourceTurnStartStatusesForOwner(String ownerId) {
    final ownedIds = activeBeings
        .where((being) => being.ownerId == ownerId)
        .map((being) => being.instanceId)
        .toSet();
    personalizedCombatStatuses.removeWhere((status) =>
        status.expiryClock == CombatExpiryClock.sourceTurnStart &&
        ownedIds.contains(status.sourceInstanceId));
  }

  /// Stable pseudo-random destination used by UI, AI and LAN authority.
  /// Returning one destination prevents peers from rolling independently.
  int? paikotIkotExactDestination(BattleBeingInstance being) {
    if (!hasPaikotIkot(being.instanceId)) return null;
    final origin = exactHexByBeingInstance[being.instanceId];
    if (origin == null) return null;
    final occupied = exactHexByBeingInstance.entries
        .where((entry) => entry.key != being.instanceId)
        .map((entry) => entry.value)
        .toSet();
    final candidates = HexEngagementRules.adjacentHexes(origin)
        .where((hex) => HexEngagementRules.isValidHex(hex) &&
            !occupied.contains(hex))
        .toList()
      ..sort();
    if (candidates.isEmpty) return null;
    final seed = being.instanceId.codeUnits.fold<int>(round, (a, b) => a + b);
    return candidates[seed % candidates.length];
  }

  int? luringSongPullDestination({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
  }) {
    if (attacker.being.id != 'sirena' ||
        attacker.isDefeated ||
        attacker.ownerId == target.ownerId ||
        target.isDefeated ||
        isForcedMovementImmune(target) ||
        isLuringSongOnCooldown(attacker.instanceId)) {
      return null;
    }
    if (!courtDefinition.usesHexEngagement) {
      final distance = engine.zoneDistance(attacker.zoneIndex, target.zoneIndex);
      if (distance < 1 || distance > 2) return null;
      return target.zoneIndex + (attacker.zoneIndex - target.zoneIndex).sign;
    }
    final attackerHex = exactHexByBeingInstance[attacker.instanceId];
    final targetHex = exactHexByBeingInstance[target.instanceId];
    if (attackerHex == null || targetHex == null) return null;
    final distance = HexEngagementRules.distance(attackerHex, targetHex);
    if (distance <= 1 || distance > 3) return null;
    final occupied = <int>{};
    for (final being in activeBeings) {
      if (being.isDefeated || being.instanceId == target.instanceId) continue;
      final hex = exactHexByBeingInstance[being.instanceId];
      if (hex != null) occupied.add(hex);
    }
    final candidates = HexEngagementRules.adjacentHexes(targetHex)
        .where((hex) =>
            !occupied.contains(hex) &&
            HexEngagementRules.distance(hex, attackerHex) == distance - 1)
        .toList()
      ..sort();
    return candidates.isEmpty ? null : candidates.first;
  }

  bool canUseLuringSongOn({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
  }) =>
      luringSongPullDestination(attacker: attacker, target: target) != null;

  /// Tik-tik restores 8 HP only after its attack successfully reaches a
  /// target. Invalid, disabled, repeated, or intercepted attacks never call
  /// this method. The active Being list is authoritative for Local/Wi-Fi
  /// snapshots, so the healed HP synchronizes without a parallel status.
  int _restoreTikTikHealth({
    required BattleBeingInstance attacker,
    required BeingAttack attack,
  }) {
    if (attacker.being.id != 'aswang' || attack.id != 'aswang_pounce') {
      return 0;
    }
    final attackerIndex = activeBeings.indexWhere(
      (being) => being.instanceId == attacker.instanceId,
    );
    if (attackerIndex < 0) return 0;
    final current = activeBeings[attackerIndex];
    if (current.isDefeated) return 0;
    final healedHp = current.hp + 8 > current.maxHp
        ? current.maxHp
        : current.hp + 8;
    final restored = healedHp - current.hp;
    if (restored <= 0) return 0;
    activeBeings[attackerIndex] = current.copyWith(hp: healedHp);
    battleLog.add(
      '${current.being.name} restored $restored HP with Tik-tik.',
    );
    return restored;
  }

  String luringSongUnavailableMessage({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
  }) {
    if (attacker.ownerId == target.ownerId) {
      return 'LURING SONG — ENEMY TARGETS ONLY';
    }
    if (isLuringSongOnCooldown(attacker.instanceId)) {
      return 'LURING SONG — COOLDOWN';
    }
    if (isNakaugatActive(target)) {
      return 'NAKAUGAT — KAPRE CANNOT BE PULLED';
    }
    if (courtDefinition.usesHexEngagement) {
      final attackerHex = exactHexByBeingInstance[attacker.instanceId];
      final targetHex = exactHexByBeingInstance[target.instanceId];
      if (attackerHex == null || targetHex == null) {
        return 'LURING SONG — TARGET POSITION UNAVAILABLE';
      }
      final distance = HexEngagementRules.distance(attackerHex, targetHex);
      if (distance <= 1) {
        return 'LURING SONG BLOCKED — TARGET ALREADY ADJACENT';
      }
      if (distance > 3) {
        return 'LURING SONG — TARGET OUT OF RANGE';
      }
    } else {
      final distance = engine.zoneDistance(attacker.zoneIndex, target.zoneIndex);
      if (distance < 1) {
        return 'LURING SONG BLOCKED — TARGET ALREADY ADJACENT';
      }
      if (distance > 2) {
        return 'LURING SONG — TARGET OUT OF RANGE';
      }
    }
    return 'LURING SONG BLOCKED — NO EMPTY HEX TOWARD SIRENA';
  }

  /// Tae Throw must deny the target's next real attack opportunity. Player B
  /// acts after Player A, so a Player-A target hit during Player B's turn must
  /// carry the status into the following numbered Round.
  int _taeThrowDisableThroughRound(BattleBeingInstance target){
    if(usesAllanDeploymentRules){
      final targetActsLaterThisRound=
          currentPlayerId=='player_a' && target.ownerId=='player_b';
      return targetActsLaterThisRound?round:round+1;
    }
    final targetActionsUsed=target.ownerId=='player_a'
        ?playerAActions
        :playerBActions;
    return targetActionsUsed<maxActionsPerTurn
        ?round
        :round+1;
  }

  int _nextMoveOpportunityRound(BattleBeingInstance target) =>
      _taeThrowDisableThroughRound(target);

  Set<int> punsoAffectedHexes({
    required BattleBeingInstance duwende,
    required int targetHex,
  }) {
    final origin = exactHexByBeingInstance[duwende.instanceId];
    if (origin == null ||
        !HexEngagementRules.isValidHex(origin) ||
        !HexEngagementRules.isValidHex(targetHex)) {
      return <int>{};
    }
    final directionalNeighbors = HexEngagementRules.adjacentHexes(targetHex)
        .where((hex) => hex != origin)
        .toList()
      ..sort((a, b) {
        final distanceOrder = HexEngagementRules.distance(origin, a)
            .compareTo(HexEngagementRules.distance(origin, b));
        return distanceOrder != 0 ? distanceOrder : a.compareTo(b);
      });
    return <int>{targetHex, ...directionalNeighbors.take(2)};
  }

  void setBeingExactHex(String instanceId,int globalHex){
    if(courtDefinition.usesHexEngagement && HexEngagementRules.isValidHex(globalHex)){
      exactHexByBeingInstance[instanceId]=globalHex;
    }
  }

  /// Defeated Beings remain in [activeBeings] for battle history and defeat
  /// presentation, but they no longer occupy Court space. This method is the
  /// authoritative cleanup used by attacks and snapshot migration.
  void releaseDefeatedBeingHexes(){
    final defeatedIds=activeBeings
        .where((being)=>being.isDefeated)
        .map((being)=>being.instanceId)
        .toSet();
    if(defeatedIds.isEmpty)return;
    exactHexByBeingInstance.removeWhere((id,_)=>defeatedIds.contains(id));
    tabiTabiShieldByBeing.removeWhere((id,_)=>defeatedIds.contains(id));
    personalizedCombatStatuses.removeWhere(
      (status)=>defeatedIds.contains(status.targetInstanceId),
    );
    if(defeatedIds.contains(selectedBeingInstanceId)){
      selectedBeingInstanceId=null;
      selectedAttackId=null;
    }
    if(defeatedIds.contains(selectedTargetInstanceId)){
      selectedTargetInstanceId=null;
    }
  }

  Set<AffinityType> affinitiesForBeingPosition(BattleBeingInstance being){
    final exactHex=exactHexByBeingInstance[being.instanceId];
    if(courtDefinition.usesHexEngagement && exactHex!=null){
      return affinitiesAtHex(exactHex);
    }
    final affinities = <AffinityType>{
      ...courtDefinition.zones[being.zoneIndex].effectiveAffinities,
    };
    if (temporaryWaterHexes.any((hex) => hex ~/ 6 == being.zoneIndex)) {
      affinities.add(AffinityType.water);
    }
    return affinities;
  }

  bool isAmoyDugoActive(BattleBeingInstance being) {
    if (being.being.id != 'aswang' || being.isDefeated) return false;
    final affinities = affinitiesForBeingPosition(being);
    return affinities.contains(AffinityType.village) ||
        affinities.contains(AffinityType.forest);
  }

  int amoyDugoBonusFor({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
  }) {
    if (!isAmoyDugoActive(attacker) ||
        attacker.ownerId == target.ownerId ||
        target.isDefeated ||
        target.hp >= target.maxHp) {
      return 0;
    }
    return 8;
  }

  bool isLigawNaLandasActive(BattleBeingInstance being) =>
      being.being.id == 'tikbalang' &&
      !being.isDefeated &&
      affinitiesForBeingPosition(being).contains(AffinityType.forest);

  int ligawNaLandasBonusFor({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
    required BeingAttack attack,
  }) => attack.id == 'tikbalang_wild_kick' &&
          target.ownerId != attacker.ownerId &&
          !target.isDefeated &&
          hasPaikotIkot(target.instanceId) &&
          isLigawNaLandasActive(attacker)
      ? 12
      : 0;

  bool isPitikBatoAffinityActive(BattleBeingInstance being) {
    if (being.being.id != 'duwende' || being.isDefeated) return false;
    final affinities = affinitiesForBeingPosition(being);
    return affinities.contains(AffinityType.village) ||
        affinities.contains(AffinityType.forest);
  }

  int pitikBatoAffinityBonusFor({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
    required BeingAttack attack,
  }) => attack.id == 'duwende_stone_toss' &&
          target.ownerId != attacker.ownerId &&
          !target.isDefeated &&
          isPitikBatoAffinityActive(attacker)
      ? 6
      : 0;

  bool isNakaugatActive(BattleBeingInstance being) =>
      being.being.id == 'kapre' &&
      !being.isDefeated &&
      affinitiesForBeingPosition(being).contains(AffinityType.forest);

  bool isForcedMovementImmune(BattleBeingInstance being) =>
      isNakaugatActive(being);

  Set<int> hampasAffectedHexes(
    BattleBeingInstance kapre,
    int targetHex,
  ) {
    final origin = exactHexByBeingInstance[kapre.instanceId];
    if (origin == null ||
        !HexEngagementRules.isValidHex(origin) ||
        !HexEngagementRules.isValidHex(targetHex) ||
        !HexEngagementRules.adjacentHexes(origin).contains(targetHex)) {
      return <int>{};
    }
    final originNeighbors = HexEngagementRules.adjacentHexes(origin).toSet();
    final targetNeighbors = HexEngagementRules.adjacentHexes(targetHex).toSet();
    return <int>{
      targetHex,
      ...originNeighbors.intersection(targetNeighbors),
    };
  }

  Set<int> hampasTowardPlayerHexes(
    BattleBeingInstance kapre,
    String playerId,
  ) {
    final origin = exactHexByBeingInstance[kapre.instanceId];
    if (origin == null) return <int>{};
    final edgeColumn = playerId == 'player_a' ? 0 : 9;
    final candidates = HexEngagementRules.adjacentHexes(origin).toList()..sort();
    for (final targetHex in candidates) {
      final affected = hampasAffectedHexes(kapre, targetHex);
      if (affected.any(
        (hex) => HexEngagementRules.coordinates(hex).$2 == edgeColumn,
      )) {
        return affected;
      }
    }
    return <int>{};
  }

  Set<int> get usokHexes => <int>{
        for (final effect in temporaryTerrainEffects)
          if (effect.kind == TemporaryTerrainKind.kapreUsok) ...effect.hexes,
      };

  bool hasActiveUsokForOwner(String ownerId) => temporaryTerrainEffects.any(
        (effect) =>
            effect.kind == TemporaryTerrainKind.kapreUsok &&
            effect.ownerId == ownerId,
      );

  bool isAttackSuppressedByUsok({
    required BattleBeingInstance attacker,
    required BeingAttack attack,
  }) {
    if (attacker.being.id == 'kapre' || attack.range == AttackRange.melee) {
      return false;
    }
    final hex = exactHexByBeingInstance[attacker.instanceId];
    if (hex == null) return false;
    return temporaryTerrainEffects.any(
      (effect) =>
          effect.kind == TemporaryTerrainKind.kapreUsok &&
          effect.ownerId != attacker.ownerId &&
          effect.hexes.contains(hex),
    );
  }

  int? sipaPushDestination({
    required BattleBeingInstance attacker,
    required BattleBeingInstance target,
  }) {
    if (attacker.being.id != 'tikbalang' ||
        attacker.ownerId == target.ownerId ||
        target.isDefeated ||
        isForcedMovementImmune(target)) {
      return null;
    }
    if (!courtDefinition.usesHexEngagement) {
      final direction = (target.zoneIndex - attacker.zoneIndex).sign;
      if (direction == 0) return null;
      final destination = target.zoneIndex + direction;
      return destination >= 0 && destination < 5 ? destination : null;
    }
    final attackerHex = exactHexByBeingInstance[attacker.instanceId];
    final targetHex = exactHexByBeingInstance[target.instanceId];
    if (attackerHex == null || targetHex == null) return null;
    final currentDistance = HexEngagementRules.distance(attackerHex, targetHex);
    final occupied = exactHexByBeingInstance.entries
        .where((entry) => entry.key != target.instanceId)
        .map((entry) => entry.value)
        .toSet();
    final candidates = HexEngagementRules.adjacentHexes(targetHex)
        .where((hex) =>
            !occupied.contains(hex) &&
            HexEngagementRules.distance(attackerHex, hex) ==
                currentDistance + 1)
        .toList()
      ..sort();
    return candidates.isEmpty ? null : candidates.first;
  }

  Set<int> get temporaryWaterHexes => <int>{
        for (final effect in temporaryTerrainEffects)
          if (effect.kind == TemporaryTerrainKind.flashFloodWater)
            ...effect.hexes,
      };

  Set<AffinityType> affinitiesAtHex(int globalHex) => <AffinityType>{
        ...CourtExactHexTerrainResolver.baseAffinitiesAt(
          court: courtDefinition,
          globalHex: globalHex,
        ),
        if (temporaryWaterHexes.contains(globalHex)) AffinityType.water,
      };

  bool hasActiveFlashFlood(String sirenaInstanceId) =>
      temporaryTerrainEffects.any(
        (effect) =>
            effect.kind == TemporaryTerrainKind.flashFloodWater &&
            effect.sourceInstanceId == sirenaInstanceId,
      );

  bool isSirenaWaterTravelActive(BattleBeingInstance being) {
    final origin = exactHexByBeingInstance[being.instanceId];
    return origin != null &&
        CourtExactHexTerrainResolver.sirenaWaterTravelIsActive(
          court: courtDefinition,
          beingId: being.being.id,
          origin: origin,
          temporaryWaterHexes: temporaryWaterHexes,
        );
  }

  void advanceTemporaryTerrainForNewRound() {
    final retained = <TemporaryTerrainEffect>[];
    for (final effect in temporaryTerrainEffects) {
      if (effect.expiryClock != CombatExpiryClock.roundTransition) {
        retained.add(effect);
        continue;
      }
      final remaining = effect.remainingTicks - 1;
      if (remaining > 0) retained.add(effect.withRemainingTicks(remaining));
    }
    temporaryTerrainEffects
      ..clear()
      ..addAll(retained);
  }

  bool hasTiyanakCryAccess(String playerId, int zoneIndex) =>
      tiyanakCryTurnByPlayer[playerId] == turnSequence &&
      tiyanakCryZoneByPlayer[playerId] == zoneIndex;

  /// Court 15 uses exact hexes rather than zone membership. This exposes the
  /// same short-lived Cry state without making the presentation infer a zone.
  bool hasActiveTiyanakCry(String playerId) =>
      tiyanakCryTurnByPlayer[playerId] == turnSequence;

  bool isTiyanakAllyZone(BattleBeingInstance being, int zoneIndex) =>
      being.being.id == 'tiyanak' &&
      activeBeings.any((ally) => ally.ownerId == being.ownerId && ally.instanceId != being.instanceId && !ally.isDefeated && ally.zoneIndex == zoneIndex);

  bool canSelectedBeingUseSpecialZoneMove(int zoneIndex) {
    final being = selectedBeing;
    if (being == null || being.ownerId != currentPlayerId) return false;
    if (zoneIndex < 0 || zoneIndex >= 5 || zoneIndex == being.zoneIndex) return false;
    return isTiyanakAllyZone(being, zoneIndex) || hasTiyanakCryAccess(being.ownerId, zoneIndex);
  }

  final List<DeployedTrapInstance> deployedTraps = [];
  final Set<String> disabledTrapInstanceIds = <String>{};

  void _applyRuntimeInitialEnergy() {
    final rules = effectiveRuntimeRules;
    if (rules == null) return;
    playerAAllanEnergy = rules.initialEnergy;
    playerBAllanEnergy = rules.initialEnergy;
  }

int playerAAllanEnergy = 3;
  int playerBAllanEnergy = 3;

  String? pendingTriggeredTrapInstanceId;
  String? pendingTriggeredByBeingInstanceId;

  DeployedTrapInstance? get pendingDeployedTrap {
    final trapId = pendingTriggeredTrapInstanceId;
    if (trapId == null) return null;
    for (final trap in deployedTraps) {
      if (trap.instanceId == trapId) return trap;
    }
    return null;
  }

  BattleBeingInstance? get pendingTrapTriggerBeing {
    final beingId = pendingTriggeredByBeingInstanceId;
    if (beingId == null) return null;
    for (final being in activeBeings) {
      if (being.instanceId == beingId) return being;
    }
    return null;
  }

  bool get hasPendingManualDeployedTrap =>
      pendingDeployedTrap?.trap.triggerMode == TrapTriggerMode.manualConfirm;
  String? pendingReactiveTrapId;
  String? selectedTrapId;
  String? pendingDirectAttackTargetPlayerId;
  String? pendingDirectAttackAttackerInstanceId;
  String? pendingDirectAttackAttackId;

  final Set<String> playerAUsedBeingIds = {};
  final Set<String> playerBUsedBeingIds = {};

  String? selectedBeingInstanceId;
  String? selectedCoinBeingId;
  String? selectedTargetInstanceId;
  String? selectedAttackId;
  int? selectedTargetZoneIndex;
  int? selectedTargetHexIndex;
  String? selectedTargetPlayerId;
  String? lastSuccessfulAttackerA;
  String? lastSuccessfulAttackerB;

  final List<String> battleLog = [
    'Dula Zero M3 started.',
    'Maya acts first for this prototype.',
  ];

  Map<String,int> beingTrayFor(String playerId)=>playerId=='player_a'
      ? playerABeingTrayQuantities:playerBBeingTrayQuantities;
  Map<String,int> trapTrayFor(String playerId)=>playerId=='player_a'
      ? playerATrapTrayQuantities:playerBTrapTrayQuantities;
  Map<String,int> powerTrayFor(String playerId)=>playerId=='player_a'
      ? playerAPowerTrayQuantities:playerBPowerTrayQuantities;

  List<Being> get loadout => beingTrayFor(currentPlayerId).isEmpty
      ? prototypeBeings
      : prototypeBeings
          .where((being) => (beingTrayFor(currentPlayerId)[being.id] ?? 0) > 0)
          .toList(growable: false);

  int beingCopiesRemaining(String playerId, String beingId) {
    final tray=beingTrayFor(playerId);
    final total = tray.isEmpty ? 1 : (tray[beingId] ?? 0);
    final used = playerId == 'player_a' ? playerABeingCopiesUsed : playerBBeingCopiesUsed;
    return (total - (used[beingId] ?? 0)).clamp(0, total);
  }

  int trapCopiesRemaining(String playerId, String trapId) {
    final tray=trapTrayFor(playerId);
    final total = tray.isEmpty ? 99 : (tray[trapId] ?? 0);
    final used = playerId == 'player_a' ? playerATrapCopiesUsed : playerBTrapCopiesUsed;
    return (total - (used[trapId] ?? 0)).clamp(0, total);
  }

  int powerCopiesRemaining(String playerId, String powerId) {
    final tray=powerTrayFor(playerId);
    final total = tray.isEmpty ? 0 : (tray[powerId] ?? 0);
    final used = playerId == 'player_a' ? playerAPowerCopiesUsed : playerBPowerCopiesUsed;
    return (total - (used[powerId] ?? 0)).clamp(0, total);
  }

  Iterable<String> beingIdsConfiguredFor(String playerId) {
    final tray = beingTrayFor(playerId);
    return tray.isEmpty
        ? prototypeBeings.map((being) => being.id)
        : tray.entries
            .where((entry) => entry.value > 0)
            .map((entry) => entry.key);
  }

  bool hasLivingDeployedBeing(String playerId) => activeBeings.any(
        (being) => being.ownerId == playerId && !being.isDefeated,
      );

  bool hasUnusedBeingReserve(String playerId) => beingIdsConfiguredFor(
        playerId,
      ).any((id) => beingCopiesRemaining(playerId, id) > 0);

  bool isBeingForceEliminated(String playerId) =>
      !hasLivingDeployedBeing(playerId) && !hasUnusedBeingReserve(playerId);

  /// Diagnostic used by Court 15, AI, and future UI enforcement. It does not
  /// alter PASS in this compatibility milestone.
  bool mustSummonAtNextLegalOpportunity(String playerId) {
    if (matchOver || hasLivingDeployedBeing(playerId)) return false;
    final availableCharge = usesAllanDeploymentRules
        ? allanEnergyFor(playerId)
        : playerId == 'player_a'
            ? playerACharge
            : playerBCharge;
    final affordableReserve = prototypeBeings.any(
      (being) => beingCopiesRemaining(playerId, being.id) > 0 &&
          being.chargeCost <= availableCharge,
    );
    if (!affordableReserve) return false;
    if (!courtDefinition.usesHexEngagement) return true;
    final occupied = <int>{
      for (final being in activeBeings)
        if (!being.isDefeated &&
            exactHexByBeingInstance[being.instanceId] != null)
          exactHexByBeingInstance[being.instanceId]!,
    };
    final homeZone = homeZoneIndexFor(playerId);
    return List<int>.generate(HexEngagementRules.hexCount, (index) => index)
        .any((hex) => hex ~/ 6 == homeZone && !occupied.contains(hex));
  }

  bool evaluateBeingEliminationVictory(){
    if(!beingEliminationVictoryEnabled || matchOver ||
        hasPendingManualDeployedTrap || hasPendingReactiveInterception){
      return false;
    }
    final a=isBeingForceEliminated('player_a');
    final b=isBeingForceEliminated('player_b');
    if(!a && !b)return false;
    matchOver=true;
    winnerPlayerId=a&&b?'draw':a?'player_b':'player_a';
    _clearActionSelection();
    battleLog.add(a&&b?'Both forces were exhausted. The Dula is a draw.':'${winnerPlayerName!} wins by Being elimination.');
    return true;
  }

  bool isTrapDisabled(String instanceId) => disabledTrapInstanceIds.contains(instanceId);

  M3ActionResult activateIpoIpo() {
    if (matchOver) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Match is already over.');
    }
    if (isSetupRound) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Power Coins cannot be activated during deployment.');
    }
    if (powerCopiesRemaining(currentPlayerId, 'ipo_ipo') <= 0) {
      return const M3ActionResult(M3ActionResultType.illegal, 'No Ipo-ipo remains in the Battle Tray.');
    }
    final power = prototypePowers.firstWhere((item) => item.id == 'ipo_ipo');
    if (currentCharge < power.allanCost) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Ipo-ipo requires 4 ALN.');
    }

    final ownerId = currentPlayerId;
    _spendAllanEnergy(ownerId, power.allanCost);
    final used = ownerId == 'player_a' ? playerAPowerCopiesUsed : playerBPowerCopiesUsed;
    used['ipo_ipo'] = (used['ipo_ipo'] ?? 0) + 1;

    final previousExactHexes =
        Map<String, int>.from(exactHexByBeingInstance);
    final relocatedHexes = <String, int>{};
    final occupiedHomeHexes = <int>{};

    for (var index = 0; index < activeBeings.length; index++) {
      final being = activeBeings[index];
      if (being.isDefeated) continue;

      final homeZone = homeZoneIndexFor(being.ownerId);
      activeBeings[index] = being.copyWith(zoneIndex: homeZone);

      if (courtDefinition.usesHexEngagement) {
        final preferredLocal =
            (previousExactHexes[being.instanceId] ?? homeZone * 6) % 6;
        final localCandidates = <int>[
          preferredLocal,
          for (var local = 0; local < 6; local++)
            if (local != preferredLocal) local,
        ];
        final local = localCandidates.firstWhere(
          (candidate) =>
              !occupiedHomeHexes.contains(homeZone * 6 + candidate),
          orElse: () => preferredLocal,
        );
        final destinationHex = homeZone * 6 + local;
        occupiedHomeHexes.add(destinationHex);
        relocatedHexes[being.instanceId] = destinationHex;
      }
    }

    if (courtDefinition.usesHexEngagement) {
      for (final entry in relocatedHexes.entries) {
        exactHexByBeingInstance[entry.key] = entry.value;
      }
    }

    disabledTrapInstanceIds.addAll(deployedTraps.map((trap) => trap.instanceId));
    _clearPendingTrapTrigger();
    battleLog.add('IPO-IPO · Every Being returned Home; all deployed Traps were permanently disabled.');
    _consumeActionAndAdvance();
    return const M3ActionResult(M3ActionResultType.success, 'Ipo-ipo swept across the Court.');
  }

  List<TrapCoinDefinition> get battleTraps => trapTrayQuantities.isEmpty
      ? prototypeTraps
      : prototypeTraps
          .where((trap) => (trapTrayQuantities[trap.id] ?? 0) > 0)
          .toList(growable: false);
  bool get isPlayerATurn => currentPlayerId == 'player_a';
  int get currentCharge => usesAllanDeploymentRules
      ? allanEnergyFor(currentPlayerId)
      : (isPlayerATurn ? playerACharge : playerBCharge);
  int get maxActionsPerTurn =>
      effectiveRuntimeRules?.maxActionsPerTurn ??
      DulaEngine.maxActionsPerPlayerPerRound;
  int get devInitialEnergy => effectiveRuntimeRules?.initialEnergy ?? 3;
  int get devEnergyGainPerRound =>
      effectiveRuntimeRules?.energyGainPerRound ?? 1;

int get currentActionsUsed => isPlayerATurn ? playerAActions : playerBActions;
  int get currentActionsRemaining =>
      maxActionsPerTurn - currentActionsUsed;
  String get currentPlayerName => isPlayerATurn ? 'Maya' : 'Diego';
  String get opponentPlayerId =>
      currentPlayerId == 'player_a' ? 'player_b' : 'player_a';
  String get opponentPlayerName =>
      opponentPlayerId == 'player_a' ? 'Maya' : 'Diego';

  int lifeFor(String playerId) =>
      playerId == 'player_a' ? playerALife : playerBLife;

  int hudAllanFor(String playerId) => allanEnergyFor(playerId);

  int allanEnergyFor(String playerId) =>
      playerId == 'player_a' ? playerAAllanEnergy : playerBAllanEnergy;

  void _spendAllanEnergy(String playerId, int amount) {
    if (playerId == 'player_a') {
      playerAAllanEnergy = (playerAAllanEnergy - amount).clamp(0, 99);
    } else {
      playerBAllanEnergy = (playerBAllanEnergy - amount).clamp(0, 99);
    }
  }

  List<DeployedTrapInstance> deployedTrapsFor(String playerId) =>
      deployedTraps.where((trap) => trap.ownerId == playerId).toList(growable: false);

  DeployedTrapInstance? deployedTrapFor(String playerId) {
    for (final trap in deployedTraps) {
      if (trap.ownerId == playerId) return trap;
    }
    return null;
  }

  bool canDeployTrap({
    required String playerId,
    required TrapCoinDefinition trap,
    required int zoneIndex,
    int? globalHex,
  }) {
    if (matchOver || !trap.canDeploy) return false;
    final legalTerritory = playerId == 'player_a'
        ? zoneIndex == 0 || zoneIndex == 1
        : zoneIndex == 3 || zoneIndex == 4;
    if (!legalTerritory) return false;
    // New Court exact-hex deployment may share a Zone with Beings; only the
    // exact occupied hex is illegal. Legacy zone-only deployment keeps the
    // old enemy-occupancy guard.
    if (globalHex == null && activeBeings.any((being) =>
        being.zoneIndex == zoneIndex && being.ownerId != playerId)) {
      return false;
    }

    final ownedDeployedTraps = deployedTrapsFor(playerId);
    if (ownedDeployedTraps.length >= 2) return false;
    if (globalHex == null) {
      if (ownedDeployedTraps.any((item) => item.globalHex == null && item.zoneIndex == zoneIndex)) {
        return false;
      }
    } else if (ownedDeployedTraps.any((item) => item.globalHex == globalHex)) {
      return false;
    }

    final cost = trap.deploymentCost;
    if (cost.type == TrapCostType.allanEnergy &&
        allanEnergyFor(playerId) < cost.amount) {
      return false;
    }
    return true;
  }

  M3ActionResult deployTrap({
    required String playerId,
    required TrapCoinDefinition trap,
    required int zoneIndex,
    int? globalHex,
  }) {
    if (trapCopiesRemaining(playerId, trap.id) <= 0) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'No copies of that Trap Coin remain in this battle.',
      );
    }
    final cost = trap.deploymentCost;
    if (cost.type == TrapCostType.allanEnergy &&
        allanEnergyFor(playerId) < cost.amount) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Not Enough ALN');
    }
    if (globalHex == null && activeBeings.any((being) =>
        being.zoneIndex == zoneIndex && being.ownerId != playerId)) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Enemy Occupies Zone');
    }
    if (!canDeployTrap(playerId: playerId, trap: trap, zoneIndex: zoneIndex, globalHex: globalHex)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Trap cannot be deployed there.',
      );
    }
    if (cost.type == TrapCostType.allanEnergy) {
      _spendAllanEnergy(playerId, cost.amount);
    }

    deployedTraps.add(
      DeployedTrapInstance(
        instanceId: '${playerId}_${trap.id}_${round}_${deployedTraps.length}',
        ownerId: playerId,
        trap: trap,
        zoneIndex: zoneIndex,
        globalHex: globalHex,
      ),
    );

    final trapUsed = playerId == 'player_a'
        ? playerATrapCopiesUsed
        : playerBTrapCopiesUsed;
    trapUsed[trap.id] = (trapUsed[trap.id] ?? 0) + 1;

    battleLog.add(
      '${playerId == 'player_a' ? 'Maya' : 'Diego'} deployed ${trap.name} '
      '${globalHex == null ? 'in Zone ${zoneIndex + 1}.' : 'on a hidden Court hex.'}',
    );

    return M3ActionResult(
      M3ActionResultType.success,
      '${trap.name} deployed.',
    );
  }

  bool enemyEntryTriggersTrap(BattleBeingInstance enteringBeing) {
    final trap = deployedTraps.where(
      (item) =>
          !disabledTrapInstanceIds.contains(item.instanceId) &&
          item.globalHex == null &&
          item.trap.id != 'snare_wire' &&
          item.zoneIndex == enteringBeing.zoneIndex &&
          item.ownerId != enteringBeing.ownerId &&
          item.trap.eventType == TrapEventType.entry,
    ).cast<DeployedTrapInstance?>().firstWhere(
      (item) => item != null,
      orElse: () => null,
    );

    if (trap == null) return false;

    pendingTriggeredTrapInstanceId = trap.instanceId;
    pendingTriggeredByBeingInstanceId = enteringBeing.instanceId;

    if (trap.trap.triggerMode == TrapTriggerMode.automatic) {
      _resolveAutomaticDeployedTrap(trap, enteringBeing);
    }

    return true;
  }

  DeployedTrapInstance? attackTrapFor(BattleBeingInstance attacker) {
    for (final trap in deployedTraps) {
      if (disabledTrapInstanceIds.contains(trap.instanceId)) continue;
      if (trap.globalHex == null &&
          trap.ownerId != attacker.ownerId &&
          trap.zoneIndex == attacker.zoneIndex &&
          trap.trap.eventType == TrapEventType.attack) {
        return trap;
      }
    }
    return null;
  }


  /// B2.43 exact-hex deployment entry point used by the New Court.
  M3ActionResult deploySelectedTrapAtHex(int globalHex) {
    final trap = selectedTrap;
    if (trap == null) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Select a Trap Coin first.');
    }
    final zoneIndex = globalHex ~/ 6;
    final result = deployTrap(
      playerId: currentPlayerId,
      trap: trap,
      zoneIndex: zoneIndex,
      globalHex: globalHex,
    );
    if (result.ok) selectedTrapId = null;
    return result;
  }

  bool isLegalTrapDeploymentHex(int globalHex, {Set<int> occupiedHexes = const <int>{}}) {
    final trap = selectedTrap;
    if (trap == null || occupiedHexes.contains(globalHex)) return false;
    return canDeployTrap(
      playerId: currentPlayerId,
      trap: trap,
      zoneIndex: globalHex ~/ 6,
      globalHex: globalHex,
    );
  }

  /// Returns true when an exact-hex Trap actually creates an activation event.
  /// Snare Wire triggers on friend or foe and resolves immediately. The
  /// Ipo-ipo branch exists only to finish a loaded pre-migration battle.
  bool exactHexEntryTriggersTrap(BattleBeingInstance enteringBeing, int globalHex, {int? triggerRound}) {
    DeployedTrapInstance? candidate;
    for (final item in deployedTraps) {
      if (disabledTrapInstanceIds.contains(item.instanceId)) continue;
      if (item.globalHex != globalHex || item.trap.eventType != TrapEventType.entry) continue;
      if (item.trap.id == 'snare_wire') {
        candidate = item;
        break;
      }
      if (item.trap.id == 'ipo_ipo' && item.ownerId != enteringBeing.ownerId) {
        candidate = item;
        break;
      }
    }
    if (candidate == null) return false;

    pendingTriggeredTrapInstanceId = candidate.instanceId;
    pendingTriggeredByBeingInstanceId = enteringBeing.instanceId;

    if (candidate.trap.id == 'snare_wire') {
      // Triggering movement is already spent. Disable MOVE for the next full
      // round in which this Being would otherwise be allowed to move.
      final triggeredOnRound = triggerRound ?? round;
      // B2.52: Snare is two-phase. The triggering Being cannot ATTACK for
      // the remainder of this Round, then cannot MOVE through the next Round.
      attackDisabledThroughRoundByBeing[enteringBeing.instanceId] = triggeredOnRound;
      movementDisabledThroughRoundByBeing[enteringBeing.instanceId] = triggeredOnRound + 1;
      battleLog.add('TRAP ACTIVATED — SNARE WIRE · ATTACK disabled this Round; MOVE disabled next Round.');
      _clearPendingTrapTrigger();
      deployedTraps.removeWhere((item) => item.instanceId == candidate!.instanceId);
      return true;
    }

    battleLog.add('Legacy hidden Ipo-ipo trigger opportunity opened for its owner.');
    return true;
  }

  M3ActionResult acceptPendingDeployedTrap() {
    final trapId = pendingTriggeredTrapInstanceId;
    if (trapId == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'No manual Trap is pending.',
      );
    }

    final trap = deployedTraps.firstWhere(
      (item) => item.instanceId == trapId,
    );

    if (trap.trap.triggerMode != TrapTriggerMode.manualConfirm) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'That Trap resolves automatically.',
      );
    }

    battleLog.add('${trap.trap.name} activated on its exact hex.');
    _clearPendingTrapTrigger();

    if (!trap.trap.persistentAfterTrigger) {
      deployedTraps.removeWhere((item) => item.instanceId == trap.instanceId);
    }

    return M3ActionResult(
      M3ActionResultType.success,
      '${trap.trap.name} activated.',
    );
  }

  M3ActionResult declinePendingDeployedTrap() {
    final trapId = pendingTriggeredTrapInstanceId;
    if (trapId == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'No manual Trap is pending.',
      );
    }

    final trap = deployedTraps.firstWhere(
      (item) => item.instanceId == trapId,
    );

    battleLog.add('${trap.trap.name} trigger declined.');
    _clearPendingTrapTrigger();

    // Manual traps remain deployed after DECLINE by default.
    return M3ActionResult(
      M3ActionResultType.success,
      '${trap.trap.name} remains deployed.',
    );
  }

  void _resolveAutomaticDeployedTrap(
    DeployedTrapInstance trap,
    BattleBeingInstance enteringBeing,
  ) {
    battleLog.add(
      '${trap.trap.name} automatically triggered by '
      '${enteringBeing.being.name}.',
    );

    _clearPendingTrapTrigger();

    if (!trap.trap.persistentAfterTrigger) {
      deployedTraps.removeWhere((item) => item.instanceId == trap.instanceId);
    }
  }

  void _clearPendingTrapTrigger() {
    pendingTriggeredTrapInstanceId = null;
    pendingTriggeredByBeingInstanceId = null;
  }

  void clearAllDeployedTrapsByTeleport() {
    if (deployedTraps.isEmpty) return;
    deployedTraps.clear();
    _clearPendingTrapTrigger();
    battleLog.add('Teleport cleared all deployed Traps.');
  }


  String? get winnerPlayerName => winnerPlayerId == null
      ? null
      : winnerPlayerId == 'player_a'
          ? 'Maya'
          : 'Diego';

  int homeZoneIndexFor(String playerId) => playerId == 'player_a' ? 0 : 4;

  Set<String> usedCoinsFor(String playerId) =>
      playerId == 'player_a' ? playerAUsedBeingIds : playerBUsedBeingIds;

  int chargeFor(String playerId) => usesAllanDeploymentRules
      ? allanEnergyFor(playerId)
      : (playerId == 'player_a' ? playerACharge : playerBCharge);

  List<BattleBeingInstance> beingsForPlayer(String playerId) => activeBeings
      .where((b) => b.ownerId == playerId && !b.isDefeated)
      .toList(growable: false);

  BattleBeingInstance? get selectedBeing {
    final id = selectedBeingInstanceId;
    if (id == null) return null;
    for (final being in activeBeings) {
      if (being.instanceId == id && !being.isDefeated) return being;
    }
    return null;
  }

  BattleBeingInstance? get selectedTarget {
    final id = selectedTargetInstanceId;
    if (id == null) return null;
    for (final being in activeBeings) {
      if (being.instanceId == id && !being.isDefeated) return being;
    }
    return null;
  }

  Being? get selectedCoinBeing {
    final id = selectedCoinBeingId;
    if (id == null) return null;
    for (final being in loadout) {
      if (being.id == id) return being;
    }
    return null;
  }

  BeingCombatProfile? get selectedCombatProfile {
    final being = selectedBeing;
    if (being == null) return null;
    return combatProfileFor(being.being.id);
  }


  BeingAttack? get selectedAttack {
    final profile = selectedCombatProfile;
    if (profile == null || selectedAttackId == null) return null;
    for (final attack in profile.attacks) {
      if (attack.id == selectedAttackId) return attack;
    }
    return null;
  }

  void selectAttack(BeingAttack attack) {
    if (matchOver) return;
    final profile = selectedCombatProfile;
    if (profile == null) return;
    if (!profile.attacks.any((candidate) => candidate.id == attack.id)) return;
    selectedAttackId = attack.id;
    selectedTargetInstanceId = null;
    selectedTargetZoneIndex = null;
    selectedTargetHexIndex = null;
    selectedTargetPlayerId = null;
  }

  void selectCoin(Being being) {
    selectedCoinBeingId = selectedCoinBeingId == being.id ? null : being.id;
    selectedBeingInstanceId = null;
    selectedTargetInstanceId = null;
    selectedAttackId = null;
    selectedTargetZoneIndex = null;
    selectedTargetHexIndex = null;
    selectedTargetPlayerId = null;
  }

  void selectBattleBeing(BattleBeingInstance being) {
    if (matchOver) return;
    selectedTrapId = null;
    if (being.ownerId == currentPlayerId) {
      selectedBeingInstanceId =
          selectedBeingInstanceId == being.instanceId ? null : being.instanceId;
      selectedTargetInstanceId = null;
      selectedCoinBeingId = null;
      selectedAttackId = null;
      selectedTargetZoneIndex = null;
      selectedTargetHexIndex = null;
      selectedTargetPlayerId = null;
      return;
    }

    if (selectedBeing == null) return;
    final chosenAttack = selectedAttack;

    // M4.3: for an AOE attack, tapping an eligible enemy Being uses
    // that Being's current tactical zone as the AOE center.
    if (selectedAttackIsAoe) {
      if(courtDefinition.usesHexEngagement){
        final targetHex=exactHexByBeingInstance[being.instanceId];
        if(targetHex!=null && isLegalTargetHex(targetHex)){
          selectedTargetHexIndex=targetHex;
          selectedTargetZoneIndex=being.zoneIndex;
          selectedTargetInstanceId=null;
          selectedTargetPlayerId=null;
        }
        return;
      }
      if (isLegalTargetZone(being.zoneIndex)) {
        selectedTargetZoneIndex = being.zoneIndex;
        selectedTargetInstanceId = null;
        selectedTargetPlayerId = null;
      }
      return;
    }

    if (isBalatKayoActive(being.instanceId) &&
        chosenAttack?.id != 'sirena_luring_song') {
      return;
    }

    selectedTargetInstanceId =
        selectedTargetInstanceId == being.instanceId ? null : being.instanceId;
    selectedTargetPlayerId = null;
  }


  bool hasHomeGuard(String playerId) {
    final homeZone = homeZoneIndexFor(playerId);
    return activeBeings.any(
      (being) =>
          being.ownerId == playerId &&
          being.zoneIndex == homeZone &&
          !being.isDefeated,
    );
  }

  List<BattleBeingInstance> homeGuardsFor(String playerId) {
    final homeZone = homeZoneIndexFor(playerId);
    return activeBeings
        .where(
          (being) =>
              being.ownerId == playerId &&
              being.zoneIndex == homeZone &&
              !being.isDefeated,
        )
        .toList(growable: false);
  }

  bool canBeingDirectlyAttackPlayer({
    required BattleBeingInstance attacker,
    required String playerId,
    required BeingAttack attack,
    int? attackerGlobalHex,
  }) {
    if(attacker.ownerId==playerId || attacker.isDefeated ||
        isAttackSuppressedByUsok(attacker: attacker, attack: attack)) {
      return false;
    }
    if (!canUseManananggalAttack(attacker, attack)) return false;
    if (attacker.being.id == 'manananggal' &&
        attack.id != 'manananggal_talon_slash') {
      return false;
    }
    if(attack.id=='sirena_luring_song' ||
        attack.id=='tikbalang_lost_trail') {
      return false;
    }
    if(courtDefinition.usesHexEngagement){
      if (attack.id == 'kapre_heavy_strike') {
        return hampasTowardPlayerHexes(attacker, playerId).isNotEmpty;
      }
      return attackerGlobalHex!=null && HexEngagementRules.canDirectlyAttackPlayer(
        attackerHex:attackerGlobalHex,
        targetPlayerId:playerId,
        attack:attack,
      );
    }
    return engine.canDirectlyReachPlayer(
      attacker:attacker,
      targetPlayerId:playerId,
      attack:attack,
    );
  }

  bool canSelectedAttackTargetPlayer(String playerId,{int? attackerGlobalHex}) {
    final attacker = selectedBeing;
    final attack = selectedAttack;
    if (attacker == null || attack == null) return false;
    if (!canUseManananggalAttack(attacker, attack)) return false;
    if (playerId != opponentPlayerId) return false;

    // Default Home Guard rule: only the defending Player's own active Beings
    // in HOME count as guards. Enemy invaders never protect the Player.
    if (hasHomeGuard(playerId) && attack.id != 'kapre_heavy_strike') {
      return false;
    }

    return canBeingDirectlyAttackPlayer(
      attacker: attacker,
      playerId: playerId,
      attack: attack,
      attackerGlobalHex:attackerGlobalHex,
    );
  }

  void selectTargetPlayer(String playerId,{int? attackerGlobalHex}) {
    if (matchOver) return;
    if (!canSelectedAttackTargetPlayer(playerId,attackerGlobalHex:attackerGlobalHex)) return;

    selectedTargetInstanceId = null;
    selectedTargetHexIndex = null;
    selectedTargetPlayerId =
        selectedTargetPlayerId == playerId ? null : playerId;

    // An AOE aimed at the Player means their HOME is the primary selected area.
    if (selectedAttackIsAoe) {
      selectedTargetZoneIndex = homeZoneIndexFor(playerId);
    } else {
      selectedTargetZoneIndex = null;
    }
  }

  bool isLegalTarget(BattleBeingInstance target) {
    final attacker = selectedBeing;
    final attack = selectedAttack;
    if (attacker == null || attack == null) return false;
    if (isBalatKayoActive(target.instanceId) &&
        attack.id != 'sirena_luring_song') {
      return false;
    }
    if (isAttackSuppressedByUsok(attacker: attacker, attack: attack)) {
      return false;
    }
    if (attack.id == 'sirena_luring_song') {
      return canUseLuringSongOn(attacker: attacker, target: target);
    }
    return engine.canAttackBeing(
      attacker: attacker,
      target: target,
      attack: attack,
    );
  }

  bool canMoveDistance({
    required bool forward,
    required int distance,
  }) {
    final being = selectedBeing;
    if (being == null || being.ownerId != currentPlayerId) return false;
    if (isMovementDisabled(being.instanceId)) return false;
    final profile = combatProfileFor(being.being.id);
    if (summonedOnTurn[being.instanceId] == turnSequence && distance > 1) {
      return false;
    }
    if (distance < 1 || distance > profile.move) return false;
    final delta = forward
        ? engine.forwardDeltaFor(being.ownerId)
        : engine.backDeltaFor(being.ownerId);
    final destination = being.zoneIndex + (delta * distance);
    return destination >= 0 && destination < 5;
  }


  bool get selectedAttackIsAoe {
    final attack = selectedAttack;
    return attack != null && attack.area != AreaPattern.single;
  }

  bool isLegalTargetZone(int zoneIndex) {
    final attacker = selectedBeing;
    final attack = selectedAttack;
    if (attacker == null || attack == null) return false;
    if (isAttackSuppressedByUsok(attacker: attacker, attack: attack)) return false;
    if (attack.id == 'kapre_smoke_burst' &&
        hasActiveUsokForOwner(attacker.ownerId)) {
      return false;
    }
    if (attack.id == 'sirena_water_lash' &&
        hasActiveFlashFlood(attacker.instanceId)) {
      return false;
    }
    if (attack.id == 'tikbalang_lost_trail' &&
        isIkotIkotOnCooldown(attacker.instanceId)) {
      return false;
    }
    if (attack.id == 'duwende_earth_ripple' &&
        isPunsoOnCooldown(attacker.instanceId)) {
      return false;
    }

    final distance = engine.zoneDistance(attacker.zoneIndex, zoneIndex);
    return attack.canReachZoneDistance(distance);
  }

  bool isLegalTargetHex(int globalHex){
    final attacker=selectedBeing;
    final attack=selectedAttack;
    final attackerHex=attacker==null?null:exactHexByBeingInstance[attacker.instanceId];
    if (attacker != null && attack != null &&
        !canUseManananggalAttack(attacker, attack)) {
      return false;
    }
    if (attacker != null && attack != null &&
        isAttackSuppressedByUsok(attacker: attacker, attack: attack)) {
      return false;
    }
    if (attack?.id == 'manananggal_pagaspas') return false;
    if (attacker != null && attack?.id == 'kapre_heavy_strike') {
      return hampasAffectedHexes(attacker, globalHex).isNotEmpty;
    }
    if (!(courtDefinition.usesHexEngagement && attackerHex!=null && attack!=null &&
        HexEngagementRules.isValidHex(globalHex) && HexEngagementRules.canAttack(
          attackerHex:attackerHex,targetHex:globalHex,attack:attack,
        ))) {
      return false;
    }
    if (attack.id == 'sirena_water_lash') {
      return !hasActiveFlashFlood(attacker!.instanceId);
    }
    if (attack.id == 'tikbalang_lost_trail') {
      return !isIkotIkotOnCooldown(attacker!.instanceId) &&
          HexEngagementRules.affectedHexes(
            primaryHex: globalHex,
            area: attack.area,
          ).length == 7;
    }
    if (attack.id == 'duwende_earth_ripple') {
      return !isPunsoOnCooldown(attacker!.instanceId);
    }
    if (attack.id == 'kapre_smoke_burst') {
      return !hasActiveUsokForOwner(attacker!.ownerId) &&
          HexEngagementRules.affectedHexes(
            primaryHex: globalHex,
            area: attack.area,
          ).length == 7;
    }
    return true;
  }

  Set<int> get selectedAoeAffectedHexes{
    final attack=selectedAttack;
    final primary=selectedTargetHexIndex;
    if(!courtDefinition.usesHexEngagement || attack==null || attack.area==AreaPattern.single){
      return <int>{};
    }
    if (attack.id == 'kapre_heavy_strike' && selectedBeing != null) {
      return primary == null
          ? <int>{}
          : hampasAffectedHexes(selectedBeing!, primary);
    }
    if (attack.id == 'manananggal_pagaspas' && selectedBeing != null) {
      return pagaspasAffectedHexes(selectedBeing!);
    }
    if (attack.id == 'duwende_earth_ripple' && selectedBeing != null) {
      return primary == null
          ? <int>{}
          : punsoAffectedHexes(
              duwende: selectedBeing!,
              targetHex: primary,
            );
    }
    if (primary == null) return <int>{};
    return HexEngagementRules.affectedHexes(primaryHex:primary,area:attack.area);
  }

  void selectTargetHex(int globalHex){
    if(matchOver || !selectedAttackIsAoe || !isLegalTargetHex(globalHex))return;
    selectedTargetHexIndex=selectedTargetHexIndex==globalHex?null:globalHex;
    selectedTargetZoneIndex=selectedTargetHexIndex==null?null:globalHex~/6;
    selectedTargetInstanceId=null;
    selectedTargetPlayerId=null;
  }

  Set<int> get selectedAoeAffectedZones {
    final attack = selectedAttack;
    final zone = selectedTargetZoneIndex;
    if (attack == null || zone == null || attack.area == AreaPattern.single) {
      return <int>{};
    }
    return engine.affectedZones(
      targetedZone: zone,
      area: attack.area,
    );
  }

  void selectTargetZone(int zoneIndex) {
    if (matchOver) return;
    if (!selectedAttackIsAoe) return;
    if (!isLegalTargetZone(zoneIndex)) return;
    selectedTargetZoneIndex =
        selectedTargetZoneIndex == zoneIndex ? null : zoneIndex;
    selectedTargetHexIndex = null;
    selectedTargetInstanceId = null;
    selectedTargetPlayerId = null;
  }

  int enemyCountInSelectedAoe() {
    if (!selectedAttackIsAoe) return 0;
    if(courtDefinition.usesHexEngagement){
      final affected=selectedAoeAffectedHexes;
      return activeBeings.where((being)=>being.ownerId!=currentPlayerId && !being.isDefeated &&
          affected.contains(exactHexByBeingInstance[being.instanceId])).length;
    }
    if(selectedTargetZoneIndex==null)return 0;
    final affected = selectedAoeAffectedZones;
    return activeBeings
        .where((being) =>
            being.ownerId != currentPlayerId &&
            !being.isDefeated &&
            affected.contains(being.zoneIndex))
        .length;
  }

  M3ActionResult resolveSelectedAoe({int? attackerGlobalHex}) {
    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Match is already over.',
      );
    }
    final attacker = selectedBeing;
    final attack = selectedAttack;
    final targetZone = selectedTargetZoneIndex;
    final targetHex = selectedTargetHexIndex;
    final exactPlayerAoe=courtDefinition.usesHexEngagement && selectedTargetPlayerId==opponentPlayerId;

    if (attacker == null || attacker.ownerId != currentPlayerId) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select one of your Beings.',
      );
    }
    if (attack == null || attack.area == AreaPattern.single) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Choose an AOE attack.',
      );
    }
    if (usesAllanDeploymentRules && isAttackDisabled(attacker.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Attack is disabled by Snare Wire for this Round.',
      );
    }
    if (usesAllanDeploymentRules && hasAttackedThisRound(attacker.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'This Being has already attacked this Round.',
      );
    }
    final exactHexAoe=courtDefinition.usesHexEngagement;
    final selfCenteredPagaspas=attack.id=='manananggal_pagaspas';
    if (!selfCenteredPagaspas && (exactHexAoe
        ?!exactPlayerAoe && (targetHex==null || !isLegalTargetHex(targetHex))
        :targetZone == null || !isLegalTargetZone(targetZone))) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Choose a legal target zone.',
      );
    }

    if (isAttackSuppressedByUsok(attacker: attacker, attack: attack)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'USOK — Range 1 and Range 2 attacks are unavailable inside enemy smoke.',
      );
    }
    final affected = exactHexAoe
        ?(selfCenteredPagaspas
            ?pagaspasAffectedHexes(attacker)
            :exactPlayerAoe
            ?(attack.id == 'kapre_heavy_strike'
                ?hampasTowardPlayerHexes(attacker, opponentPlayerId)
                :<int>{})
            :attack.id == 'kapre_heavy_strike'
            ? hampasAffectedHexes(attacker, targetHex!)
            :attack.id == 'duwende_earth_ripple'
            ? punsoAffectedHexes(duwende: attacker, targetHex: targetHex!)
            :HexEngagementRules.affectedHexes(primaryHex:targetHex!,area:attack.area))
        :engine.affectedZones(targetedZone:targetZone!,area:attack.area);

    if (selfCenteredPagaspas) {
      if (attacker.being.id != 'manananggal' ||
          isManananggalLowerBody(attacker.instanceId) ||
          isPagaspasOnCooldown(attacker.instanceId) ||
          affected.isEmpty) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'PAGASPAS — unavailable.',
        );
      }
      temporaryTerrainEffects.removeWhere((effect) =>
          (effect.kind == TemporaryTerrainKind.kapreUsok ||
              effect.kind == TemporaryTerrainKind.flashFloodWater) &&
          effect.hexes.any(affected.contains));
      var pushed = 0;
      for (var index = 0; index < activeBeings.length; index++) {
        final target = activeBeings[index];
        final targetHex = exactHexByBeingInstance[target.instanceId];
        if (target.ownerId == attacker.ownerId ||
            target.isDefeated ||
            targetHex == null ||
            !affected.contains(targetHex)) {
          continue;
        }
        final destination = pagaspasPushDestination(
          attacker: attacker,
          target: target,
        );
        if (destination == null) continue;
        final moved = target.copyWith(zoneIndex: destination ~/ 6);
        activeBeings[index] = moved;
        exactHexByBeingInstance[target.instanceId] = destination;
        exactHexEntryTriggersTrap(moved, destination, triggerRound: round);
        pushed += 1;
      }
      pagaspasLastUsedRoundByBeing[attacker.instanceId] = round;
      if (usesAllanDeploymentRules) {
        lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      }
      battleLog.add(
        '${attacker.being.name} used Pagaspas: 0 damage · $pushed enemy '
        'Being(s) pushed; overlapping Usok and Flash Flood dispersed.',
      );
      _consumeActionAndAdvance();
      return M3ActionResult(
        M3ActionResultType.success,
        'PAGASPAS · 0 DAMAGE · $pushed PUSHED',
      );
    }

    if (attack.id == 'kapre_smoke_burst') {
      if (attacker.being.id != 'kapre' ||
          hasActiveUsokForOwner(attacker.ownerId)) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'USOK — this player already has an active cloud.',
        );
      }
      final smokeHexes = Set<int>.from(affected);
      if (smokeHexes.length != 7) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'USOK — choose a complete 7-hex area.',
        );
      }
      temporaryTerrainEffects.add(
        TemporaryTerrainEffect(
          effectId: '${attacker.ownerId}:kapre_usok',
          kind: TemporaryTerrainKind.kapreUsok,
          sourceInstanceId: attacker.instanceId,
          ownerId: attacker.ownerId,
          hexes: smokeHexes,
          expiryClock: CombatExpiryClock.roundTransition,
          remainingTicks: 2,
        ),
      );
      if (usesAllanDeploymentRules) {
        lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      }
      battleLog.add('${attacker.being.name} used Usok: 7 hexes suppressed for 2 rounds.');
      _consumeActionAndAdvance();
      return const M3ActionResult(
        M3ActionResultType.success,
        'USOK · 7 HEXES · 0 DAMAGE · 2 ROUNDS',
      );
    }

    if (attack.id == 'sirena_water_lash') {
      if (attacker.being.id != 'sirena' ||
          hasActiveFlashFlood(attacker.instanceId)) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'This Sirena already has an active Flash Flood.',
        );
      }
      final floodedHexes = exactHexAoe
          ? Set<int>.from(affected)
          : <int>{
              for (final zone in affected)
                for (var local = 0; local < 6; local++) zone * 6 + local,
            };
      temporaryTerrainEffects.add(
        TemporaryTerrainEffect(
          effectId: '${attacker.instanceId}:flash_flood',
          kind: TemporaryTerrainKind.flashFloodWater,
          sourceInstanceId: attacker.instanceId,
          ownerId: attacker.ownerId,
          hexes: floodedHexes,
          expiryClock: CombatExpiryClock.roundTransition,
          remainingTicks: 2,
        ),
      );
      final revealed = <String>{
        for (final being in activeBeings)
          if (!being.isDefeated &&
              floodedHexes.contains(exactHexByBeingInstance[being.instanceId]) &&
              isBalatKayoActive(being.instanceId))
            being.instanceId,
      };
      personalizedCombatStatuses.removeWhere((status) =>
          status.kind == PersonalizedCombatStatusKind.balatKayo &&
          revealed.contains(status.targetInstanceId));
      if (usesAllanDeploymentRules) {
        lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      }
      battleLog.add(
        '${attacker.being.name} used Flash Flood: '
        '${floodedHexes.length} hex(es) gain Water affinity for 2 rounds.',
      );
      _consumeActionAndAdvance();
      return M3ActionResult(
        M3ActionResultType.success,
        'FLASH FLOOD · ${floodedHexes.length} WATER HEXES · 2 ROUNDS',
      );
    }

    if (attack.id == 'tikbalang_lost_trail') {
      if (attacker.being.id != 'tikbalang' ||
          isIkotIkotOnCooldown(attacker.instanceId)) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'IKOT-IKOT — COOLDOWN',
        );
      }
      var affectedCount = 0;
      for (final target in activeBeings) {
        if (target.ownerId == attacker.ownerId ||
            target.isDefeated ||
            !(exactHexAoe
                ? affected.contains(exactHexByBeingInstance[target.instanceId])
                : affected.contains(target.zoneIndex)) ||
            hasPaikotIkot(target.instanceId)) {
          continue;
        }
        personalizedCombatStatuses.add(
          PersonalizedCombatStatus(
            kind: PersonalizedCombatStatusKind.paikotIkot,
            sourceInstanceId: attacker.instanceId,
            targetInstanceId: target.instanceId,
            expiryClock: CombatExpiryClock.roundTransition,
            remainingTicks: 2,
          ),
        );
        affectedCount += 1;
      }
      ikotIkotLastUsedRoundByBeing[attacker.instanceId] = round;
      if (usesAllanDeploymentRules) {
        lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      }
      battleLog.add(
        '${attacker.being.name} used Ikot-Ikot: $affectedCount enemy Being(s) '
        'gain Paikot-ikot; 0 damage.',
      );
      _consumeActionAndAdvance();
      return M3ActionResult(
        M3ActionResultType.success,
        'IKOT-IKOT · $affectedCount PAIKOT-IKOT · 0 DAMAGE',
      );
    }

    if (attack.id == 'duwende_earth_ripple') {
      if (attacker.being.id != 'duwende' ||
          isPunsoOnCooldown(attacker.instanceId) ||
          affected.isEmpty) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'PUNSO — COOLDOWN OR TARGET UNAVAILABLE',
        );
      }
      var denied = 0;
      for (final target in activeBeings) {
        if (target.ownerId == attacker.ownerId ||
            target.isDefeated ||
            !(exactHexAoe
                ? affected.contains(exactHexByBeingInstance[target.instanceId])
                : affected.contains(target.zoneIndex))) {
          continue;
        }
        movementDisabledThroughRoundByBeing[target.instanceId] =
            _nextMoveOpportunityRound(target);
        personalizedCombatStatuses.removeWhere(
          (status) =>
              status.kind == PersonalizedCombatStatusKind.punsoMoveDenied &&
              status.targetInstanceId == target.instanceId,
        );
        personalizedCombatStatuses.add(
          PersonalizedCombatStatus(
            kind: PersonalizedCombatStatusKind.punsoMoveDenied,
            sourceInstanceId: attacker.instanceId,
            targetInstanceId: target.instanceId,
            expiryClock: CombatExpiryClock.roundTransition,
            remainingTicks: 2,
          ),
        );
        denied += 1;
      }
      punsoLastUsedRoundByBeing[attacker.instanceId] = round;
      if (usesAllanDeploymentRules) {
        lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      }
      battleLog.add(
        '${attacker.being.name} used Punso: 0 damage · $denied enemy '
        'Being(s) cannot MOVE during their next turn.',
      );
      _consumeActionAndAdvance();
      return M3ActionResult(
        M3ActionResultType.success,
        'PUNSO · 0 DAMAGE · $denied MOVE DENIED',
      );
    }

    var hits = 0;
    var totalDamage = 0;
    final resolvedSplitPools = <String>{};

    for (var i = 0; i < activeBeings.length; i++) {
      var target = activeBeings[i];
      if (target.ownerId == currentPlayerId ||
          target.isDefeated ||
          !(exactHexAoe
              ?affected.contains(exactHexByBeingInstance[target.instanceId])
              :affected.contains(target.zoneIndex))) {
        continue;
      }

      final split = splitBodyForInstance(target.instanceId);
      if (split != null) {
        if (!resolvedSplitPools.add(split.linkId)) continue;
        final affectedParts = <int>[
          for (var partIndex = 0;
              partIndex < activeBeings.length;
              partIndex++)
            if ((activeBeings[partIndex].instanceId == split.upperInstanceId ||
                    activeBeings[partIndex].instanceId == split.lowerInstanceId) &&
                (exactHexAoe
                    ? affected.contains(exactHexByBeingInstance[
                        activeBeings[partIndex].instanceId])
                    : affected.contains(activeBeings[partIndex].zoneIndex)))
              partIndex,
        ];
        if (affectedParts.isEmpty) continue;
        final lowerIndex = affectedParts.indexWhere(
          (index) => activeBeings[index].instanceId == split.lowerInstanceId,
        );
        final targetIndex = lowerIndex >= 0 ? affectedParts[lowerIndex] : affectedParts.first;
        target = activeBeings[targetIndex];
        final appliedDamage = applyDamageToBeingAtIndex(
          targetIndex: targetIndex,
          baseDamage: attack.damage,
        );
        hits += 1;
        totalDamage += appliedDamage;
        continue;
      }

      final appliedDamage = applyDamageToBeingAtIndex(
        targetIndex: i,
        baseDamage: attack.damage,
      );
      hits += 1;
      totalDamage += appliedDamage;
    }
    releaseDefeatedBeingHexes();

    if (currentPlayerId == 'player_a') {
      lastSuccessfulAttackerA = attacker.being.name;
    } else {
      lastSuccessfulAttackerB = attacker.being.name;
    }

    var playerHeartLost = false;
    final opponentHome = homeZoneIndexFor(opponentPlayerId);

    // The Player is damaged by AOE only when HOME itself is the primary
    // selected target area. HOME being collateral in an adjacent footprint
    // never damages the Player.
    if ((exactPlayerAoe || (!exactHexAoe && targetZone == opponentHome)) &&
        (!hasHomeGuard(opponentPlayerId) || attack.id == 'kapre_heavy_strike') &&
        canBeingDirectlyAttackPlayer(
          attacker: attacker,
          playerId: opponentPlayerId,
          attack: attack,
          attackerGlobalHex:attackerGlobalHex,
        ) &&
        engine.playerLosesHeartFromDamage(attack.damage)) {
      _damagePlayerOneHeart(opponentPlayerId);
      playerHeartLost = true;
    }

    battleLog.add(
      '${attacker.being.name} used ${attack.name} on ${exactPlayerAoe?'Player Gate':exactHexAoe?'Hex ${HexEngagementRules.displayNumber(targetHex!)}':'Zone ${targetZone! + 1}'}: '
      '$hits Being target(s), $totalDamage total Being damage'
      '${playerHeartLost ? ' + 1 Player Heart' : ''}.',
    );

    if (usesAllanDeploymentRules) {
      lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
    }
    _consumeActionAndAdvance();
    evaluateBeingEliminationVictory();

    return M3ActionResult(
      M3ActionResultType.success,
      playerHeartLost
          ? '${attack.name}: Player loses 1 Heart.'
          : hits == 0
              ? '${attack.name} resolved.'
              : '${attack.name}: $hits Being target(s) hit.',
    );
  }

  M3ActionResult summonSelectedCoin({int? destinationHex}) {
    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Match is already over.',
      );
    }
    final being = selectedCoinBeing;
    if (being == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select a Being Coin first.',
      );
    }

    if (devSummonLimitReached(currentPlayerId)) {
      return M3ActionResult(
        M3ActionResultType.illegal,
        'SUMMON LIMIT REACHED — maximum '
        '$devMaxSummonedBeingsPerGame Beings per game.',
      );
    }

    final activeCount = beingsForPlayer(currentPlayerId)
        .where((unit) => !isManananggalLowerBody(unit.instanceId))
        .length;
    final used = usedCoinsFor(currentPlayerId);
    final copiesRemaining = beingCopiesRemaining(currentPlayerId, being.id);
    final can = engine.canSummon(
      charge: currentCharge,
      being: being,
      activeCount: activeCount,
      alreadySummoned: false,
    ) && copiesRemaining > 0;

    if (!can) {
      if (copiesRemaining <= 0) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'No copies of that Being Coin remain in this battle.',
        );
      }
      if (activeCount >= 3) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'Maximum 3 active Beings per player.',
        );
      }
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Not enough ALN Charge.',
      );
    }

    final profile = combatProfileFor(being.id);
    final instance = BattleBeingInstance(
      instanceId: '${currentPlayerId}_${being.id}_${activeBeings.length + 1}',
      ownerId: currentPlayerId,
      being: being,
      zoneIndex: homeZoneIndexFor(currentPlayerId),
      hp: profile.maxHp,
      maxHp: profile.maxHp,
    );

    if (being.id == 'manananggal' &&
        courtDefinition.usesHexEngagement && destinationHex != null) {
      final occupied = exactHexByBeingInstance.values.toSet()..add(destinationHex);
      final upperHex = manananggalUpperSpawnHex(
        ownerId: currentPlayerId,
        lowerHex: destinationHex,
        occupiedHexes: occupied,
      );
      if (upperHex == null) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'Manananggal needs one empty adjacent hex for its Upper Body.',
        );
      }
      final lowerId = '${instance.instanceId}:lower';
      final lower = BattleBeingInstance(
        instanceId: lowerId,
        ownerId: currentPlayerId,
        being: being,
        zoneIndex: destinationHex ~/ 6,
        hp: profile.maxHp,
        maxHp: profile.maxHp,
      );
      final upper = instance.copyWith(zoneIndex: upperHex ~/ 6);
      activeBeings.addAll(<BattleBeingInstance>[upper, lower]);
      setBeingExactHex(upper.instanceId, upperHex);
      setBeingExactHex(lower.instanceId, destinationHex);
      summonedOnTurn[upper.instanceId] = turnSequence;
      summonedOnTurn[lower.instanceId] = turnSequence;
      manananggalSplitBodies[instance.instanceId] = ManananggalSplitBodyState(
        linkId: instance.instanceId,
        ownerId: currentPlayerId,
        upperInstanceId: upper.instanceId,
        lowerInstanceId: lower.instanceId,
        sharedHp: profile.maxHp,
        maxHp: profile.maxHp,
      );
    } else {
      activeBeings.add(instance);
      if(destinationHex!=null){
        setBeingExactHex(instance.instanceId,destinationHex);
      }
      summonedOnTurn[instance.instanceId] = turnSequence;
    }
    used.add(being.id);
    final usedCopies = currentPlayerId == 'player_a'
        ? playerABeingCopiesUsed
        : playerBBeingCopiesUsed;
    usedCopies[being.id] = (usedCopies[being.id] ?? 0) + 1;
    _setCurrentCharge(currentCharge - being.chargeCost);
    battleLog.add('$currentPlayerName summoned ${being.name}.');
    selectedCoinBeingId = null;
    selectedBeingInstanceId = instance.instanceId;
    if (!usesAllanDeploymentRules) {
      _consumeActionAndAdvance();
    }

    return M3ActionResult(
      M3ActionResultType.success,
      '${being.name} summoned with ${profile.maxHp} HP.',
    );
  }

  M3ActionResult moveForward([int distance = 1]) {
    if (isSetupRound) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Round 1 is Deployment Only. Move is unavailable.',
      );
    }

    return _moveSelectedDistance(distance, true);
  }

  M3ActionResult moveBack([int distance = 1]) {
    if (isSetupRound) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Round 1 is Deployment Only. Move is unavailable.',
      );
    }

    return _moveSelectedDistance(distance, false);
  }

  /// Court 15 bridge: exact path validation lives in HexEngagementRules while
  /// the established controller remains authoritative for actions and turns.
  M3ActionResult moveSelectedToExactHexZone({
    required int destinationZone,
    required int steps,
    bool usesTiyanakMobility = false,
    int? destinationHex,
  }) {
    if (!courtDefinition.usesHexEngagement) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Exact-hex movement is unavailable on this Court.');
    }
    final being = selectedBeing;
    if (being == null || being.ownerId != currentPlayerId) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Select one of your active Beings.');
    }
    if (isManananggalLowerBody(being.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'LOWER BODY — permanently stationary.',
      );
    }
    if (isSetupRound || isMovementDisabled(being.instanceId) ||
        (usesAllanDeploymentRules && hasMovedThisRound(being.instanceId))) {
      return const M3ActionResult(M3ActionResultType.illegal, 'This Being cannot move now.');
    }
    final origin = exactHexByBeingInstance[being.instanceId];
    if (origin == null) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Exact-hex origin is unavailable.');
    }
    final forcedDestination = paikotIkotExactDestination(being);
    if (hasPaikotIkot(being.instanceId) && forcedDestination == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'PAIKOT-IKOT — no legal connected hex is available.',
      );
    }
    if (forcedDestination != null && destinationHex != forcedDestination) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'PAIKOT-IKOT — MOVE must use the marked connected hex.',
      );
    }
    final maximum = CourtExactHexTerrainResolver.movementAllowance(
      court: courtDefinition,
      beingId: being.being.id,
      origin: origin,
      baseMove: combatProfileFor(being.being.id).move,
      newlySummoned: summonedOnTurn[being.instanceId] == turnSequence,
      temporaryWaterHexes: temporaryWaterHexes,
    );
    final baseMove = combatProfileFor(being.being.id).move;
    final usesExtendedWaterTravel =
        being.being.id == 'sirena' && steps > baseMove;
    final occupiedHexes = exactHexByBeingInstance.entries
        .where((entry) => entry.key != being.instanceId)
        .map((entry) => entry.value)
        .toSet();
    final connectedWaterDestinations =
        CourtExactHexTerrainResolver.reachableWaterHexes(
      court: courtDefinition,
      origin: origin,
      move: 3,
      occupiedHexes: occupiedHexes,
      temporaryWaterHexes: temporaryWaterHexes,
    );
    if (usesExtendedWaterTravel &&
        (destinationHex == null ||
            !HexEngagementRules.isValidHex(destinationHex) ||
            !connectedWaterDestinations.contains(destinationHex))) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Sirena Water Travel requires a connected Water-affinity route.',
      );
    }
    final specialAllowed = usesTiyanakMobility &&
        (being.being.id == 'tiyanak' || hasActiveTiyanakCry(being.ownerId));
    if (steps < 1 || (!specialAllowed && steps > maximum) ||
        destinationZone < 0 || destinationZone >= 5) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Illegal exact-hex destination.');
    }
    final index = activeBeings.indexWhere((item) => item.instanceId == being.instanceId);
    activeBeings[index] = being.copyWith(zoneIndex: destinationZone);
    if(destinationHex!=null){
      setBeingExactHex(being.instanceId,destinationHex);
      exactHexEntryTriggersTrap(being, destinationHex, triggerRound: round);
    }
    if (usesAllanDeploymentRules) lastMovedRoundByBeing[being.instanceId] = round;
    _recordDevBeingAction(being.instanceId);
    _recordDevBeingAction(being.instanceId);
    _removePaikotIkot(being.instanceId);
    battleLog.add('$currentPlayerName moved ${being.being.name} $steps hex(es).');
    _consumeActionAndAdvance();
    return M3ActionResult(M3ActionResultType.success, '${being.being.name} moved $steps hex(es).');
  }

  M3ActionResult _moveSelectedDistance(int distance, bool forward) {
    final being = selectedBeing;
    if (being == null || being.ownerId != currentPlayerId) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Select one of your active Beings.');
    }
    final profile = combatProfileFor(being.being.id);
    if (isMovementDisabled(being.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Movement is disabled by Snare Wire for this Round.',
      );
    }
    if (usesAllanDeploymentRules &&
        hasMovedThisRound(being.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'This Being has already moved this Round.',
      );
    }

    if (summonedOnTurn[being.instanceId] == turnSequence && distance > 1) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Initial Summon can only move +1 zone.',
      );
    }
    if (distance < 1 || distance > profile.move) {
      return M3ActionResult(M3ActionResultType.illegal, '${being.being.name} has Move +${profile.move}.');
    }
    final direction = forward
        ? engine.forwardDeltaFor(being.ownerId)
        : engine.backDeltaFor(being.ownerId);
    var resolvedDirection = direction;
    var resolvedDistance = distance;
    if (hasPaikotIkot(being.instanceId)) {
      final candidates = <int>[
        if (being.zoneIndex > 0) -1,
        if (being.zoneIndex < 4) 1,
      ];
      if (candidates.isEmpty) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'PAIKOT-IKOT — no legal connected zone is available.',
        );
      }
      final seed = being.instanceId.codeUnits.fold<int>(round, (a, b) => a + b);
      resolvedDirection = candidates[seed % candidates.length];
      resolvedDistance = 1;
    }
    final destination = being.zoneIndex + resolvedDirection * resolvedDistance;
    if (destination < 0 || destination >= 5) {
      return const M3ActionResult(M3ActionResultType.illegal, 'Destination is outside the court.');
    }
    final index =
        activeBeings.indexWhere((b) => b.instanceId == being.instanceId);
    var steppedBeing = being;
    var completedSteps = 0;
    var trapInterruptedMovement = false;

    // Resolve MOVE +2 as two zone entries, never as a jump.
    for (var step = 0; step < resolvedDistance; step += 1) {
      final nextZone = steppedBeing.zoneIndex + resolvedDirection;
      steppedBeing = steppedBeing.copyWith(zoneIndex: nextZone);
      activeBeings[index] = steppedBeing;
      completedSteps += 1;

      if (enemyEntryTriggersTrap(steppedBeing)) {
        trapInterruptedMovement = true;
        break;
      }
    }

    battleLog.add(
      '$currentPlayerName moved ${being.being.name} '
      '${forward ? 'forward' : 'back'} $completedSteps zone(s).',
    );

    if (usesAllanDeploymentRules) {
      lastMovedRoundByBeing[being.instanceId] = round;
    _recordDevBeingAction(being.instanceId);
    _recordDevBeingAction(being.instanceId);
    }
    _removePaikotIkot(being.instanceId);
    _consumeActionAndAdvance();

    final trapText = trapInterruptedMovement
        ? ' Movement stopped by a triggered Trap.'
        : '';

    return M3ActionResult(
      M3ActionResultType.success,
      '${being.being.name} moved ${forward ? 'forward' : 'back'} '
      '$completedSteps zone(s).$trapText',
    );
  }

  M3ActionResult moveSelectedToZone(int destinationZone) {
    final being = selectedBeing;
    if (being == null || being.ownerId != currentPlayerId) return const M3ActionResult(M3ActionResultType.illegal, 'Select one of your active Beings.');
    if (isSetupRound || isMovementDisabled(being.instanceId) || (usesAllanDeploymentRules && hasMovedThisRound(being.instanceId))) return const M3ActionResult(M3ActionResultType.illegal, 'That Being cannot MOVE now.');
    if (!canSelectedBeingUseSpecialZoneMove(destinationZone)) return const M3ActionResult(M3ActionResultType.illegal, 'Destination zone is not available through Tiyanak mobility.');
    final index = activeBeings.indexWhere((b) => b.instanceId == being.instanceId);
    activeBeings[index] = being.copyWith(zoneIndex: destinationZone);
    battleLog.add('${being.being.name} used Tiyanak zone mobility to enter Zone ${destinationZone + 1}.');
    if (usesAllanDeploymentRules) lastMovedRoundByBeing[being.instanceId] = round;
    _recordDevBeingAction(being.instanceId);
    _recordDevBeingAction(being.instanceId);
    _consumeActionAndAdvance();
    return M3ActionResult(M3ActionResultType.success, '${being.being.name} moved to Zone ${destinationZone + 1}.');
  }

  M3ActionResult activateTiyanakCry() {
    final attacker = selectedBeing;
    final attack = selectedAttack;
    if (attacker == null || attacker.ownerId != currentPlayerId || attacker.being.id != 'tiyanak' || attack?.id != 'tiyanak_cry') return const M3ActionResult(M3ActionResultType.illegal, 'Select Tiyanak and Bakho.');
    if (isSetupRound || isAttackDisabled(attacker.instanceId) || (usesAllanDeploymentRules && hasAttackedThisRound(attacker.instanceId))) return const M3ActionResult(M3ActionResultType.illegal, 'Tiyanak cannot use Bakho now.');
    tiyanakCryZoneByPlayer[currentPlayerId] = attacker.zoneIndex;
    tiyanakCryTurnByPlayer[currentPlayerId] = turnSequence;
    if (usesAllanDeploymentRules) lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
    battleLog.add('${attacker.being.name} used Bakho. Allies may MOVE to legal empty hexes in Zone ${attacker.zoneIndex + 1} this turn.');
    _consumeActionAndAdvance();
    return const M3ActionResult(M3ActionResultType.success, 'BAKHO — allied zone movement enabled for this turn.');
  }

  bool canBasicAttackSelectedTarget() {
    final attacker = selectedBeing;
    if (attacker != null &&
        usesAllanDeploymentRules &&
        (hasAttackedThisRound(attacker.instanceId) || isAttackDisabled(attacker.instanceId))) {
      return false;
    }
    final target = selectedTarget;
    if (attacker == null || target == null) return false;

    final profile = combatProfileFor(attacker.being.id);
    return engine.canAttackBeing(
      attacker: attacker,
      target: target,
      attack: profile.basicAttack,
    );
  }

  M3ActionResult attackSelectedTarget({bool exactHexRangeValidated=false}) {
    final roundLimitAttacker = selectedBeing;
    if (roundLimitAttacker != null &&
        usesAllanDeploymentRules &&
        isAttackDisabled(roundLimitAttacker.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Attack is disabled by Snare Wire for this Round.',
      );
    }
    if (roundLimitAttacker != null &&
        usesAllanDeploymentRules &&
        hasAttackedThisRound(roundLimitAttacker.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'This Being has already attacked this Round.',
      );
    }

    if (isSetupRound) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Round 1 is Deployment Only. Attack is unavailable.',
      );
    }

    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Match is already over.',
      );
    }
    final attacker = selectedBeing;
    final target = selectedTarget;

    if (attacker == null || attacker.ownerId != currentPlayerId) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select one of your Beings as attacker.',
      );
    }

    if (target == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select an enemy Being within Basic Attack range.',
      );
    }

    final profile = combatProfileFor(attacker.being.id);
    final attack = selectedAttack ?? profile.basicAttack;

    if (isBalatKayoActive(target.instanceId) &&
        attack.id != 'sirena_luring_song') {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'BALAT-KAYO — target is hidden from direct attacks.',
      );
    }

    if (!canUseManananggalAttack(attacker, attack)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'LOWER BODY — attacks are unavailable.',
      );
    }

    if (isAttackSuppressedByUsok(attacker: attacker, attack: attack)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'USOK — Range 1 and Range 2 attacks are unavailable inside enemy smoke.',
      );
    }

    if (attack.id == 'sirena_luring_song' &&
        !canUseLuringSongOn(attacker: attacker, target: target)) {
      return M3ActionResult(
        M3ActionResultType.illegal,
        luringSongUnavailableMessage(attacker: attacker, target: target),
      );
    }

    if (!exactHexRangeValidated && !engine.canAttackBeing(
      attacker: attacker,
      target: target,
      attack: attack,
    )) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Target Out of Range',
      );
    }

    final zoneAttackTrap = attackTrapFor(attacker);
    if (zoneAttackTrap != null &&
        zoneAttackTrap.trap.triggerMode == TrapTriggerMode.automatic) {
      battleLog.add('TRAP TRIGGERED — ${zoneAttackTrap.trap.name.toUpperCase()}');
      if (!zoneAttackTrap.trap.persistentAfterTrigger) {
        deployedTraps.removeWhere((item) => item.instanceId == zoneAttackTrap.instanceId);
      }
      if (usesAllanDeploymentRules && roundLimitAttacker != null) {
        lastAttackedRoundByBeing[roundLimitAttacker.instanceId] = round;
    _recordDevBeingAction(roundLimitAttacker.instanceId);
    _recordDevBeingAction(roundLimitAttacker.instanceId);
      }
      _consumeActionAndAdvance();
      return M3ActionResult(
        M3ActionResultType.success,
        'TRAP TRIGGERED — ${zoneAttackTrap.trap.name.toUpperCase()}. Attack intercepted.',
      );
    }

    if (attack.id == 'sirena_luring_song') {
      final destination = luringSongPullDestination(
        attacker: attacker,
        target: target,
      )!;
      if (courtDefinition.usesHexEngagement) {
        exactHexByBeingInstance[target.instanceId] = destination;
        final targetIndex = activeBeings.indexWhere(
          (being) => being.instanceId == target.instanceId,
        );
        activeBeings[targetIndex] = target.copyWith(zoneIndex: destination ~/ 6);
        exactHexEntryTriggersTrap(target, destination, triggerRound: round);
      } else {
        final targetIndex = activeBeings.indexWhere(
          (being) => being.instanceId == target.instanceId,
        );
        final pulled = target.copyWith(zoneIndex: destination);
        activeBeings[targetIndex] = pulled;
        enemyEntryTriggersTrap(pulled);
      }
      luringSongLastUsedRoundByBeing[attacker.instanceId] = round;
      if (usesAllanDeploymentRules) {
        lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      }
      battleLog.add(
        '${attacker.being.name} used Luring Song on ${target.being.name}: '
        '0 damage · pulled one step toward Sirena.',
      );
      selectedTargetInstanceId = null;
      _consumeActionAndAdvance();
      return const M3ActionResult(
        M3ActionResultType.success,
        'LURING SONG · 0 DAMAGE · ENEMY PULLED',
      );
    }

    if (attack.id == 'tiyanak_tae_throw') {
      attackDisabledThroughRoundByBeing[target.instanceId] =
          _taeThrowDisableThroughRound(target);
      battleLog.add('${attacker.being.name} used Tae Throw on ${target.being.name}: 0 damage · ATTACK DISABLED during its next turn.');
      selectedTargetInstanceId = null;
      if (usesAllanDeploymentRules) lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
      _consumeActionAndAdvance();
      return const M3ActionResult(M3ActionResultType.success, 'TAE THROW · 0 DAMAGE · ATTACK DISABLED');
    }

    final targetIndex =
        activeBeings.indexWhere((b) => b.instanceId == target.instanceId);
    final amoyDugoBonus = amoyDugoBonusFor(
      attacker: attacker,
      target: target,
    );
    final ligawNaLandasBonus = ligawNaLandasBonusFor(
      attacker: attacker,
      target: target,
      attack: attack,
    );
    final pitikBatoAffinityBonus = pitikBatoAffinityBonusFor(
      attacker: attacker,
      target: target,
      attack: attack,
    );
    final sipaDestination = attack.id == 'tikbalang_wild_kick'
        ? sipaPushDestination(attacker: attacker, target: target)
        : null;
    final totalDamage = attack.damage +
        amoyDugoBonus +
        ligawNaLandasBonus +
        pitikBatoAffinityBonus;
    final appliedDamage = applyDamageToBeingAtIndex(
      targetIndex: targetIndex,
      baseDamage: totalDamage,
    );
    final newHp = activeBeings[targetIndex].hp;
    var sipaPushed = false;
    if (newHp > 0 && sipaDestination != null) {
      if (courtDefinition.usesHexEngagement) {
        final pushed = activeBeings[targetIndex].copyWith(
          zoneIndex: sipaDestination ~/ 6,
        );
        activeBeings[targetIndex] = pushed;
        exactHexByBeingInstance[target.instanceId] = sipaDestination;
        exactHexEntryTriggersTrap(
          pushed,
          sipaDestination,
          triggerRound: round,
        );
      } else {
        final pushed = activeBeings[targetIndex].copyWith(
          zoneIndex: sipaDestination,
        );
        activeBeings[targetIndex] = pushed;
        enemyEntryTriggersTrap(pushed);
      }
      sipaPushed = true;
    }
    if(newHp<=0)releaseDefeatedBeingHexes();
    final tikTikHealing = _restoreTikTikHealth(
      attacker: attacker,
      attack: attack,
    );

    if (currentPlayerId == 'player_a') {
      lastSuccessfulAttackerA = attacker.being.name;
    } else {
      lastSuccessfulAttackerB = attacker.being.name;
    }

    battleLog.add(
      '$currentPlayerName: ${attacker.being.name} used ${attack.name} on '
      '${target.being.name} for $appliedDamage.'
      '${amoyDugoBonus > 0 ? ' AMOY DUGO +8 DAMAGE.' : ''}'
      '${ligawNaLandasBonus > 0 ? ' LIGAW NA LANDAS +12 DAMAGE.' : ''}'
      '${pitikBatoAffinityBonus > 0 ? ' VILLAGE/FOREST +6 DAMAGE.' : ''}'
      '${attack.id == 'tikbalang_wild_kick' ? (sipaPushed ? ' SIPA PUSHED.' : ' SIPA PUSH BLOCKED.') : ''}',
    );

    if (newHp <= 0) {
      battleLog.add('${target.being.name} was defeated.');
    }

    selectedTargetInstanceId = null;
    if (usesAllanDeploymentRules && roundLimitAttacker != null) {
      lastAttackedRoundByBeing[roundLimitAttacker.instanceId] = round;
    _recordDevBeingAction(roundLimitAttacker.instanceId);
    _recordDevBeingAction(roundLimitAttacker.instanceId);
    }
    _consumeActionAndAdvance();
    evaluateBeingEliminationVictory();

    return M3ActionResult(
      M3ActionResultType.success,
      '${attack.name}: $appliedDamage damage.'
      '${amoyDugoBonus > 0 ? ' AMOY DUGO +8 DAMAGE.' : ''}'
      '${ligawNaLandasBonus > 0 ? ' LIGAW NA LANDAS +12 DAMAGE.' : ''}'
      '${pitikBatoAffinityBonus > 0 ? ' VILLAGE/FOREST +6 DAMAGE.' : ''}'
      '${attack.id == 'tikbalang_wild_kick' ? (sipaPushed ? ' SIPA PUSHED.' : ' SIPA PUSH BLOCKED.') : ''}'
      '${tikTikHealing > 0 ? ' Aswang restored $tikTikHealing HP.' : ''}',
    );
  }



  List<TrapCoinDefinition> eligibleReactiveTrapsFor(String playerId) {
    return battleTraps.where((trap) {
      if (!trap.canUseReactively) return false;
      if (trapCopiesRemaining(playerId, trap.id) <= 0) return false;
      final cost = trap.reactiveCost;
      if (cost.type == TrapCostType.allanEnergy) {
        return allanEnergyFor(playerId) >= cost.amount;
      }
      // Being/Heart-sacrifice costs are supported by the model but their
      // selection/payment UI is deferred.
      return cost.type == TrapCostType.none;
    }).toList(growable: false);
  }

  bool canOpenReactiveTrapWindow(String defendingPlayerId) {
    return eligibleReactiveTrapsFor(defendingPlayerId).isNotEmpty;
  }


  bool get hasPendingReactiveInterception =>
      pendingDirectAttackTargetPlayerId != null &&
      pendingDirectAttackAttackerInstanceId != null &&
      pendingDirectAttackAttackId != null;


  TrapCoinDefinition? get selectedTrap =>
      selectedTrapId == null ? null : trapById(selectedTrapId!);

  void selectTrap(String trapId) {
    if (matchOver) return;
    final trap = trapById(trapId);
    if (trap == null ||
        !trap.canDeploy ||
        trapCopiesRemaining(currentPlayerId, trap.id) <= 0) {
      return;
    }

    selectedTrapId = selectedTrapId == trapId ? null : trapId;
    selectedCoinBeingId = null;
    selectedBeingInstanceId = null;
    selectedAttackId = null;
    selectedTargetInstanceId = null;
    selectedTargetZoneIndex = null;
    selectedTargetHexIndex = null;
    selectedTargetPlayerId = null;
  }

  bool isLegalTrapDeploymentZone(int zoneIndex) {
    final trap = selectedTrap;
    if (trap == null) return false;
    return canDeployTrap(
      playerId: currentPlayerId,
      trap: trap,
      zoneIndex: zoneIndex,
    );
  }

  M3ActionResult deploySelectedTrap(int zoneIndex) {
    final trap = selectedTrap;
    if (trap == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select a Trap Coin first.',
      );
    }

    final result = deployTrap(
      playerId: currentPlayerId,
      trap: trap,
      zoneIndex: zoneIndex,
    );

    if (result.ok) selectedTrapId = null;
    return result;
  }

  TrapCoinDefinition? trapById(String trapId) {
    for (final trap in battleTraps) {
      if (trap.id == trapId) return trap;
    }
    return null;
  }

  M3ActionResult declineReactiveTrapWindow() {
    if (!hasPendingReactiveInterception) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'No reactive Trap window is open.',
      );
    }
    return _resolvePendingPlayerAttack(false, null);
  }

  M3ActionResult activateReactiveTrap(String trapId) {
    if (!hasPendingReactiveInterception) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'No reactive Trap window is open.',
      );
    }
    final defender = pendingDirectAttackTargetPlayerId!;
    final trap = trapById(trapId);
    if (trap == null || !trap.canUseReactively) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Trap is not reactive.',
      );
    }
    final cost = trap.reactiveCost;
    if (cost.type != TrapCostType.none &&
        cost.type != TrapCostType.allanEnergy) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'This Trap cost UI is not available yet.',
      );
    }
    if (cost.type == TrapCostType.allanEnergy) {
      if (allanEnergyFor(defender) < cost.amount) {
        return const M3ActionResult(
          M3ActionResultType.illegal,
          'Not enough ALN Energy.',
        );
      }
      _spendAllanEnergy(defender, cost.amount);
    }
    final trapUsed = defender == 'player_a' ? playerATrapCopiesUsed : playerBTrapCopiesUsed;
    trapUsed[trap.id] = (trapUsed[trap.id] ?? 0) + 1;
    return _resolvePendingPlayerAttack(true, trap.name);
  }

  M3ActionResult _resolvePendingPlayerAttack(
    bool intercepted,
    String? trapName,
  ) {
    final targetPlayerId = pendingDirectAttackTargetPlayerId!;
    final attackerId = pendingDirectAttackAttackerInstanceId!;
    final attackId = pendingDirectAttackAttackId!;
    final attacker =
        activeBeings.firstWhere((b) => b.instanceId == attackerId);
    final attack = combatProfileFor(attacker.being.id)
        .attacks
        .firstWhere((a) => a.id == attackId);

    pendingDirectAttackTargetPlayerId = null;
    pendingDirectAttackAttackerInstanceId = null;
    pendingDirectAttackAttackId = null;

    // A declared direct attack is the Being's attack for this Round whether
    // Guardian Veil blocks it or the defender lets it through.
    if (usesAllanDeploymentRules) {
      lastAttackedRoundByBeing[attacker.instanceId] = round;
    _recordDevBeingAction(attacker.instanceId);
    _recordDevBeingAction(attacker.instanceId);
    }

    if (intercepted) {
      battleLog.add(
        '${trapName ?? 'Trap'} intercepted ${attacker.being.name} ${attack.name}.',
      );
      _consumeActionAndAdvance();
      return M3ActionResult(
        M3ActionResultType.success,
        '${trapName ?? 'Trap'} activated. Attack intercepted.',
      );
    }

    final losesHeart = engine.playerLosesHeartFromDamage(attack.damage);
    if (losesHeart) _damagePlayerOneHeart(targetPlayerId);
    final tikTikHealing = _restoreTikTikHealth(
      attacker: attacker,
      attack: attack,
    );
    _consumeActionAndAdvance();
    return M3ActionResult(
      M3ActionResultType.success,
      losesHeart
          ? '${attack.name}: ${attack.damage} damage → -1 Heart.'
              '${tikTikHealing > 0 ? ' Aswang restored $tikTikHealing HP.' : ''}'
          : '${attack.name}: ${attack.damage} damage → no Heart lost.'
              '${tikTikHealing > 0 ? ' Aswang restored $tikTikHealing HP.' : ''}',
    );
  }

  M3ActionResult attackSelectedPlayer({int? attackerGlobalHex}) {
    final roundLimitAttacker = selectedBeing;
    if (roundLimitAttacker != null &&
        usesAllanDeploymentRules &&
        isAttackDisabled(roundLimitAttacker.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Attack is disabled by Snare Wire for this Round.',
      );
    }
    if (roundLimitAttacker != null &&
        usesAllanDeploymentRules &&
        hasAttackedThisRound(roundLimitAttacker.instanceId)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'This Being has already attacked this Round.',
      );
    }

    if (isSetupRound) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Round 1 is Deployment Only. Attack is unavailable.',
      );
    }

    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Match is already over.',
      );
    }
    final attacker = selectedBeing;
    final attack = selectedAttack;
    final targetPlayerId = selectedTargetPlayerId;

    if (attacker == null || attacker.ownerId != currentPlayerId) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select one of your Beings as attacker.',
      );
    }
    if (attack == null || targetPlayerId == null) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Select an attack and the opposing Player.',
      );
    }
    if (attack.area != AreaPattern.single) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'AOE attacks resolve through the selected HOME area.',
      );
    }
    if (!canSelectedAttackTargetPlayer(targetPlayerId,attackerGlobalHex:attackerGlobalHex)) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'That attack cannot reach the Player.',
      );
    }

    if (canOpenReactiveTrapWindow(targetPlayerId)) {
      pendingDirectAttackTargetPlayerId = targetPlayerId;
      pendingDirectAttackAttackerInstanceId = attacker.instanceId;
      pendingDirectAttackAttackId = attack.id;
      return const M3ActionResult(
        M3ActionResultType.success,
        'Direct attack declared. Reactive Trap window opened.',
      );
    }

    final losesHeart = engine.playerLosesHeartFromDamage(attack.damage);
    if (losesHeart) {
      _damagePlayerOneHeart(targetPlayerId);
    }
    final tikTikHealing = _restoreTikTikHealth(
      attacker: attacker,
      attack: attack,
    );

    if (currentPlayerId == 'player_a') {
      lastSuccessfulAttackerA = attacker.being.name;
    } else {
      lastSuccessfulAttackerB = attacker.being.name;
    }

    battleLog.add(
      '$currentPlayerName: ${attacker.being.name} used ${attack.name} on '
      '${targetPlayerId == 'player_a' ? 'Maya' : 'Diego'} for '
      '${attack.damage} damage: ${losesHeart ? '-1 Heart' : 'below Heart threshold'}.',
    );

    if (usesAllanDeploymentRules && roundLimitAttacker != null) {
      lastAttackedRoundByBeing[roundLimitAttacker.instanceId] = round;
    _recordDevBeingAction(roundLimitAttacker.instanceId);
    _recordDevBeingAction(roundLimitAttacker.instanceId);
    }
    _consumeActionAndAdvance();

    return M3ActionResult(
      M3ActionResultType.success,
      losesHeart
          ? '${attack.name}: ${attack.damage} damage → -1 Heart.'
              '${tikTikHealing > 0 ? ' Aswang restored $tikTikHealing HP.' : ''}'
          : '${attack.name}: ${attack.damage} damage → no Heart lost.'
              '${tikTikHealing > 0 ? ' Aswang restored $tikTikHealing HP.' : ''}',
    );
  }

  void _damagePlayerOneHeart(String playerId) {
    if (playerId == 'player_a') {
      playerALife = playerALife > 0 ? playerALife - 1 : 0;
    } else {
      playerBLife = playerBLife > 0 ? playerBLife - 1 : 0;
    }

    if (lifeFor(playerId) == 0) {
      matchOver = true;
      winnerPlayerId = playerId == 'player_a' ? 'player_b' : 'player_a';
      battleLog.add(
        '${playerId == 'player_a' ? 'Maya' : 'Diego'} has no Hearts remaining. '
        '${winnerPlayerName ?? 'Opponent'} wins the match.',
      );
    }
  }

  M3ActionResult passAction() {
    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Match is already over.',
      );
    }

    if (!usesAllanDeploymentRules) {
      battleLog.add('$currentPlayerName passed.');
      _consumeClassicActionAndAdvance();
      return const M3ActionResult(
        M3ActionResultType.success,
        'Action passed.',
      );
    }

    if (isSetupRound) {
      final endingPlayer = currentPlayerName;
      _endAllanPlayerTurn();
      return M3ActionResult(
        M3ActionResultType.success,
        '$endingPlayer finished deployment.',
      );
    }

    final endingPlayer = currentPlayerName;
    _endAllanPlayerTurn();
    return M3ActionResult(
      M3ActionResultType.success,
      '$endingPlayer ended the turn.',
    );
  }

  M3ActionResult surrenderPlayer(String surrenderingPlayerId) {
    if (matchOver) {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'The match is already over.',
      );
    }
    if (surrenderingPlayerId != 'player_a' &&
        surrenderingPlayerId != 'player_b') {
      return const M3ActionResult(
        M3ActionResultType.illegal,
        'Unknown surrendering player.',
      );
    }
    matchOver = true;
    winnerPlayerId = surrenderingPlayerId == 'player_a' ? 'player_b' : 'player_a';
    _clearPendingTrapTrigger();
    pendingReactiveTrapId = null;
    pendingDirectAttackTargetPlayerId = null;
    pendingDirectAttackAttackerInstanceId = null;
    pendingDirectAttackAttackId = null;
    _clearActionSelection();
    battleLog.add(
      '${surrenderingPlayerId == 'player_a' ? 'Maya' : 'Diego'} surrendered. '
      '${winnerPlayerName ?? 'Opponent'} wins the match.',
    );
    return const M3ActionResult(
      M3ActionResultType.success,
      'Surrender accepted.',
    );
  }

  M3ActionResult surrenderCurrentPlayer() => surrenderPlayer(currentPlayerId);

  void _setCurrentCharge(int value) {
    if (usesAllanDeploymentRules) {
      if (isPlayerATurn) {
        playerAAllanEnergy = value.clamp(0, 99);
      } else {
        playerBAllanEnergy = value.clamp(0, 99);
      }
      return;
    }

    if (isPlayerATurn) {
      playerACharge = value;
    } else {
      playerBCharge = value;
    }
  }

  void _clearActionSelection() {
    selectedCoinBeingId = null;
    selectedBeingInstanceId = null;
    selectedTargetInstanceId = null;
    selectedAttackId = null;
    selectedTargetZoneIndex = null;
    selectedTargetHexIndex = null;
    selectedTargetPlayerId = null;
    selectedTrapId = null;
  }

  void _consumeActionAndAdvance() {
    if (effectiveRuntimeRules != null) {
      _devBeingActionSerial += 1;
    }
    if (usesAllanDeploymentRules) {
      _consumeAllanActionAndAdvance();
    } else {
      _consumeClassicActionAndAdvance();
    }
  }

  void _applyZoneAffinityHealing() {
    lastZoneAffinityHeals.clear();
    final healedSplitPools = <String>{};
    for (var i = 0; i < activeBeings.length; i++) {
      final b = activeBeings[i];
      if (b.isDefeated || b.hp >= b.maxHp) continue;
      final split = splitBodyForInstance(b.instanceId);
      if (split != null) {
        if (!healedSplitPools.add(split.linkId)) continue;
        final parts = activeBeings.where((being) =>
            being.instanceId == split.upperInstanceId ||
            being.instanceId == split.lowerInstanceId);
        final qualifying =
            parts.where((part) => beingHasZoneAffinity(part)).toList();
        if (qualifying.isEmpty) continue;
        if (affinityEffectType == AffinityEffectType.type2 &&
            affinityHealingRoundByBeing[split.linkId] == round) {
          continue;
        }
        final potential = AffinityHealingPolicy.potential(
          type: affinityEffectType,
          beingAffinities: b.being.effectiveAffinities,
          zoneAffinities: affinitiesForBeingPosition(qualifying.first),
        );
        final healed = (split.maxHp - split.sharedHp).clamp(0, potential).toInt();
        if (healed <= 0) continue;
        final healedHp = split.sharedHp + healed;
        manananggalSplitBodies[split.linkId] = ManananggalSplitBodyState(
          linkId: split.linkId,
          ownerId: split.ownerId,
          upperInstanceId: split.upperInstanceId,
          lowerInstanceId: split.lowerInstanceId,
          sharedHp: healedHp,
          maxHp: split.maxHp,
        );
        for (var partIndex = 0;
            partIndex < activeBeings.length;
            partIndex++) {
          final part = activeBeings[partIndex];
          if (part.instanceId == split.upperInstanceId ||
              part.instanceId == split.lowerInstanceId) {
            activeBeings[partIndex] = part.copyWith(hp: healedHp);
          }
        }
        if (affinityEffectType == AffinityEffectType.type2) {
          affinityHealingRoundByBeing[split.linkId] = round;
        }
        lastZoneAffinityHeals[split.upperInstanceId] = healed;
        battleLog.add(
          '${b.being.name} restores +$healed shared HP from Village Affinity.',
        );
        continue;
      }
      // Personalized affinity passives replace generic affinity healing.
      if (b.being.id == 'kapre') {
        if (!isNakaugatActive(b)) continue;
        final healed = (b.maxHp - b.hp).clamp(0, 8).toInt();
        if (healed <= 0) continue;
        activeBeings[i] = b.copyWith(hp: b.hp + healed);
        lastZoneAffinityHeals[b.instanceId] = healed;
        battleLog.add('${b.being.name} uses Nakaugat and restores +$healed HP.');
        continue;
      }
      if (b.being.id == 'aswang' || b.being.id == 'tikbalang') continue;
      if(affinityEffectType==AffinityEffectType.type2 && affinityHealingRoundByBeing[b.instanceId]==round)continue;
      // Zone Affinity healing is capped at +8 HP. Type 2 divides the same
      // +8 cap across the zone's shared affinities and rewards each match.
      // Court-data driven, so reordered and visually varied Courts cannot
      // inherit Siquijor's historical zone-index assumptions.
      if (!beingHasZoneAffinity(b)) continue;
      final positionAffinities=affinitiesForBeingPosition(b);
      final potential=AffinityHealingPolicy.potential(
        type:affinityEffectType,
        beingAffinities:b.being.effectiveAffinities,
        zoneAffinities:positionAffinities,
      );
      final healed = (b.maxHp - b.hp).clamp(0, potential).toInt();
      if (healed <= 0) continue;
      activeBeings[i] = b.copyWith(hp: b.hp + healed);
      if(affinityEffectType==AffinityEffectType.type2)affinityHealingRoundByBeing[b.instanceId]=round;
      lastZoneAffinityHeals[b.instanceId] = healed;
      battleLog.add('${b.being.name} restores +$healed HP from Zone Affinity.');
    }
  }

  void _consumeClassicActionAndAdvance() {
    if (matchOver) {
      _clearActionSelection();
      return;
    }

    if (isPlayerATurn) {
      playerAActions += 1;
    } else {
      playerBActions += 1;
    }

    _clearActionSelection();

    final aDone =
        playerAActions >= maxActionsPerTurn;
    final bDone =
        playerBActions >= maxActionsPerTurn;

    if (aDone && bDone) {
      round += 1;
      advanceTemporaryTerrainForNewRound();
      advancePersonalizedStatusesForNewRound();
      _applyZoneAffinityHealing();
      playerAActions = 0;
      playerBActions = 0;
      playerACharge = engine.regenerateCharge(playerACharge);
      playerBCharge = engine.regenerateCharge(playerBCharge);
      currentPlayerId = 'player_a';
      turnSequence += 1;
      _expireTabiTabiShieldsForOwner(currentPlayerId);
      _expireSourceTurnStartStatusesForOwner(currentPlayerId);
      battleLog.add('Round $round begins. Both players gain +1 Charge.');
      return;
    }

    final previousPlayerId = currentPlayerId;

    // Classic behavior: players alternate after every action while the
    // opponent still has actions available.
    if (currentPlayerId == 'player_a') {
      currentPlayerId = bDone ? 'player_a' : 'player_b';
    } else {
      currentPlayerId = aDone ? 'player_b' : 'player_a';
    }

    if (currentPlayerId != previousPlayerId) {
      turnSequence += 1;
      _expireTabiTabiShieldsForOwner(currentPlayerId);
      _expireSourceTurnStartStatusesForOwner(currentPlayerId);
    }
  }

  void _consumeAllanActionAndAdvance() {
    if (matchOver) {
      _clearActionSelection();
      return;
    }

    // Round 1 is deployment-only. PASS explicitly ends each deployment turn.
    if (isSetupRound) {
      return;
    }

    if (isPlayerATurn) {
      playerAActions += 1;
    } else {
      playerBActions += 1;
    }

    _clearActionSelection();

    final currentDone =
        currentActionsUsed >= maxActionsPerTurn;

    if (currentDone) {
      _endAllanPlayerTurn();
    }
  }

  void _endAllanPlayerTurn() {
    if (!usesAllanDeploymentRules) return;

    final previousPlayerId = currentPlayerId;
    _clearActionSelection();

    if (previousPlayerId == 'player_a') {
      currentPlayerId = 'player_b';
      turnSequence += 1;
      _expireTabiTabiShieldsForOwner(currentPlayerId);
      _expireSourceTurnStartStatusesForOwner(currentPlayerId);
      return;
    }

    // P2 completing the turn completes one full Round.
    currentPlayerId = 'player_a';
    turnSequence += 1;
    _expireTabiTabiShieldsForOwner(currentPlayerId);
    _expireSourceTurnStartStatusesForOwner(currentPlayerId);
    round += 1;
    advanceTemporaryTerrainForNewRound();
    advancePersonalizedStatusesForNewRound();
    _applyZoneAffinityHealing();

    // Fresh normal action budget for the new Round.
    playerAActions = 0;
    playerBActions = 0;

    // Unified ALN: +1 per completed Round, max 5.
    playerAAllanEnergy = (playerAAllanEnergy + devEnergyGainPerRound).clamp(0, 5);
    playerBAllanEnergy = (playerBAllanEnergy + devEnergyGainPerRound).clamp(0, 5);

    battleLog.add('Round $round begins. Both players gain +$devEnergyGainPerRound ALN.');
  }
}

import 'suroy_book1_boss_combatant.dart';
import 'suroy_player_being.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_enemy.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_tikbalang_skill_contract.dart';
import 'suroy_tikbalang_skill_state.dart';

enum SuroyTikbalangSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
  cooldown,
}

class SuroyTikbalangAttackResult {
  const SuroyTikbalangAttackResult({
    required this.kind,
    required this.pveState,
    required this.skillState,
    required this.message,
    this.damageApplied = 0,
    this.ligawNaLandasBonusApplied = 0,
    this.pushDestination,
  });

  final SuroyTikbalangSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final SuroyTikbalangSkillState skillState;
  final String message;
  final int damageApplied;
  final int ligawNaLandasBonusApplied;
  final int? pushDestination;

  bool get applied => kind == SuroyTikbalangSkillResultKind.applied;
}

class SuroyTikbalangIkotIkotResult {
  const SuroyTikbalangIkotIkotResult({
    required this.kind,
    required this.skillState,
    required this.message,
    this.affectedEnemyIds = const <String>{},
  });

  final SuroyTikbalangSkillResultKind kind;
  final SuroyTikbalangSkillState skillState;
  final String message;
  final Set<String> affectedEnemyIds;

  bool get applied => kind == SuroyTikbalangSkillResultKind.applied;
}

class SuroyTikbalangSkillRuntime {
  const SuroyTikbalangSkillRuntime({
    this.combat = const SuroyPveCombatRuntime(),
    this.rules = const SuroyPveCombatRules(),
  });

  final SuroyPveCombatRuntime combat;
  final SuroyPveCombatRules rules;

  SuroyTikbalangAttackResult useSipa({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyTikbalangSkillState skillState,
    required String targetId,
    required List<int> accessibleHexes,
    Set<int> alliedOccupiedHexes = const <int>{},
    bool forestAffinityActive = false,
    bool targetForcedMovementImmune = false,
    int round = 0,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.invalidUser,
        pveState: pveState,
        skillState: skillState,
        message: 'Only an active Tikbalang can use Sipa.',
      );
    }

    final ordinaryTarget = pveState.enemies[targetId];
    final bossTarget = pveState.book1Bosses[targetId];
    final targetHex = ordinaryTarget?.hex ?? bossTarget?.hex;
    final targetIsActive =
        ordinaryTarget?.isActive ?? bossTarget?.isActive ?? false;
    if (targetHex == null || !targetIsActive) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.invalidTarget,
        pveState: pveState,
        skillState: skillState,
        message: 'Choose an active hostile Being.',
      );
    }

    if (rules.hexDistance3x10(attacker.hex, targetHex) >
        SuroyTikbalangSkillContract.sipaRange) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.outOfRange,
        pveState: pveState,
        skillState: skillState,
        message: 'Sipa target is out of range.',
      );
    }

    final ligawBonus =
        forestAffinityActive && skillState.hasPaikotIkot(targetId)
            ? SuroyTikbalangSkillContract.ligawNaLandasBonusDamage
            : 0;
    final requestedDamage =
        SuroyTikbalangSkillContract.sipaDamage + ligawBonus;
    late final SuroyPveRuntimeState damagedState;
    late final int damageApplied;

    if (ordinaryTarget != null) {
      final combatResult = combat.playerAttack(
        state: pveState,
        playerHex: attacker.hex,
        targetId: targetId,
        damage: requestedDamage,
        range: SuroyTikbalangSkillContract.sipaRange,
      );
      if (combatResult.kind == SuroyPveCombatActionKind.invalidTarget) {
        return SuroyTikbalangAttackResult(
          kind: SuroyTikbalangSkillResultKind.outOfRange,
          pveState: pveState,
          skillState: skillState,
          message: combatResult.message,
        );
      }
      damagedState = combatResult.state;
      damageApplied = combatResult.damageApplied;
    } else {
      damageApplied = requestedDamage.clamp(0, bossTarget!.hp).toInt();
      damagedState = combat.runtime.damageBook1Boss(
        state: pveState,
        runtimeId: targetId,
        damage: requestedDamage,
        round: round,
      );
    }

    // Defeated targets are removed from push resolution.
    final targetStillActive = ordinaryTarget != null
        ? (damagedState.enemies[targetId]?.isActive ?? false)
        : (damagedState.book1Bosses[targetId]?.isActive ?? false);
    if (!targetStillActive) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.applied,
        pveState: damagedState,
        skillState: skillState,
        damageApplied: damageApplied,
        ligawNaLandasBonusApplied: ligawBonus,
        message:
            'Sipa dealt $damageApplied damage'
            '${ligawBonus > 0 ? " (LIGAW NA LANDAS +$ligawBonus)" : ""}. '
            'Target defeated before push.',
      );
    }

    final damagedTargetHex = ordinaryTarget != null
        ? damagedState.enemies[targetId]!.hex
        : damagedState.book1Bosses[targetId]!.hex;
    final occupiedByHostiles = <int>{
      for (final enemy in damagedState.activeEnemies)
        if (enemy.runtimeId != targetId) enemy.hex,
      for (final boss in damagedState.activeBook1Bosses)
        if (boss.runtimeId != targetId) boss.hex,
    };

    final currentDistance =
        rules.hexDistance3x10(attacker.hex, damagedTargetHex);

    final pushCandidates = (targetForcedMovementImmune
          ? <int>[]
          : accessibleHexes
              .where(
                (hex) =>
                    rules.hexDistance3x10(damagedTargetHex, hex) ==
                    SuroyTikbalangSkillContract.sipaPushHexes,
              )
              .where(
                (hex) =>
                    rules.hexDistance3x10(attacker.hex, hex) ==
                    currentDistance +
                        SuroyTikbalangSkillContract.sipaPushHexes,
              )
              .where((hex) => !occupiedByHostiles.contains(hex))
              .where((hex) => !alliedOccupiedHexes.contains(hex))
              .toList())
      ..sort();

    if (pushCandidates.isEmpty) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.applied,
        pveState: damagedState,
        skillState: skillState,
        damageApplied: damageApplied,
        ligawNaLandasBonusApplied: ligawBonus,
        message:
            'Sipa dealt $damageApplied damage'
            '${ligawBonus > 0 ? " (LIGAW NA LANDAS +$ligawBonus)" : ""}. '
            '${targetForcedMovementImmune ? "Push blocked by NAKAUGAT." : "Push blocked."}',
      );
    }

    final destination = pushCandidates.first;
    final pushedState = ordinaryTarget != null
        ? SuroyPveRuntimeState(
            enemies: <String, SuroyPveEnemy>{
              ...damagedState.enemies,
              targetId:
                  damagedState.enemies[targetId]!.copyWith(hex: destination),
            },
            book1Bosses: damagedState.book1Bosses,
            waves: damagedState.waves,
            completedWaveIds: damagedState.completedWaveIds,
            nextRuntimeOrdinal: damagedState.nextRuntimeOrdinal,
          )
        : SuroyPveRuntimeState(
            enemies: damagedState.enemies,
            book1Bosses: <String, SuroyBook1BossCombatant>{
              ...damagedState.book1Bosses,
              targetId: damagedState.book1Bosses[targetId]!
                  .copyWith(hex: destination),
            },
            waves: damagedState.waves,
            completedWaveIds: damagedState.completedWaveIds,
            nextRuntimeOrdinal: damagedState.nextRuntimeOrdinal,
          );

    return SuroyTikbalangAttackResult(
      kind: SuroyTikbalangSkillResultKind.applied,
      pveState: pushedState,
      skillState: skillState,
      damageApplied: damageApplied,
      ligawNaLandasBonusApplied: ligawBonus,
      pushDestination: destination,
      message:
          'Sipa dealt $damageApplied damage'
          '${ligawBonus > 0 ? " (LIGAW NA LANDAS +$ligawBonus)" : ""} '
          'and pushed the target to HEX ${destination + 1}.',
    );
  }

  SuroyTikbalangIkotIkotResult useIkotIkot({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyTikbalangSkillState skillState,
    required String targetId,
    required int round,
  }) {
    // Compatibility entry point for older Suroy/replay callers that already
    // selected an enemy. The enemy's hex becomes the AOE center.
    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyTikbalangIkotIkotResult(
        kind: SuroyTikbalangSkillResultKind.invalidTarget,
        skillState: skillState,
        message: 'Choose an active GABA Being.',
      );
    }
    return useIkotIkotAtHex(
      attacker: attacker,
      pveState: pveState,
      skillState: skillState,
      targetHex: target.hex,
      round: round,
    );
  }

  SuroyTikbalangIkotIkotResult useIkotIkotAtHex({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyTikbalangSkillState skillState,
    required int targetHex,
    required int round,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang) {
      return SuroyTikbalangIkotIkotResult(
        kind: SuroyTikbalangSkillResultKind.invalidUser,
        skillState: skillState,
        message: 'Only an active Tikbalang can use Ikot-Ikot.',
      );
    }

    if (skillState.isIkotIkotOnCooldown(attacker.runtimeId, round)) {
      final ready =
          skillState.ikotIkotReadyRound(attacker.runtimeId) ?? round;
      return SuroyTikbalangIkotIkotResult(
        kind: SuroyTikbalangSkillResultKind.cooldown,
        skillState: skillState,
        message: 'Ikot-Ikot is unavailable until ROUND $ready.',
      );
    }

    if (rules.hexDistance3x10(attacker.hex, targetHex) >
        SuroyTikbalangSkillContract.ikotIkotRange) {
      return SuroyTikbalangIkotIkotResult(
        kind: SuroyTikbalangSkillResultKind.outOfRange,
        skillState: skillState,
        message: 'Ikot-Ikot target area is out of range.',
      );
    }

    // M77.26: true exact-hex AOE. The selected hex is the center and every
    // active GABA Being on the center or one connected hex around it receives
    // Paikot-ikot. Ikot-Ikot remains a zero-damage control attack.
    final affected = <String>{
      for (final enemy in pveState.activeEnemies)
        if (rules.hexDistance3x10(targetHex, enemy.hex) <= 1)
          enemy.runtimeId,
    };

    final nextState = skillState.useIkotIkot(
      runtimeId: attacker.runtimeId,
      round: round,
      enemyIds: affected,
    );

    return SuroyTikbalangIkotIkotResult(
      kind: SuroyTikbalangSkillResultKind.applied,
      skillState: nextState,
      affectedEnemyIds: Set.unmodifiable(affected),
      message:
          'Ikot-Ikot affected ${affected.length} GABA Being'
          '${affected.length == 1 ? "" : "s"} across the AOE; 0 damage.',
    );
  }

  SuroyTikbalangAttackResult useHagisSanga({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyTikbalangSkillState skillState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.invalidUser,
        pveState: pveState,
        skillState: skillState,
        message: 'Only an active Tikbalang can use Hagis-Sanga.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.invalidTarget,
        pveState: pveState,
        skillState: skillState,
        message: 'Choose an active GABA Being.',
      );
    }

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: SuroyTikbalangSkillContract.hagisSangaDamage,
      range: SuroyTikbalangSkillContract.hagisSangaRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return SuroyTikbalangAttackResult(
        kind: SuroyTikbalangSkillResultKind.outOfRange,
        pveState: pveState,
        skillState: skillState,
        message: 'Hagis-Sanga target is out of range.',
      );
    }

    return SuroyTikbalangAttackResult(
      kind: SuroyTikbalangSkillResultKind.applied,
      pveState: result.state,
      skillState: skillState,
      damageApplied: result.damageApplied,
      message:
          'Hagis-Sanga dealt ${result.damageApplied} damage at Range 2. '
          'No forced movement.',
    );
  }
}

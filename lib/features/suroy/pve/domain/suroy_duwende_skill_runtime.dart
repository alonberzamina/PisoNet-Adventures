import '../../court/domain/suroy_hex_rules.dart';
import 'suroy_duwende_skill_contract.dart';
import 'suroy_duwende_skill_state.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_pve_status_state.dart';

enum SuroyDuwendeSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
  cooldown,
}

class SuroyDuwendePitikBatoResult {
  const SuroyDuwendePitikBatoResult({
    required this.kind,
    required this.pveState,
    required this.message,
    this.damageApplied = 0,
  });

  final SuroyDuwendeSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final String message;
  final int damageApplied;

  bool get applied => kind == SuroyDuwendeSkillResultKind.applied;
}

class SuroyDuwendePunsoResult {
  const SuroyDuwendePunsoResult({
    required this.kind,
    required this.statusState,
    required this.skillState,
    required this.message,
    this.affectedHexes = const <int>{},
    this.affectedEnemyIds = const <String>{},
  });

  final SuroyDuwendeSkillResultKind kind;
  final SuroyPveStatusState statusState;
  final SuroyDuwendeSkillState skillState;
  final String message;
  final Set<int> affectedHexes;
  final Set<String> affectedEnemyIds;

  bool get applied => kind == SuroyDuwendeSkillResultKind.applied;
}

class SuroyDuwendeTabiTabiResult {
  const SuroyDuwendeTabiTabiResult({
    required this.kind,
    required this.skillState,
    required this.message,
    this.protectedBeingIds = const <String>{},
  });

  final SuroyDuwendeSkillResultKind kind;
  final SuroyDuwendeSkillState skillState;
  final String message;
  final Set<String> protectedBeingIds;

  bool get applied => kind == SuroyDuwendeSkillResultKind.applied;
}

class SuroyDuwendeSkillRuntime {
  const SuroyDuwendeSkillRuntime({
    this.combat = const SuroyPveCombatRuntime(),
    this.rules = const SuroyPveCombatRules(),
  });

  final SuroyPveCombatRuntime combat;
  final SuroyPveCombatRules rules;

  SuroyDuwendePitikBatoResult usePitikBato({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
    bool villageOrForestAffinityActive = false,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.duwende) {
      return SuroyDuwendePitikBatoResult(
        kind: SuroyDuwendeSkillResultKind.invalidUser,
        pveState: pveState,
        message: 'Only an active Duwende can use Pitik-Bato.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyDuwendePitikBatoResult(
        kind: SuroyDuwendeSkillResultKind.invalidTarget,
        pveState: pveState,
        message: 'Choose an active GABA Being.',
      );
    }

    final damage = villageOrForestAffinityActive
        ? SuroyDuwendeSkillContract.pitikBatoAffinityDamage
        : SuroyDuwendeSkillContract.pitikBatoDamage;

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: damage,
      range: SuroyDuwendeSkillContract.pitikBatoRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return SuroyDuwendePitikBatoResult(
        kind: SuroyDuwendeSkillResultKind.outOfRange,
        pveState: pveState,
        message: 'Pitik-Bato target is out of Range 1.',
      );
    }

    return SuroyDuwendePitikBatoResult(
      kind: SuroyDuwendeSkillResultKind.applied,
      pveState: result.state,
      damageApplied: result.damageApplied,
      message:
          'Pitik-Bato dealt ${result.damageApplied} damage'
          '${villageOrForestAffinityActive ? " with Village/Forest affinity." : "."}',
    );
  }

  /// Frozen-Dula parity: Punso geometry is a Court-topology rule, not a
  /// movement/exploration-accessibility rule. The footprint is the selected
  /// valid target hex plus up to two valid adjacent hexes, excluding Duwende's
  /// origin, ordered exactly like Dula (nearest to origin, then hex id).
  ///
  /// [accessibleHexes] is retained only for source compatibility with older
  /// Suroy callers/tests. It must not alter combat AOE geometry.
  Set<int> punsoAffectedHexes({
    required int originHex,
    required int targetHex,
    List<int>? accessibleHexes,
  }) {
    if (!SuroyHexRules.isValidHex(originHex) ||
        !SuroyHexRules.isValidHex(targetHex) ||
        rules.hexDistance3x10(originHex, targetHex) >
            SuroyDuwendeSkillContract.punsoRange) {
      return const <int>{};
    }

    final directionalNeighbors = SuroyHexRules.adjacentHexes(targetHex)
        .where((hex) => hex != originHex)
        .toList()
      ..sort((a, b) {
        final distanceOrder = rules
            .hexDistance3x10(originHex, a)
            .compareTo(rules.hexDistance3x10(originHex, b));
        return distanceOrder != 0 ? distanceOrder : a.compareTo(b);
      });

    return <int>{
      targetHex,
      ...directionalNeighbors.take(
        SuroyDuwendeSkillContract.punsoAffectedHexLimit - 1,
      ),
    };
  }

  SuroyDuwendePunsoResult usePunso({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyPveStatusState statusState,
    required SuroyDuwendeSkillState skillState,
    required int targetHex,
    required int round,
    required List<int> accessibleHexes,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.duwende) {
      return SuroyDuwendePunsoResult(
        kind: SuroyDuwendeSkillResultKind.invalidUser,
        statusState: statusState,
        skillState: skillState,
        message: 'Only an active Duwende can use Punso.',
      );
    }

    if (skillState.isPunsoOnCooldown(attacker.runtimeId, round)) {
      final ready = skillState.punsoReadyRound(attacker.runtimeId) ?? round;
      return SuroyDuwendePunsoResult(
        kind: SuroyDuwendeSkillResultKind.cooldown,
        statusState: statusState,
        skillState: skillState,
        message: 'Punso is unavailable until ROUND $ready.',
      );
    }

    final footprint = punsoAffectedHexes(
      originHex: attacker.hex,
      targetHex: targetHex,
    );

    if (footprint.isEmpty) {
      return SuroyDuwendePunsoResult(
        kind: SuroyDuwendeSkillResultKind.outOfRange,
        statusState: statusState,
        skillState: skillState,
        message: 'Punso target hex is out of Range 1 or outside the Court.',
      );
    }

    final affected = <String>{
      for (final enemy in pveState.activeEnemies)
        if (footprint.contains(enemy.hex)) enemy.runtimeId,
    };

    var nextStatus = statusState;
    for (final enemyId in affected) {
      nextStatus = nextStatus.disableMovementForTurns(enemyId, 1);
    }

    return SuroyDuwendePunsoResult(
      kind: SuroyDuwendeSkillResultKind.applied,
      statusState: nextStatus,
      skillState: skillState.usePunso(
        runtimeId: attacker.runtimeId,
        round: round,
      ),
      affectedHexes: Set<int>.unmodifiable(footprint),
      affectedEnemyIds: Set<String>.unmodifiable(affected),
      message:
          'Punso disturbed ${footprint.length} hexes and denied MOVE to '
          '${affected.length} GABA Being${affected.length == 1 ? "" : "s"}.',
    );
  }

  SuroyDuwendeTabiTabiResult useTabiTabiPo({
    required SuroyPlayerBeing attacker,
    required SuroyPlayerPartyState partyState,
    required SuroyDuwendeSkillState skillState,
    required int round,
    required Map<int, Set<int>> adjacency,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.duwende) {
      return SuroyDuwendeTabiTabiResult(
        kind: SuroyDuwendeSkillResultKind.invalidUser,
        skillState: skillState,
        message: 'Only an active Duwende can use Tabi-Tabi Po.',
      );
    }

    if (skillState.isTabiTabiOnCooldown(attacker.runtimeId, round)) {
      final ready = skillState.tabiTabiReadyRound(attacker.runtimeId) ?? round;
      return SuroyDuwendeTabiTabiResult(
        kind: SuroyDuwendeSkillResultKind.cooldown,
        skillState: skillState,
        message: 'Tabi-Tabi Po is unavailable until ROUND $ready.',
      );
    }

    final protectedHexes = <int>{
      attacker.hex,
      ...?adjacency[attacker.hex],
    };

    final protectedIds = <String>{
      for (final being in partyState.activeBeings)
        if (being.occupiedHexes.any(protectedHexes.contains))
          being.runtimeId,
    };

    return SuroyDuwendeTabiTabiResult(
      kind: SuroyDuwendeSkillResultKind.applied,
      skillState: skillState.useTabiTabiPo(
        runtimeId: attacker.runtimeId,
        round: round,
        protectedBeingIds: protectedIds,
      ),
      protectedBeingIds: Set<String>.unmodifiable(protectedIds),
      message:
          'Tabi-Tabi Po shielded ${protectedIds.length} allied Being'
          '${protectedIds.length == 1 ? "" : "s"} for '
          '${SuroyDuwendeSkillContract.tabiTabiShield} damage.',
    );
  }
}

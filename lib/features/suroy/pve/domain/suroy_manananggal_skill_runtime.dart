import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_book1_hex_affinity_registry.dart';
import 'suroy_manananggal_skill_contract.dart';
import 'suroy_manananggal_skill_state.dart';
import 'suroy_pve_enemy.dart';
import 'suroy_terrain_dispersion.dart';
import 'suroy_player_being.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_runtime.dart';

enum SuroyManananggalSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
  cooldown,
}

class SuroyManananggalAttackResult {
  const SuroyManananggalAttackResult({
    required this.kind,
    required this.pveState,
    required this.message,
    this.damageApplied = 0,
  });

  final SuroyManananggalSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final String message;
  final int damageApplied;

  bool get applied => kind == SuroyManananggalSkillResultKind.applied;
}

class SuroyManananggalPagaspasResult {
  const SuroyManananggalPagaspasResult({
    required this.kind,
    required this.pveState,
    required this.skillState,
    required this.dispersion,
    required this.message,
    this.pushedEnemyIds = const <String>{},
    this.blockedEnemyIds = const <String>{},
  });

  final SuroyManananggalSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final SuroyManananggalSkillState skillState;
  final SuroyTerrainDispersion dispersion;
  final String message;
  final Set<String> pushedEnemyIds;
  final Set<String> blockedEnemyIds;

  bool get applied => kind == SuroyManananggalSkillResultKind.applied;
}

class SuroyManananggalSkillRuntime {
  const SuroyManananggalSkillRuntime({
    this.combat = const SuroyPveCombatRuntime(),
    this.rules = const SuroyPveCombatRules(),
  });

  final SuroyPveCombatRuntime combat;
  final SuroyPveCombatRules rules;

  SuroyManananggalAttackResult useDagit({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.manananggal) {
      return SuroyManananggalAttackResult(
        kind: SuroyManananggalSkillResultKind.invalidUser,
        pveState: pveState,
        message: 'Only an active Manananggal can use Dagit.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyManananggalAttackResult(
        kind: SuroyManananggalSkillResultKind.invalidTarget,
        pveState: pveState,
        message: 'Choose an active GABA Being.',
      );
    }

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: SuroyManananggalSkillContract.dagitDamage,
      range: SuroyManananggalSkillContract.dagitRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return SuroyManananggalAttackResult(
        kind: SuroyManananggalSkillResultKind.outOfRange,
        pveState: pveState,
        message: 'Dagit target is out of melee range.',
      );
    }

    return SuroyManananggalAttackResult(
      kind: SuroyManananggalSkillResultKind.applied,
      pveState: result.state,
      damageApplied: result.damageApplied,
      message:
          'Dagit dealt ${result.damageApplied} damage from the Upper Body.',
    );
  }

  SuroyManananggalAttackResult useHagupit({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.manananggal) {
      return SuroyManananggalAttackResult(
        kind: SuroyManananggalSkillResultKind.invalidUser,
        pveState: pveState,
        message: 'Only an active Manananggal can use Hagupit.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyManananggalAttackResult(
        kind: SuroyManananggalSkillResultKind.invalidTarget,
        pveState: pveState,
        message: 'Choose an active GABA Being.',
      );
    }

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: SuroyManananggalSkillContract.hagupitDamage,
      range: SuroyManananggalSkillContract.hagupitRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return SuroyManananggalAttackResult(
        kind: SuroyManananggalSkillResultKind.outOfRange,
        pveState: pveState,
        message: 'Hagupit target is out of Range 1.',
      );
    }

    return SuroyManananggalAttackResult(
      kind: SuroyManananggalSkillResultKind.applied,
      pveState: result.state,
      damageApplied: result.damageApplied,
      message:
          'Hagupit dealt ${result.damageApplied} damage from the Upper Body. '
          'No forced movement.',
    );
  }
  SuroyManananggalPagaspasResult usePagaspas({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyManananggalSkillState skillState,
    required int round,
    required List<int> accessibleHexes,
    Set<int> alliedOccupiedHexes = const <int>{},
    String? mapId,
  }) {
    const emptyDispersion = SuroyTerrainDispersion(
      affectedHexes: <int>{},
    );

    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.manananggal) {
      return SuroyManananggalPagaspasResult(
        kind: SuroyManananggalSkillResultKind.invalidUser,
        pveState: pveState,
        skillState: skillState,
        dispersion: emptyDispersion,
        message: 'Only an active Manananggal can use Pagaspas.',
      );
    }

    if (skillState.isPagaspasOnCooldown(attacker.runtimeId, round)) {
      final ready = skillState.pagaspasReadyRound(attacker.runtimeId) ?? round;
      return SuroyManananggalPagaspasResult(
        kind: SuroyManananggalSkillResultKind.cooldown,
        pveState: pveState,
        skillState: skillState,
        dispersion: emptyDispersion,
        message: 'Pagaspas is unavailable until ROUND $ready.',
      );
    }

    // Frozen-Dula parity: Pagaspas AOE geometry is defined by the Court
    // topology, not by movement/exploration accessibility. The affected zone
    // is Manananggal's Upper Body hex plus every valid adjacent Court hex.
    // [accessibleHexes] remains relevant only later when resolving a legal
    // forced-movement destination for each affected GABA Being.
    final affectedHexes = SuroyHexRules.isValidHex(attacker.hex)
        ? <int>{
            attacker.hex,
            ...SuroyHexRules.adjacentHexes(attacker.hex),
          }
        : <int>{};

    var nextEnemies = <String, SuroyPveEnemy>{...pveState.enemies};
    final pushed = <String>{};
    final blocked = <String>{};

    final affectedEnemies = pveState.activeEnemies
        .where((enemy) => affectedHexes.contains(enemy.hex))
        .toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    for (final enemy in affectedEnemies) {
      final current = nextEnemies[enemy.runtimeId];
      if (current == null || !current.isActive) continue;

      // Frozen Dula parity: Nakaugat makes Kapre immune to forced movement
      // while standing on Forest affinity. This applies equally to a GABA
      // Kapre using the same Being rule in Story Suroy.
      if (mapId != null &&
          current.being == SuroyGabaBeingKind.kapre &&
          SuroyBook1HexAffinityRegistry.hasForest(
            mapId: mapId,
            hex: current.hex,
          )) {
        blocked.add(current.runtimeId);
        continue;
      }

      final occupiedByEnemies = <int>{
        for (final other in nextEnemies.values)
          if (other.isActive && other.runtimeId != current.runtimeId)
            other.hex,
      };

      // Frozen-Dula parity: forced movement must use the SAME exact-hex
      // topology as the Pagaspas AOE footprint. Do not mix the legacy PvE
      // row-major distance helper with Court 15/16/17 legacy global IDs.
      final currentDistance =
          SuroyHexRules.distance(attacker.hex, current.hex);

      final accessible = accessibleHexes.toSet();
      final candidates = SuroyHexRules.adjacentHexes(current.hex)
          .where(accessible.contains)
          .where(
            (hex) =>
                SuroyHexRules.distance(attacker.hex, hex) ==
                currentDistance +
                    SuroyManananggalSkillContract.pagaspasPushHexes,
          )
          .where((hex) => !occupiedByEnemies.contains(hex))
          .where((hex) => !alliedOccupiedHexes.contains(hex))
          .toList()
        ..sort();

      if (candidates.isEmpty) {
        blocked.add(current.runtimeId);
        continue;
      }

      final destination = candidates.first;
      nextEnemies[current.runtimeId] = current.copyWith(hex: destination);
      pushed.add(current.runtimeId);
    }

    final nextState = SuroyPveRuntimeState(
      enemies: Map<String, SuroyPveEnemy>.unmodifiable(nextEnemies),
      waves: pveState.waves,
      completedWaveIds: pveState.completedWaveIds,
      nextRuntimeOrdinal: pveState.nextRuntimeOrdinal,
    );

    final nextSkillState = skillState.usePagaspas(
      runtimeId: attacker.runtimeId,
      round: round,
    );

    return SuroyManananggalPagaspasResult(
      kind: SuroyManananggalSkillResultKind.applied,
      pveState: nextState,
      skillState: nextSkillState,
      dispersion: SuroyTerrainDispersion(
        affectedHexes: Set<int>.unmodifiable(affectedHexes),
      ),
      pushedEnemyIds: Set<String>.unmodifiable(pushed),
      blockedEnemyIds: Set<String>.unmodifiable(blocked),
      message:
          'Pagaspas swept ${affectedHexes.length} hexes, pushed '
          '${pushed.length} GABA Being${pushed.length == 1 ? "" : "s"}'
          '${blocked.isEmpty ? "." : " and left ${blocked.length} blocked."}',
    );
  }

}

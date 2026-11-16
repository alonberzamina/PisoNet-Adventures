import '../../court/domain/suroy_hex_rules.dart';
import 'suroy_kapre_skill_contract.dart';
import 'suroy_kapre_skill_state.dart';
import 'suroy_player_being.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_enemy.dart';
import 'suroy_pve_runtime.dart';

enum SuroyKapreSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
  activeCloud,
  incompleteArea,
}

class SuroyKapreHampasResult {
  const SuroyKapreHampasResult({
    required this.kind,
    required this.pveState,
    required this.message,
    this.affectedHexes = const <int>{},
    this.damageByEnemyId = const <String, int>{},
  });

  final SuroyKapreSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final String message;
  final Set<int> affectedHexes;
  final Map<String, int> damageByEnemyId;

  bool get applied => kind == SuroyKapreSkillResultKind.applied;
}

class SuroyKapreUsokResult {
  const SuroyKapreUsokResult({
    required this.kind,
    required this.skillState,
    required this.message,
    this.hexes = const <int>{},
  });

  final SuroyKapreSkillResultKind kind;
  final SuroyKapreSkillState skillState;
  final String message;
  final Set<int> hexes;

  bool get applied => kind == SuroyKapreSkillResultKind.applied;
}

class SuroyKapreSkillRuntime {
  const SuroyKapreSkillRuntime({
    this.rules = const SuroyPveCombatRules(),
    this.pveRuntime = const SuroyPveRuntime(),
  });

  final SuroyPveCombatRules rules;
  final SuroyPveRuntime pveRuntime;

  Set<int> hampasAffectedHexes({
    required int kapreHex,
    required int targetHex,
  }) {
    // Frozen-Dula parity: Hampas is defined by exact Court adjacency,
    // not the legacy PvE row-major distance helper.
    if (!SuroyHexRules.isValidHex(kapreHex) ||
        !SuroyHexRules.isValidHex(targetHex) ||
        !SuroyHexRules.adjacentHexes(kapreHex).contains(targetHex)) {
      return const <int>{};
    }

    final originNeighbors = SuroyHexRules.adjacentHexes(kapreHex);
    final targetNeighbors = SuroyHexRules.adjacentHexes(targetHex);

    return Set<int>.unmodifiable(
      <int>{
        targetHex,
        ...originNeighbors.intersection(targetNeighbors),
      },
    );
  }

  SuroyKapreHampasResult useHampas({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.kapre) {
      return SuroyKapreHampasResult(
        kind: SuroyKapreSkillResultKind.invalidUser,
        pveState: pveState,
        message: 'Only an active Kapre can use Hampas.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyKapreHampasResult(
        kind: SuroyKapreSkillResultKind.invalidTarget,
        pveState: pveState,
        message: 'Choose an active GABA Being.',
      );
    }

    final affected = hampasAffectedHexes(
      kapreHex: attacker.hex,
      targetHex: target.hex,
    );
    if (affected.isEmpty) {
      return SuroyKapreHampasResult(
        kind: SuroyKapreSkillResultKind.outOfRange,
        pveState: pveState,
        message: 'Hampas requires an adjacent primary target.',
      );
    }

    var next = pveState;
    final damageByEnemyId = <String, int>{};

    final hitIds = pveState.activeEnemies
        .where((enemy) => affected.contains(enemy.hex))
        .map((enemy) => enemy.runtimeId)
        .toList()
      ..sort();

    for (final enemyId in hitIds) {
      final enemy = next.enemies[enemyId];
      if (enemy == null || !enemy.isActive) continue;

      final damage =
          SuroyKapreSkillContract.hampasDamage.clamp(0, enemy.hp).toInt();
      final nextHp = (enemy.hp - damage).clamp(0, enemy.maxHp).toInt();

      next = SuroyPveRuntimeState(
        enemies: <String, SuroyPveEnemy>{
          ...next.enemies,
          enemyId: enemy.copyWith(hp: nextHp),
        },
        waves: next.waves,
        completedWaveIds: next.completedWaveIds,
        nextRuntimeOrdinal: next.nextRuntimeOrdinal,
      );

      damageByEnemyId[enemyId] = damage;

      if (nextHp == 0) {
        next = pveRuntime.defeatEnemy(next, enemyId);
      }
    }

    return SuroyKapreHampasResult(
      kind: SuroyKapreSkillResultKind.applied,
      pveState: next,
      affectedHexes: affected,
      damageByEnemyId: Map<String, int>.unmodifiable(damageByEnemyId),
      message:
          'Hampas struck ${damageByEnemyId.length} GABA '
          'Being${damageByEnemyId.length == 1 ? "" : "s"} '
          'for up to ${SuroyKapreSkillContract.hampasDamage} damage each.',
    );
  }

  Set<int> usokFootprint(int centerHex) {
    if (centerHex < 0 || centerHex >= 30) {
      return const <int>{};
    }

    return Set<int>.unmodifiable(
      <int>{
        for (var hex = 0; hex < 30; hex++)
          if (rules.hexDistance3x10(centerHex, hex) <= 1)
            hex,
      },
    );
  }

  SuroyKapreUsokResult useUsok({
    required SuroyPlayerBeing attacker,
    required SuroyKapreSkillState skillState,
    required int targetHex,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.kapre) {
      return SuroyKapreUsokResult(
        kind: SuroyKapreSkillResultKind.invalidUser,
        skillState: skillState,
        message: 'Only an active Kapre can use Usok.',
      );
    }

    if (skillState.hasActiveUsok) {
      return SuroyKapreUsokResult(
        kind: SuroyKapreSkillResultKind.activeCloud,
        skillState: skillState,
        message: 'USOK - an active cloud already exists.',
      );
    }

    if (targetHex < 0 ||
        targetHex >= 30 ||
        rules.hexDistance3x10(attacker.hex, targetHex) >
            SuroyKapreSkillContract.usokRange) {
      return SuroyKapreUsokResult(
        kind: SuroyKapreSkillResultKind.outOfRange,
        skillState: skillState,
        message: 'Usok target hex is out of Range 2.',
      );
    }

    final footprint = usokFootprint(targetHex);
    if (footprint.length !=
        SuroyKapreSkillContract.usokFootprintSize) {
      return SuroyKapreUsokResult(
        kind: SuroyKapreSkillResultKind.incompleteArea,
        skillState: skillState,
        message: 'USOK - choose a complete 7-hex area.',
      );
    }

    final nextState = skillState.activateUsok(
      sourceRuntimeId: attacker.runtimeId,
      centerHex: targetHex,
      hexes: footprint,
    );

    return SuroyKapreUsokResult(
      kind: SuroyKapreSkillResultKind.applied,
      skillState: nextState,
      hexes: footprint,
      message:
          'Usok covers 7 hexes for '
          '${SuroyKapreSkillContract.usokDurationRoundTransitions} rounds.',
    );
  }
}

import 'suroy_canonical_skill_registry.dart';
import 'suroy_tiyanak_skill_contract.dart';
import 'suroy_player_being.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_runtime.dart';
import 'suroy_pve_status_state.dart';

enum SuroySpecialSkillKind {
  taeThrow,
  bakho,
}

class SuroySpecialSkillDefinition {
  const SuroySpecialSkillDefinition({
    required this.id,
    required this.name,
    required this.kind,
  });

  final String id;
  final String name;
  final SuroySpecialSkillKind kind;
}

class SuroyTiyanakSkillCatalog {
  const SuroyTiyanakSkillCatalog._();

  static SuroySpecialSkillDefinition get taeThrow {
    final canonical =
        SuroyCanonicalSkillRegistry.findById(SuroyTiyanakSkillContract.taeThrowId)!;
    return SuroySpecialSkillDefinition(
      id: canonical.id,
      name: canonical.name,
      kind: SuroySpecialSkillKind.taeThrow,
    );
  }

  static SuroySpecialSkillDefinition get bakho {
    final canonical = SuroyCanonicalSkillRegistry.findById(SuroyTiyanakSkillContract.bakhoId)!;
    return SuroySpecialSkillDefinition(
      id: canonical.id,
      name: canonical.name,
      kind: SuroySpecialSkillKind.bakho,
    );
  }
}

enum SuroySpecialSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
}

class SuroySpecialSkillResult {
  const SuroySpecialSkillResult({
    required this.kind,
    required this.message,
    required this.statusState,
  });

  final SuroySpecialSkillResultKind kind;
  final String message;
  final SuroyPveStatusState statusState;

  bool get applied => kind == SuroySpecialSkillResultKind.applied;
}

class SuroyTiyanakKagatResult {
  const SuroyTiyanakKagatResult({
    required this.kind,
    required this.pveState,
    required this.message,
    this.damageApplied = 0,
  });

  final SuroySpecialSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final String message;
  final int damageApplied;

  bool get applied => kind == SuroySpecialSkillResultKind.applied;
}
class SuroyTiyanakSkillRuntime {
  const SuroyTiyanakSkillRuntime({
    this.rules = const SuroyPveCombatRules(),
    this.combat = const SuroyPveCombatRuntime(),
  });

  final SuroyPveCombatRules rules;
  final SuroyPveCombatRuntime combat;

  SuroyTiyanakKagatResult useKagat({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.tiyanak) {
      return SuroyTiyanakKagatResult(
        kind: SuroySpecialSkillResultKind.invalidUser,
        pveState: pveState,
        message: 'Only an active Tiyanak can use Kagat.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyTiyanakKagatResult(
        kind: SuroySpecialSkillResultKind.invalidTarget,
        pveState: pveState,
        message: 'Choose an active GABA Being.',
      );
    }

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: SuroyTiyanakSkillContract.kagatDamage,
      range: SuroyTiyanakSkillContract.kagatRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      return SuroyTiyanakKagatResult(
        kind: SuroySpecialSkillResultKind.outOfRange,
        pveState: pveState,
        message: 'Kagat target is out of melee range.',
      );
    }

    return SuroyTiyanakKagatResult(
      kind: SuroySpecialSkillResultKind.applied,
      pveState: result.state,
      damageApplied: result.damageApplied,
      message: 'Kagat dealt ${result.damageApplied} damage.',
    );
  }

  SuroySpecialSkillResult useTaeThrow({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required SuroyPveStatusState statusState,
    required String targetId,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.tiyanak) {
      return SuroySpecialSkillResult(
        kind: SuroySpecialSkillResultKind.invalidUser,
        message: 'Only an active Tiyanak can use Tae Throw.',
        statusState: statusState,
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroySpecialSkillResult(
        kind: SuroySpecialSkillResultKind.invalidTarget,
        message: 'Choose an active GABA Being.',
        statusState: statusState,
      );
    }

    if (rules.hexDistance3x10(attacker.hex, target.hex) >
        SuroyTiyanakSkillContract.taeThrowRange) {
      return SuroySpecialSkillResult(
        kind: SuroySpecialSkillResultKind.outOfRange,
        message: 'Tae Throw target is out of range.',
        statusState: statusState,
      );
    }

    return SuroySpecialSkillResult(
      kind: SuroySpecialSkillResultKind.applied,
      message:
          'Tae Throw applied. Target cannot ATTACK during its next GABA turn.',
      statusState: statusState.disableAttackForTurns(
        targetId,
        SuroyTiyanakSkillContract.taeThrowAttackDisabledTurns,
      ),
    );
  }

  Set<int> bakhoZone({
    required SuroyPlayerBeing tiyanak,
    required Map<int, Set<int>> adjacency,
  }) {
    if (!tiyanak.isActive ||
        tiyanak.kind != SuroyPlayerBeingKind.tiyanak) {
      return const <int>{};
    }
    return <int>{
      tiyanak.hex,
      ...?adjacency[tiyanak.hex],
    };
  }
}

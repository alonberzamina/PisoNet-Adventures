import 'suroy_aswang_skill_contract.dart';
import 'suroy_tikbalang_skill_contract.dart';
import 'suroy_kapre_skill_contract.dart';
import 'suroy_player_being.dart';
import 'suroy_player_basic_attack.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_runtime.dart';

class SuroyPlayerBeingAttackResult {
  const SuroyPlayerBeingAttackResult({
    required this.pveState,
    required this.kind,
    required this.message,
    required this.attackName,
    this.attackerId,
    this.targetId,
    this.amoyDugoBonusApplied = 0,
  });

  final SuroyPveRuntimeState pveState;
  final SuroyPveCombatActionKind kind;
  final String message;
  final String attackName;
  final String? attackerId;
  final String? targetId;
  final int amoyDugoBonusApplied;
}

class SuroyPlayerBeingCombatRuntime {
  const SuroyPlayerBeingCombatRuntime({
    this.combat = const SuroyPveCombatRuntime(),
  });

  final SuroyPveCombatRuntime combat;

  SuroyPlayerBeingAttackResult attack({
    required SuroyPlayerBeing attacker,
    required SuroyPveRuntimeState pveState,
    required String targetId,
    bool aswangAmoyDugoAffinityActive = false,
  }) {
    final basicAttack = SuroyPlayerBasicAttackCatalog.forKind(attacker.kind);

    if (!attacker.isActive) {
      return SuroyPlayerBeingAttackResult(
        pveState: pveState,
        kind: SuroyPveCombatActionKind.invalidTarget,
        attackerId: attacker.runtimeId,
        targetId: targetId,
        attackName: basicAttack.name,
        message: 'This Being cannot act.',
      );
    }

    final isAswang = attacker.kind == SuroyPlayerBeingKind.aswang;
    final isTikbalang = attacker.kind == SuroyPlayerBeingKind.tikbalang;
    final isKapre = attacker.kind == SuroyPlayerBeingKind.kapre;
    final target = pveState.enemies[targetId];
    final amoyDugoBonus = isAswang &&
            aswangAmoyDugoAffinityActive &&
            target != null &&
            target.isActive &&
            target.hp < target.maxHp
        ? SuroyAswangSkillContract.amoyDugoBonusDamage
        : 0;

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: isAswang
          ? SuroyAswangSkillContract.kalmotDamage + amoyDugoBonus
          : isTikbalang
              ? SuroyTikbalangSkillContract.sipaDamage
              : isKapre
                  ? SuroyKapreSkillContract.hampasDamage
                  : attacker.attackDamage,
      range: isAswang
          ? SuroyAswangSkillContract.kalmotRange
          : isTikbalang
              ? SuroyTikbalangSkillContract.sipaRange
              : isKapre
                  ? SuroyKapreSkillContract.hampasRange
                  : attacker.attackRange,
    );

    return SuroyPlayerBeingAttackResult(
      pveState: result.state,
      kind: result.kind,
      attackerId: attacker.runtimeId,
      targetId: targetId,
      attackName: basicAttack.name,
      amoyDugoBonusApplied:
          result.kind == SuroyPveCombatActionKind.invalidTarget
              ? 0
              : amoyDugoBonus,
      message: amoyDugoBonus > 0 &&
              result.kind != SuroyPveCombatActionKind.invalidTarget
          ? '${result.message} AMOY DUGO +$amoyDugoBonus.'
          : result.message,
    );
  }
}

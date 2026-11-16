import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_aswang_skill_contract.dart';
import 'suroy_aswang_skill_state.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_pve_combat_runtime.dart';
import 'suroy_pve_runtime.dart';

enum SuroyAswangSkillResultKind {
  applied,
  invalidUser,
  invalidTarget,
  outOfRange,
  cooldown,
}

class SuroyAswangTikTikResult {
  const SuroyAswangTikTikResult({
    required this.kind,
    required this.pveState,
    required this.partyState,
    required this.message,
    this.damageApplied = 0,
    this.healingApplied = 0,
    this.amoyDugoBonusApplied = 0,
  });

  final SuroyAswangSkillResultKind kind;
  final SuroyPveRuntimeState pveState;
  final SuroyPlayerPartyState partyState;
  final String message;
  final int damageApplied;
  final int healingApplied;
  final int amoyDugoBonusApplied;

  bool get applied => kind == SuroyAswangSkillResultKind.applied;
}

class SuroyAswangBalatKayoResult {
  const SuroyAswangBalatKayoResult({
    required this.kind,
    required this.skillState,
    required this.message,
  });

  final SuroyAswangSkillResultKind kind;
  final SuroyAswangSkillState skillState;
  final String message;

  bool get applied => kind == SuroyAswangSkillResultKind.applied;
}

class SuroyAswangSkillRuntime {
  const SuroyAswangSkillRuntime({
    this.combat = const SuroyPveCombatRuntime(),
    this.partyRuntime = const SuroyPlayerPartyRuntime(),
  });

  final SuroyPveCombatRuntime combat;
  final SuroyPlayerPartyRuntime partyRuntime;

  SuroyAswangTikTikResult useTikTik({
    required SuroyPlayerBeing attacker,
    required SuroyPlayerPartyState partyState,
    required SuroyPveRuntimeState pveState,
    required String targetId,
    bool amoyDugoAffinityActive = false,
  }) {
    if (!attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.aswang) {
      return SuroyAswangTikTikResult(
        kind: SuroyAswangSkillResultKind.invalidUser,
        pveState: pveState,
        partyState: partyState,
        message: 'Only an active Aswang can use Tik-tik.',
      );
    }

    final target = pveState.enemies[targetId];
    if (target == null || !target.isActive) {
      return SuroyAswangTikTikResult(
        kind: SuroyAswangSkillResultKind.invalidTarget,
        pveState: pveState,
        partyState: partyState,
        message: 'Choose an active GABA Being.',
      );
    }

    final amoyDugoBonus =
        amoyDugoAffinityActive && target.hp < target.maxHp
            ? SuroyAswangSkillContract.amoyDugoBonusDamage
            : 0;

    final result = combat.playerAttack(
      state: pveState,
      playerHex: attacker.hex,
      targetId: targetId,
      damage: SuroyAswangSkillContract.tikTikDamage + amoyDugoBonus,
      range: SuroyAswangSkillContract.tikTikRange,
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      // Classify the rejection using the same rules that resolved the attack.
      // Veiled blocks non-adjacent attacks even within Tik-tik's normal range.
      final distance = combat.rules.hexDistance3x10(attacker.hex, target.hex);
      final outOfRange = distance > SuroyAswangSkillContract.tikTikRange;
      final blockedByVeil =
          target.modifiers.contains(SuroyGabaModifier.veiled) &&
          !combat.rules.modifiers.playerAttackAllowed(
            enemy: target,
            distance: distance,
          );
      return SuroyAswangTikTikResult(
        kind: outOfRange
            ? SuroyAswangSkillResultKind.outOfRange
            : SuroyAswangSkillResultKind.invalidTarget,
        pveState: pveState,
        partyState: partyState,
        message: outOfRange
            ? 'Tik-tik target is out of range.'
            : blockedByVeil
                ? 'This GABA Being is Veiled. Move adjacent to use Tik-tik.'
                : 'Tik-tik cannot hit this target.',
      );
    }

    final beforeHp = partyState.beings[attacker.runtimeId]?.hp ?? attacker.hp;
    final healedParty = partyRuntime.heal(
      state: partyState,
      runtimeId: attacker.runtimeId,
      amount: SuroyAswangSkillContract.tikTikHeal,
    );
    final afterHp =
        healedParty.beings[attacker.runtimeId]?.hp ?? beforeHp;

    return SuroyAswangTikTikResult(
      kind: SuroyAswangSkillResultKind.applied,
      pveState: result.state,
      partyState: healedParty,
      damageApplied: result.damageApplied,
      healingApplied: afterHp - beforeHp,
      amoyDugoBonusApplied: amoyDugoBonus,
      message:
          'Tik-tik dealt ${result.damageApplied} damage'
          '${amoyDugoBonus > 0 ? " (AMOY DUGO +$amoyDugoBonus)" : ""} '
          'and restored ${afterHp - beforeHp} HP.',
    );
  }

  SuroyAswangBalatKayoResult useBalatKayo({
    required SuroyPlayerBeing aswang,
    required SuroyAswangSkillState skillState,
    required int round,
  }) {
    if (!aswang.isActive ||
        aswang.kind != SuroyPlayerBeingKind.aswang) {
      return SuroyAswangBalatKayoResult(
        kind: SuroyAswangSkillResultKind.invalidUser,
        skillState: skillState,
        message: 'Only an active Aswang can use Balat-Kayo.',
      );
    }

    if (skillState.isBalatKayoOnCooldown(aswang.runtimeId, round)) {
      final ready =
          skillState.balatKayoReadyRound(aswang.runtimeId) ?? round;
      return SuroyAswangBalatKayoResult(
        kind: SuroyAswangSkillResultKind.cooldown,
        skillState: skillState,
        message: 'Balat-Kayo is unavailable until ROUND $ready.',
      );
    }

    return SuroyAswangBalatKayoResult(
      kind: SuroyAswangSkillResultKind.applied,
      skillState: skillState.activateBalatKayo(
        aswang.runtimeId,
        round,
      ),
      message:
          'Balat-Kayo active. Aswang cannot voluntarily MOVE or ATTACK '
          'and cannot be selected by direct GABA attacks this round.',
    );
  }
}

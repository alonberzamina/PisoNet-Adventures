import 'suroy_book1_biringan_boss_action_policy.dart';
import 'suroy_dula_gameplay_parity.dart';
import 'suroy_duwende_skill_state.dart';
import 'suroy_kapre_skill_state.dart';
import 'suroy_manananggal_skill_contract.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';

class SuroyBook1BossNormalAttackResult {
  const SuroyBook1BossNormalAttackResult({
    required this.applied,
    required this.partyState,
    required this.shields,
    this.targetBeingId,
    this.damageApplied = 0,
    this.blockedDamage = 0,
    this.attackId,
    this.suppressedByUsok = false,
  });

  final bool applied;
  final SuroyPlayerPartyState partyState;
  final SuroyDuwendeSkillState shields;
  final String? targetBeingId;
  final int damageApplied;
  final int blockedDamage;
  final String? attackId;
  final bool suppressedByUsok;
}

/// Applies only the already-selected authored Book 1 boss normal attack.
///
/// Boss action choice stays in SuroyBook1BiringanBossActionPolicy. This runtime
/// owns Tabi-Tabi absorption, ranged Usok suppression, shared-party HP/status
/// application and canonical copied-profile presentation ID lookup. It never
/// routes the boss through ordinary GABA enemy identity.
class SuroyBook1BossNormalAttackRuntime {
  const SuroyBook1BossNormalAttackRuntime();

  SuroyBook1BossNormalAttackResult resolve({
    required SuroyBook1BossActionDecision decision,
    required SuroyPlayerPartyState partyState,
    SuroyDuwendeSkillState shields = const SuroyDuwendeSkillState(),
    SuroyKapreSkillState usokState = const SuroyKapreSkillState(),
    int? attackerHex,
  }) {
    if (decision.kind != SuroyBook1BossActionKind.dagit &&
        decision.kind != SuroyBook1BossActionKind.hagupit) {
      return SuroyBook1BossNormalAttackResult(
        applied: false,
        partyState: partyState,
        shields: shields,
      );
    }

    // Dula parity: Dagit is melee and remains usable in Usok. Hagupit is the
    // ranged lash, so an Upper Body standing inside Usok cannot fire it.
    if (decision.kind == SuroyBook1BossActionKind.hagupit &&
        attackerHex != null &&
        usokState.isInsideUsok(attackerHex)) {
      return SuroyBook1BossNormalAttackResult(
        applied: false,
        partyState: partyState,
        shields: shields,
        suppressedByUsok: true,
      );
    }

    final targetId = decision.targetBeingId;
    if (targetId == null) {
      return SuroyBook1BossNormalAttackResult(
        applied: false,
        partyState: partyState,
        shields: shields,
      );
    }

    final target = partyState.beings[targetId];
    if (target == null || !target.isActive) {
      return SuroyBook1BossNormalAttackResult(
        applied: false,
        partyState: partyState,
        shields: shields,
      );
    }

    final requested = decision.scaledDamage;
    if (requested <= 0) {
      return SuroyBook1BossNormalAttackResult(
        applied: false,
        partyState: partyState,
        shields: shields,
      );
    }
    final absorption = shields.absorbDamage(
      runtimeId: targetId,
      damage: requested,
    );
    final actual = absorption.damageAfterShield <= 0
        ? 0
        : absorption.damageAfterShield > target.hp
            ? target.hp
            : absorption.damageAfterShield;
    final nextParty = actual <= 0
        ? partyState
        : const SuroyPlayerPartyRuntime().applyDamage(
            state: partyState,
            runtimeId: targetId,
            damage: actual,
          );

    return SuroyBook1BossNormalAttackResult(
      applied: true,
      partyState: nextParty,
      shields: absorption.state,
      targetBeingId: targetId,
      damageApplied: actual,
      blockedDamage: absorption.blockedDamage,
      attackId: _canonicalAttackId(decision.kind),
    );
  }

  String? _canonicalAttackId(SuroyBook1BossActionKind kind) {
    final damage = switch (kind) {
      SuroyBook1BossActionKind.dagit =>
        SuroyManananggalSkillContract.dagitDamage,
      SuroyBook1BossActionKind.hagupit =>
        SuroyManananggalSkillContract.hagupitDamage,
      _ => -1,
    };
    final range = switch (kind) {
      SuroyBook1BossActionKind.dagit =>
        SuroyManananggalSkillContract.dagitRange,
      SuroyBook1BossActionKind.hagupit =>
        SuroyManananggalSkillContract.hagupitRange,
      _ => -1,
    };

    if (damage < 0 || range < 0) return null;

    return SuroyDulaGameplayParity.attackIdMatchingContract(
      kind: SuroyPlayerBeingKind.manananggal,
      damage: damage,
      maximumDistance: range,
    );
  }
}

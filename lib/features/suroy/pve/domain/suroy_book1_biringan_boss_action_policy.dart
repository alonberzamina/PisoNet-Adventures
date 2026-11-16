import '../../court/domain/suroy_hex_rules.dart';
import '../../objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'suroy_book1_boss_combatant.dart';
import 'suroy_book1_boss_skill_state.dart';
import 'suroy_manananggal_skill_contract.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';

enum SuroyBook1BossActionKind {
  none,
  pagaspas,
  dagit,
  hagupit,
}

class SuroyBook1BossActionDecision {
  const SuroyBook1BossActionDecision({
    required this.kind,
    this.targetBeingId,
    this.targetHex,
    this.damage = 0,
    this.damageMultiplierPercent = 100,
  });

  final SuroyBook1BossActionKind kind;
  final String? targetBeingId;
  final int? targetHex;
  final int damage;
  final int damageMultiplierPercent;

  int get scaledDamage =>
      (damage * damageMultiplierPercent / 100).round();
}

/// Story-owned action policy for the authored Book 1 Biringan Manananggal.
///
/// It deliberately stays outside ordinary GABA identity and turn resolution.
/// Existing Suroy Manananggal contracts remain authoritative for damage/range.
class SuroyBook1BiringanBossActionPolicy {
  const SuroyBook1BiringanBossActionPolicy();

  SuroyBook1BossActionDecision choose({
    required SuroyBook1BossCombatant boss,
    required SuroyBook1BossSkillState skillState,
    required int round,
    required SuroyPlayerPartyState partyState,
  }) {
    if (!boss.isActive ||
        boss.boss != SuroyBook1EndgameBoss.manananggal) {
      return const SuroyBook1BossActionDecision(
        kind: SuroyBook1BossActionKind.none,
      );
    }

    final footprint = <int>{
      boss.hex,
      ...SuroyHexRules.adjacentHexes(boss.hex),
    };
    final pagaspasHasTarget = partyState.activeBeings.any(
      (being) => being.occupiedHexes.any(footprint.contains),
    );
    if (pagaspasHasTarget &&
        !skillState.isPagaspasOnCooldown(boss.runtimeId, round)) {
      return const SuroyBook1BossActionDecision(
        kind: SuroyBook1BossActionKind.pagaspas,
      );
    }

    final candidates = <_BossNormalAttackCandidate>[];
    for (final being in partyState.activeBeings) {
      _addPhysicalTargetCandidates(
        candidates: candidates,
        bossHex: boss.hex,
        being: being,
        targetHex: being.hex,
        damageMultiplierPercent: 100,
      );
      if (being.hasSplitBody) {
        _addPhysicalTargetCandidates(
          candidates: candidates,
          bossHex: boss.hex,
          being: being,
          targetHex: being.secondaryHex!,
          damageMultiplierPercent: 150,
        );
      }
    }

    if (candidates.isEmpty) {
      return const SuroyBook1BossActionDecision(
        kind: SuroyBook1BossActionKind.none,
      );
    }

    candidates.sort((a, b) {
      final damageCompare = b.scaledDamage.compareTo(a.scaledDamage);
      if (damageCompare != 0) return damageCompare;
      final distanceCompare = a.distance.compareTo(b.distance);
      if (distanceCompare != 0) return distanceCompare;
      final targetCompare = a.targetBeingId.compareTo(b.targetBeingId);
      if (targetCompare != 0) return targetCompare;
      return a.kind.index.compareTo(b.kind.index);
    });

    final best = candidates.first;
    return SuroyBook1BossActionDecision(
      kind: best.kind,
      targetBeingId: best.targetBeingId,
      targetHex: best.targetHex,
      damage: best.damage,
      damageMultiplierPercent: best.damageMultiplierPercent,
    );
  }

  void _addPhysicalTargetCandidates({
    required List<_BossNormalAttackCandidate> candidates,
    required int bossHex,
    required SuroyPlayerBeing being,
    required int targetHex,
    required int damageMultiplierPercent,
  }) {
    final distance = SuroyHexRules.distance(bossHex, targetHex);

    if (distance <= SuroyManananggalSkillContract.dagitRange) {
      candidates.add(
        _BossNormalAttackCandidate(
          kind: SuroyBook1BossActionKind.dagit,
          targetBeingId: being.runtimeId,
          targetHex: targetHex,
          damage: SuroyManananggalSkillContract.dagitDamage,
          damageMultiplierPercent: damageMultiplierPercent,
          distance: distance,
        ),
      );
    }

    if (distance <= SuroyManananggalSkillContract.hagupitRange) {
      candidates.add(
        _BossNormalAttackCandidate(
          kind: SuroyBook1BossActionKind.hagupit,
          targetBeingId: being.runtimeId,
          targetHex: targetHex,
          damage: SuroyManananggalSkillContract.hagupitDamage,
          damageMultiplierPercent: damageMultiplierPercent,
          distance: distance,
        ),
      );
    }
  }
}

class _BossNormalAttackCandidate {
  const _BossNormalAttackCandidate({
    required this.kind,
    required this.targetBeingId,
    required this.targetHex,
    required this.damage,
    required this.damageMultiplierPercent,
    required this.distance,
  });

  final SuroyBook1BossActionKind kind;
  final String targetBeingId;
  final int targetHex;
  final int damage;
  final int damageMultiplierPercent;
  final int distance;

  int get scaledDamage =>
      (damage * damageMultiplierPercent / 100).round();
}

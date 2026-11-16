import 'suroy_duwende_skill_contract.dart';

class SuroyDuwendeDamageAbsorptionResult {
  const SuroyDuwendeDamageAbsorptionResult({
    required this.state,
    required this.damageAfterShield,
    required this.blockedDamage,
  });

  final SuroyDuwendeSkillState state;
  final int damageAfterShield;
  final int blockedDamage;
}

class SuroyDuwendeSkillState {
  const SuroyDuwendeSkillState({
    this.punsoLastUsedRoundByBeingId = const <String, int>{},
    this.tabiTabiLastUsedRoundByBeingId = const <String, int>{},
    this.tabiTabiShieldByBeingId = const <String, int>{},
  });

  final Map<String, int> punsoLastUsedRoundByBeingId;
  final Map<String, int> tabiTabiLastUsedRoundByBeingId;
  final Map<String, int> tabiTabiShieldByBeingId;

  bool isPunsoOnCooldown(String runtimeId, int round) {
    final used = punsoLastUsedRoundByBeingId[runtimeId];
    return used != null &&
        round < used + SuroyDuwendeSkillContract.reuseRounds;
  }

  bool isTabiTabiOnCooldown(String runtimeId, int round) {
    final used = tabiTabiLastUsedRoundByBeingId[runtimeId];
    return used != null &&
        round < used + SuroyDuwendeSkillContract.reuseRounds;
  }

  int? punsoReadyRound(String runtimeId) {
    final used = punsoLastUsedRoundByBeingId[runtimeId];
    return used == null
        ? null
        : used + SuroyDuwendeSkillContract.reuseRounds;
  }

  int? tabiTabiReadyRound(String runtimeId) {
    final used = tabiTabiLastUsedRoundByBeingId[runtimeId];
    return used == null
        ? null
        : used + SuroyDuwendeSkillContract.reuseRounds;
  }

  int shieldFor(String runtimeId) =>
      tabiTabiShieldByBeingId[runtimeId] ?? 0;

  SuroyDuwendeSkillState usePunso({
    required String runtimeId,
    required int round,
  }) =>
      SuroyDuwendeSkillState(
        punsoLastUsedRoundByBeingId: Map<String, int>.unmodifiable(
          <String, int>{
            ...punsoLastUsedRoundByBeingId,
            runtimeId: round,
          },
        ),
        tabiTabiLastUsedRoundByBeingId: tabiTabiLastUsedRoundByBeingId,
        tabiTabiShieldByBeingId: tabiTabiShieldByBeingId,
      );

  SuroyDuwendeSkillState useTabiTabiPo({
    required String runtimeId,
    required int round,
    required Set<String> protectedBeingIds,
  }) =>
      SuroyDuwendeSkillState(
        punsoLastUsedRoundByBeingId: punsoLastUsedRoundByBeingId,
        tabiTabiLastUsedRoundByBeingId: Map<String, int>.unmodifiable(
          <String, int>{
            ...tabiTabiLastUsedRoundByBeingId,
            runtimeId: round,
          },
        ),
        tabiTabiShieldByBeingId: Map<String, int>.unmodifiable(
          <String, int>{
            ...tabiTabiShieldByBeingId,
            for (final id in protectedBeingIds)
              id: SuroyDuwendeSkillContract.tabiTabiShield,
          },
        ),
      );

  SuroyDuwendeDamageAbsorptionResult absorbDamage({
    required String runtimeId,
    required int damage,
  }) {
    if (damage <= 0) {
      return SuroyDuwendeDamageAbsorptionResult(
        state: this,
        damageAfterShield: 0,
        blockedDamage: 0,
      );
    }

    final shield = shieldFor(runtimeId);
    if (shield <= 0) {
      return SuroyDuwendeDamageAbsorptionResult(
        state: this,
        damageAfterShield: damage,
        blockedDamage: 0,
      );
    }

    final blocked = damage < shield ? damage : shield;
    final nextShields = <String, int>{...tabiTabiShieldByBeingId}
      ..remove(runtimeId);

    return SuroyDuwendeDamageAbsorptionResult(
      state: SuroyDuwendeSkillState(
        punsoLastUsedRoundByBeingId: punsoLastUsedRoundByBeingId,
        tabiTabiLastUsedRoundByBeingId: tabiTabiLastUsedRoundByBeingId,
        tabiTabiShieldByBeingId: Map<String, int>.unmodifiable(nextShields),
      ),
      damageAfterShield: damage - blocked,
      blockedDamage: blocked,
    );
  }

  /// Tabi-Tabi Po expires at the beginning of the next player round.
  SuroyDuwendeSkillState afterRoundTransition() =>
      SuroyDuwendeSkillState(
        punsoLastUsedRoundByBeingId: punsoLastUsedRoundByBeingId,
        tabiTabiLastUsedRoundByBeingId: tabiTabiLastUsedRoundByBeingId,
      );
}

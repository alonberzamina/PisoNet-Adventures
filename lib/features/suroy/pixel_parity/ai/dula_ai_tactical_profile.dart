/// Personality weights are independent from difficulty. They change how legal
/// actions are valued, never the rules, resources, or information available.
class DulaAiTacticalProfile {
  const DulaAiTacticalProfile({
    required this.id,
    required this.homeGuardHoldWeight,
    required this.homeGuardRecoveryWeight,
    required this.summonGuardWeight,
    required this.attackPressureWeight,
    required this.directAttackWeight,
    required this.trapWeight,
    required this.forwardPressureWeight,
  });

  final String id;
  final int homeGuardHoldWeight;
  final int homeGuardRecoveryWeight;
  final int summonGuardWeight;
  final int attackPressureWeight;
  final int directAttackWeight;
  final int trapWeight;
  final int forwardPressureWeight;

  static const neutral = DulaAiTacticalProfile(
    id: 'neutral',
    homeGuardHoldWeight: 0,
    homeGuardRecoveryWeight: 0,
    summonGuardWeight: 0,
    attackPressureWeight: 0,
    directAttackWeight: 0,
    trapWeight: 0,
    forwardPressureWeight: 0,
  );

  static const maya = DulaAiTacticalProfile(
    id: 'maya_patient_defensive',
    homeGuardHoldWeight: 180,
    homeGuardRecoveryWeight: 100,
    summonGuardWeight: 70,
    attackPressureWeight: -4,
    directAttackWeight: -8,
    trapWeight: 18,
    forwardPressureWeight: 0,
  );

  static const diego = DulaAiTacticalProfile(
    id: 'diego_direct_aggressive',
    homeGuardHoldWeight: 55,
    homeGuardRecoveryWeight: 28,
    summonGuardWeight: 18,
    attackPressureWeight: 12,
    directAttackWeight: 20,
    trapWeight: -3,
    forwardPressureWeight: 10,
  );
}

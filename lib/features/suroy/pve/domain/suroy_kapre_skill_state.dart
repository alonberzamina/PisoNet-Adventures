import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_kapre_skill_contract.dart';

enum SuroyUsokAttackBand {
  melee,
  range1,
  range2,
}

class SuroyUsokCloud {
  const SuroyUsokCloud({
    required this.sourceRuntimeId,
    required this.centerHex,
    required this.hexes,
    required this.remainingRoundTransitions,
  });

  final String sourceRuntimeId;
  final int centerHex;
  final Set<int> hexes;
  final int remainingRoundTransitions;

  SuroyUsokCloud copyWith({
    int? remainingRoundTransitions,
  }) =>
      SuroyUsokCloud(
        sourceRuntimeId: sourceRuntimeId,
        centerHex: centerHex,
        hexes: hexes,
        remainingRoundTransitions:
            remainingRoundTransitions ?? this.remainingRoundTransitions,
      );
}

class SuroyKapreSkillState {
  const SuroyKapreSkillState({
    this.usokCloud,
  });

  final SuroyUsokCloud? usokCloud;

  bool get hasActiveUsok => usokCloud != null;

  Set<int> get usokHexes =>
      usokCloud?.hexes ?? const <int>{};

  bool isInsideUsok(int hex) => usokHexes.contains(hex);

  SuroyKapreSkillState activateUsok({
    required String sourceRuntimeId,
    required int centerHex,
    required Set<int> hexes,
  }) =>
      SuroyKapreSkillState(
        usokCloud: SuroyUsokCloud(
          sourceRuntimeId: sourceRuntimeId,
          centerHex: centerHex,
          hexes: Set<int>.unmodifiable(hexes),
          remainingRoundTransitions:
              SuroyKapreSkillContract.usokDurationRoundTransitions,
        ),
      );

  SuroyKapreSkillState afterRoundTransition() {
    final cloud = usokCloud;
    if (cloud == null) return this;

    final remaining = cloud.remainingRoundTransitions - 1;
    if (remaining <= 0) {
      return const SuroyKapreSkillState();
    }

    return SuroyKapreSkillState(
      usokCloud: cloud.copyWith(
        remainingRoundTransitions: remaining,
      ),
    );
  }

  SuroyKapreSkillState disperseUsokOverlapping(
    Set<int> affectedHexes,
  ) {
    final cloud = usokCloud;
    if (cloud == null ||
        !cloud.hexes.any(affectedHexes.contains)) {
      return this;
    }
    return const SuroyKapreSkillState();
  }

  bool suppressesEnemyAttack({
    required SuroyGabaBeingKind attackerKind,
    required int attackerHex,
    required SuroyUsokAttackBand attackBand,
  }) {
    if (!isInsideUsok(attackerHex)) return false;
    if (attackerKind == SuroyGabaBeingKind.kapre) return false;
    return attackBand == SuroyUsokAttackBand.range1 ||
        attackBand == SuroyUsokAttackBand.range2;
  }
}

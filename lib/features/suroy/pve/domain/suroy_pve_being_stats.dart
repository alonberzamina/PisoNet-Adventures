import '../../objectives/domain/suroy_objective_pressure.dart';

enum SuroyPveAttackBand {
  melee,
  range1,
  range2,
}

class SuroyPveBeingStats {
  const SuroyPveBeingStats({
    required this.maxHp,
    required this.attackDamage,
    required this.attackRange,
    this.attackBand = SuroyPveAttackBand.melee,
  });

  final int maxHp;
  final int attackDamage;
  final int attackRange;
  final SuroyPveAttackBand attackBand;
}

class SuroyPveBeingStatsCatalog {
  const SuroyPveBeingStatsCatalog._();

  static SuroyPveBeingStats forBeing(SuroyGabaBeingKind being) {
    switch (being) {
      case SuroyGabaBeingKind.duwende:
        return const SuroyPveBeingStats(
          maxHp: 30,
          attackDamage: 10,
          attackRange: 1,
          attackBand: SuroyPveAttackBand.range1,
        );
      case SuroyGabaBeingKind.aswang:
        return const SuroyPveBeingStats(
          maxHp: 50,
          attackDamage: 20,
          attackRange: 1,
          attackBand: SuroyPveAttackBand.melee,
        );
      case SuroyGabaBeingKind.tiyanak:
        return const SuroyPveBeingStats(
          maxHp: 35,
          attackDamage: 10,
          attackRange: 2,
          attackBand: SuroyPveAttackBand.range2,
        );
      case SuroyGabaBeingKind.tikbalang:
        return const SuroyPveBeingStats(
          maxHp: 60,
          attackDamage: 20,
          attackRange: 1,
          attackBand: SuroyPveAttackBand.melee,
        );
      case SuroyGabaBeingKind.sirena:
        return const SuroyPveBeingStats(
          maxHp: 45,
          attackDamage: 10,
          attackRange: 2,
          attackBand: SuroyPveAttackBand.range2,
        );
      case SuroyGabaBeingKind.kapre:
        return const SuroyPveBeingStats(
          maxHp: 80,
          attackDamage: 20,
          attackRange: 1,
          attackBand: SuroyPveAttackBand.melee,
        );
    }
  }
}

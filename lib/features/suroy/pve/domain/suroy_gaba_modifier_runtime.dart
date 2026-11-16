import '../../objectives/domain/suroy_objective_pressure.dart';
import 'suroy_pve_enemy.dart';

class SuroyGabaModifierRuntime {
  const SuroyGabaModifierRuntime();

  /// First-pass live replay semantics.
  ///
  /// These values are explicit and deterministic so later balancing can tune
  /// one place without rewriting Story or Dula rules.
  int attackDamagePercent(SuroyPveEnemy enemy) {
    var percent = 100;
    if (enemy.modifiers.contains(SuroyGabaModifier.frenzied)) {
      percent += 25;
    }
    if (enemy.modifiers.contains(SuroyGabaModifier.corrupting)) {
      percent += 15;
    }
    return percent;
  }

  bool prefersLowestHp(SuroyPveEnemy enemy) =>
      enemy.modifiers.contains(SuroyGabaModifier.malicious);

  bool canMove(SuroyPveEnemy enemy) =>
      !enemy.modifiers.contains(SuroyGabaModifier.anchored);

  int maxMoveSteps(SuroyPveEnemy enemy) =>
      enemy.modifiers.contains(SuroyGabaModifier.relentless) ? 2 : 1;

  /// Veiled GABA can only be struck from adjacent range until another system
  /// explicitly removes the modifier in a later milestone.
  bool playerAttackAllowed({
    required SuroyPveEnemy enemy,
    required int distance,
  }) {
    if (enemy.modifiers.contains(SuroyGabaModifier.veiled) && distance > 1) {
      return false;
    }
    return true;
  }

  bool echoesAttack(SuroyPveEnemy enemy) =>
      enemy.modifiers.contains(SuroyGabaModifier.echo);

  int echoDamage(int firstDamage) {
    if (firstDamage <= 0) return 0;
    return ((firstDamage * 50) + 50) ~/ 100;
  }
}

import 'suroy_pve_enemy.dart';
import 'suroy_gaba_modifier_runtime.dart';
import 'suroy_pve_runtime.dart';

enum SuroyPveCombatActionKind {
  invalidTarget,
  damaged,
  defeated,
}

class SuroyPveCombatResult {
  const SuroyPveCombatResult({
    required this.state,
    required this.kind,
    required this.message,
    this.targetId,
    this.damageApplied = 0,
  });

  final SuroyPveRuntimeState state;
  final SuroyPveCombatActionKind kind;
  final String message;
  final String? targetId;
  final int damageApplied;
}

class SuroyPveCombatRules {
  const SuroyPveCombatRules({
    this.modifiers = const SuroyGabaModifierRuntime(),
  });

  final SuroyGabaModifierRuntime modifiers;

  bool canPlayerAttack({
    required int playerHex,
    required SuroyPveEnemy enemy,
    int range = 1,
  }) {
    if (!enemy.isActive) return false;
    final distance = hexDistance3x10(playerHex, enemy.hex);
    if (!modifiers.playerAttackAllowed(enemy: enemy, distance: distance)) {
      return false;
    }
    return distance <= range;
  }

  int hexDistance3x10(int a, int b) {
    final ar = a ~/ 3;
    final ac = a % 3;
    final br = b ~/ 3;
    final bc = b % 3;

    final ax = ac - ((ar - (ar & 1)) ~/ 2);
    final az = ar;
    final ay = -ax - az;

    final bx = bc - ((br - (br & 1)) ~/ 2);
    final bz = br;
    final by = -bx - bz;

    final dx = (ax - bx).abs();
    final dy = (ay - by).abs();
    final dz = (az - bz).abs();
    return (dx + dy + dz) ~/ 2;
  }
}

class SuroyPveCombatRuntime {
  const SuroyPveCombatRuntime({
    this.rules = const SuroyPveCombatRules(),
    this.runtime = const SuroyPveRuntime(),
  });

  final SuroyPveCombatRules rules;
  final SuroyPveRuntime runtime;

  SuroyPveCombatResult playerAttack({
    required SuroyPveRuntimeState state,
    required int playerHex,
    required String targetId,
    required int damage,
    int range = 1,
  }) {
    final target = state.enemies[targetId];
    if (target == null ||
        !rules.canPlayerAttack(
          playerHex: playerHex,
          enemy: target,
          range: range,
        )) {
      return SuroyPveCombatResult(
        state: state,
        kind: SuroyPveCombatActionKind.invalidTarget,
        targetId: targetId,
        message: 'Target is not in range.',
      );
    }

    final applied = damage < 0 ? 0 : damage;
    final nextHp = (target.hp - applied).clamp(0, target.maxHp);

    if (nextHp == 0) {
      final defeatedState = runtime.defeatEnemy(state, targetId);
      return SuroyPveCombatResult(
        state: defeatedState,
        kind: SuroyPveCombatActionKind.defeated,
        targetId: targetId,
        damageApplied: target.hp,
        message: 'GABA Being defeated.',
      );
    }

    final nextEnemies = <String, SuroyPveEnemy>{
      ...state.enemies,
      targetId: target.copyWith(hp: nextHp),
    };

    return SuroyPveCombatResult(
      state: SuroyPveRuntimeState(
        enemies: nextEnemies,
        book1Bosses: state.book1Bosses,
        waves: state.waves,
        completedWaveIds: state.completedWaveIds,
        nextRuntimeOrdinal: state.nextRuntimeOrdinal,
      ),
      kind: SuroyPveCombatActionKind.damaged,
      targetId: targetId,
      damageApplied: applied,
      message: 'GABA Being takes $applied damage.',
    );
  }
}

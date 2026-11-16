/// Phase-local action usage for authored Book 1 GABA bosses.
///
/// Bosses share the existing five-action hostile allowance with ordinary
/// GABA, but each boss follows the same readable cadence as a normal Being:
/// at most one move followed by at most one attack or skill. An attack or
/// skill ends that boss's activation, so it can never recycle through the
/// remaining hostile allowance.
class SuroyBook1BossPhaseUsage {
  final Set<String> _movedBossIds = <String>{};
  final Set<String> _attackedBossIds = <String>{};

  bool canMove(String runtimeId) =>
      !_movedBossIds.contains(runtimeId) &&
      !_attackedBossIds.contains(runtimeId);

  bool canAttack(String runtimeId) =>
      !_attackedBossIds.contains(runtimeId);

  bool activationComplete(String runtimeId) =>
      _attackedBossIds.contains(runtimeId);

  void recordMove(String runtimeId) {
    if (!canMove(runtimeId)) {
      throw StateError('Book 1 boss cannot move again this hostile phase.');
    }
    _movedBossIds.add(runtimeId);
  }

  void recordAttack(String runtimeId) {
    if (!canAttack(runtimeId)) {
      throw StateError(
        'Book 1 boss cannot attack or use another skill this hostile phase.',
      );
    }
    _attackedBossIds.add(runtimeId);
  }
}

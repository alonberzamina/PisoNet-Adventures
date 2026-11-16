/// Shared hostile action allowance; combat legality stays in existing engines.
class SuroyGabaActionBudget {
  SuroyGabaActionBudget(Iterable<String> actorIds, {required int round})
      : _actors = (actorIds.toSet().toList()..sort()) {
    if (_actors.isNotEmpty) _cursor = (round - 1).abs() % _actors.length;
  }

  static const int allowance = 5;
  final List<String> _actors;
  int _cursor = 0;
  int _idleAttempts = 0;
  int spent = 0;
  String? _pending;

  int get remaining => allowance - spent;

  String? nextActor() {
    if (_pending != null) throw StateError('Resolve the pending GABA action first.');
    if (remaining == 0 || _actors.isEmpty || _idleAttempts >= _actors.length) {
      return null;
    }
    final actor = _actors[_cursor];
    _cursor = (_cursor + 1) % _actors.length;
    _pending = actor;
    return actor;
  }

  void complete({required bool acted}) {
    if (_pending == null) throw StateError('No pending GABA action.');
    _pending = null;
    if (acted) {
      spent++;
      _idleAttempts = 0;
    } else {
      _idleAttempts++;
    }
  }
}

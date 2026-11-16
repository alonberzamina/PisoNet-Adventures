import 'dart:async';

/// One cancellable pending handoff. Owns no combat, persistence or round logic.
class SuroyAutomaticTurnHandoff {
  Timer? _timer;
  bool get pending => _timer != null;
  void cancel() { _timer?.cancel(); _timer = null; }
  void request({required bool Function() isCurrent,
      required bool Function() ready, required void Function() handoff}) {
    if (pending) return;
    _timer = Timer.periodic(const Duration(milliseconds: 32), (_) {
      if (!isCurrent()) {cancel();return;}
      if (!ready()) return;
      cancel();
      handoff();
    });
  }
}

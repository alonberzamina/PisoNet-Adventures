/// Canonical Dula turn-clock rules. Keeping the duration policy outside the UI
/// makes round boundaries and restored sessions deterministic and testable.
class DulaTurnTimerRules {
  DulaTurnTimerRules._();

  static const normalTurnSeconds=180;
  static const shortenedTurnSeconds=90;
  static const shortenedFromRound=20;

  static int durationForRound(int round)=>
      round>=shortenedFromRound?shortenedTurnSeconds:normalTurnSeconds;

  static int normalizeRestoredSeconds({
    required int round,
    required int seconds,
  })=>seconds.clamp(0,durationForRound(round)).toInt();
}

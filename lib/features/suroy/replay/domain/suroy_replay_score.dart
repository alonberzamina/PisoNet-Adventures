import '../../objectives/domain/suroy_objective_engine.dart';
import 'suroy_replay_session.dart';

class SuroyReplayScore {
  const SuroyReplayScore({
    required this.total,
    required this.objectiveBonus,
    required this.keyBonus,
    required this.waveBonus,
    required this.eliminationBonus,
  });

  final int total;
  final int objectiveBonus;
  final int keyBonus;
  final int waveBonus;
  final int eliminationBonus;
}

class SuroyReplayScoreRuntime {
  const SuroyReplayScoreRuntime();

  SuroyReplayScore calculate(SuroyReplaySession session) {
    final objectiveBonus =
        session.objectiveState.status == SuroyObjectiveStatus.completed
            ? 1000
            : 0;
    final keyBonus = session.objectiveState.foundItems.isNotEmpty ? 250 : 0;
    final waveBonus = session.pressureState.emittedWaveIds.length * 100;
    final eliminated = session.pveState.enemies.values
        .where((enemy) => enemy.isDefeated)
        .length;
    final eliminationBonus = eliminated * 50;

    return SuroyReplayScore(
      total: objectiveBonus + keyBonus + waveBonus + eliminationBonus,
      objectiveBonus: objectiveBonus,
      keyBonus: keyBonus,
      waveBonus: waveBonus,
      eliminationBonus: eliminationBonus,
    );
  }
}

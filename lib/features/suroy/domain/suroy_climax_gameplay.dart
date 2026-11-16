import 'suroy_climax_encounter.dart';

enum SuroyLeviathanPhase {
  engaged,
  exposed,
  defeated,
  overwhelming,
}

enum SuroyKaptanClimaxAction {
  holyRain,
}

class SuroyLeviathanState {
  const SuroyLeviathanState({
    required this.phase,
    required this.holyRainStrikes,
    required this.anchorHex,
    required this.visualFootprintHexes,
  });

  final SuroyLeviathanPhase phase;
  final int holyRainStrikes;
  final int anchorHex;
  final List<int> visualFootprintHexes;

  SuroyLeviathanState copyWith({
    SuroyLeviathanPhase? phase,
    int? holyRainStrikes,
  }) {
    return SuroyLeviathanState(
      phase: phase ?? this.phase,
      holyRainStrikes: holyRainStrikes ?? this.holyRainStrikes,
      anchorHex: anchorHex,
      visualFootprintHexes: visualFootprintHexes,
    );
  }
}

class SuroyClimaxGameplayState {
  const SuroyClimaxGameplayState({
    required this.leviathan,
    required this.kaptanCanAct,
    required this.finished,
    this.resultKind,
  });

  final SuroyLeviathanState leviathan;
  final bool kaptanCanAct;
  final bool finished;
  final SuroyClimaxResultKind? resultKind;

  SuroyClimaxGameplayState copyWith({
    SuroyLeviathanState? leviathan,
    bool? kaptanCanAct,
    bool? finished,
    SuroyClimaxResultKind? resultKind,
  }) {
    return SuroyClimaxGameplayState(
      leviathan: leviathan ?? this.leviathan,
      kaptanCanAct: kaptanCanAct ?? this.kaptanCanAct,
      finished: finished ?? this.finished,
      resultKind: resultKind ?? this.resultKind,
    );
  }
}

class SuroyClimaxGameplayOutcome {
  const SuroyClimaxGameplayOutcome({
    required this.state,
    required this.message,
  });

  final SuroyClimaxGameplayState state;
  final String message;
}

class SuroyClimaxGameplayService {
  const SuroyClimaxGameplayService();

  static const int leviathanAnchorHex = 19;
  static const List<int> leviathanVisualFootprintHexes = <int>[
    9,
    10,
    19,
    20,
    29,
    30,
  ];

  SuroyClimaxGameplayState begin(SuroyClimaxSession session) {
    if (session.stage != SuroyClimaxStage.engaged ||
        !session.heroCombatAvailable ||
        session.result != null) {
      throw StateError('A live KAPTAN climax session is required.');
    }

    return const SuroyClimaxGameplayState(
      leviathan: SuroyLeviathanState(
        phase: SuroyLeviathanPhase.engaged,
        holyRainStrikes: 0,
        anchorHex: leviathanAnchorHex,
        visualFootprintHexes: leviathanVisualFootprintHexes,
      ),
      kaptanCanAct: true,
      finished: false,
    );
  }

  SuroyClimaxGameplayOutcome act(
    SuroyClimaxGameplayState state,
    SuroyKaptanClimaxAction action,
  ) {
    if (state.finished || !state.kaptanCanAct) {
      return SuroyClimaxGameplayOutcome(
        state: state,
        message: 'The climax is already resolved.',
      );
    }

    switch (action) {
      case SuroyKaptanClimaxAction.holyRain:
        final strikes = state.leviathan.holyRainStrikes + 1;
        if (strikes == 1) {
          return SuroyClimaxGameplayOutcome(
            state: state.copyWith(
              leviathan: state.leviathan.copyWith(
                phase: SuroyLeviathanPhase.exposed,
                holyRainStrikes: strikes,
              ),
            ),
            message: 'Holy Rain tears open the Leviathan shroud.',
          );
        }

        return SuroyClimaxGameplayOutcome(
          state: state.copyWith(
            leviathan: state.leviathan.copyWith(
              phase: SuroyLeviathanPhase.defeated,
              holyRainStrikes: strikes,
            ),
            kaptanCanAct: false,
            finished: true,
            resultKind: SuroyClimaxResultKind.victory,
          ),
          message: 'Holy Rain defeats the Leviathan.',
        );
    }
  }

  SuroyClimaxGameplayOutcome forceFailure(SuroyClimaxGameplayState state) {
    if (state.finished) {
      return SuroyClimaxGameplayOutcome(
        state: state,
        message: 'The climax is already resolved.',
      );
    }

    return SuroyClimaxGameplayOutcome(
      state: state.copyWith(
        leviathan: state.leviathan.copyWith(
          phase: SuroyLeviathanPhase.overwhelming,
        ),
        kaptanCanAct: false,
        finished: true,
        resultKind: SuroyClimaxResultKind.failure,
      ),
      message: 'The Leviathan overwhelms KAPTAN.',
    );
  }
}

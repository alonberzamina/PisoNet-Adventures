import '../../story_panels/domain/story_panel_sequence.dart';

enum SuroyBakunawaBattlePhase {
  dormant,
  partialEmergence,
  anchorBreak,
  holyRainOneReady,
  exposed,
  finalInvocation,
  holyRainTwoReady,
  victory,
  failure,
}

enum SuroyBakunawaActionKind {
  beginBattle,
  surviveRound,
  clearGabaAnchor,
  reachInvocationHex,
  castHolyRain,
  kidlatSuntok,
  fullWaterBlast,
  applyKaptanPressure,
  forceFailure,
}

enum SuroyGabaAspect {
  frenzied,
  veiled,
  corrupting,
  relentless,
}

class SuroyGabaWaveUnit {
  const SuroyGabaWaveUnit({
    required this.playableBeingId,
    required this.aspect,
    required this.count,
  });

  final String playableBeingId;
  final SuroyGabaAspect aspect;
  final int count;
}

class SuroyGabaWaveDefinition {
  const SuroyGabaWaveDefinition({
    required this.wave,
    required this.units,
  });

  final int wave;
  final List<SuroyGabaWaveUnit> units;
}

class SuroyBakunawaBattleRules {
  const SuroyBakunawaBattleRules({
    this.initialKaptanGuard = 3,
    this.gabaAnchorsRequired = 2,
    this.exposedRoundsRequired = 2,
    this.finalInvocationHex = 19,
    this.waves = const <SuroyGabaWaveDefinition>[
      SuroyGabaWaveDefinition(
        wave: 1,
        units: <SuroyGabaWaveUnit>[
          SuroyGabaWaveUnit(
            playableBeingId: 'duwende',
            aspect: SuroyGabaAspect.frenzied,
            count: 2,
          ),
        ],
      ),
      SuroyGabaWaveDefinition(
        wave: 2,
        units: <SuroyGabaWaveUnit>[
          SuroyGabaWaveUnit(
            playableBeingId: 'aswang',
            aspect: SuroyGabaAspect.veiled,
            count: 1,
          ),
          SuroyGabaWaveUnit(
            playableBeingId: 'tiyanak',
            aspect: SuroyGabaAspect.corrupting,
            count: 1,
          ),
        ],
      ),
      SuroyGabaWaveDefinition(
        wave: 3,
        units: <SuroyGabaWaveUnit>[
          SuroyGabaWaveUnit(
            playableBeingId: 'tikbalang',
            aspect: SuroyGabaAspect.relentless,
            count: 1,
          ),
        ],
      ),
    ],
  });

  final int initialKaptanGuard;
  final int gabaAnchorsRequired;
  final int exposedRoundsRequired;
  final int finalInvocationHex;
  final List<SuroyGabaWaveDefinition> waves;
}

class SuroyBakunawaBattleState {
  const SuroyBakunawaBattleState({
    required this.phase,
    required this.round,
    required this.kaptanGuard,
    required this.gabaAnchorsCleared,
    required this.exposedRoundsSurvived,
    required this.onFinalInvocationHex,
    required this.holyRainCasts,
    required this.activeWave,
    this.failureReason,
  });

  factory SuroyBakunawaBattleState.initial(
    SuroyBakunawaBattleRules rules,
  ) =>
      SuroyBakunawaBattleState(
        phase: SuroyBakunawaBattlePhase.dormant,
        round: 0,
        kaptanGuard: rules.initialKaptanGuard,
        gabaAnchorsCleared: 0,
        exposedRoundsSurvived: 0,
        onFinalInvocationHex: false,
        holyRainCasts: 0,
        activeWave: 0,
      );

  final SuroyBakunawaBattlePhase phase;
  final int round;
  final int kaptanGuard;
  final int gabaAnchorsCleared;
  final int exposedRoundsSurvived;
  final bool onFinalInvocationHex;
  final int holyRainCasts;
  final int activeWave;
  final String? failureReason;

  bool get finished =>
      phase == SuroyBakunawaBattlePhase.victory ||
      phase == SuroyBakunawaBattlePhase.failure;

  SuroyBakunawaBattleState copyWith({
    SuroyBakunawaBattlePhase? phase,
    int? round,
    int? kaptanGuard,
    int? gabaAnchorsCleared,
    int? exposedRoundsSurvived,
    bool? onFinalInvocationHex,
    int? holyRainCasts,
    int? activeWave,
    String? failureReason,
  }) =>
      SuroyBakunawaBattleState(
        phase: phase ?? this.phase,
        round: round ?? this.round,
        kaptanGuard: kaptanGuard ?? this.kaptanGuard,
        gabaAnchorsCleared:
            gabaAnchorsCleared ?? this.gabaAnchorsCleared,
        exposedRoundsSurvived:
            exposedRoundsSurvived ?? this.exposedRoundsSurvived,
        onFinalInvocationHex:
            onFinalInvocationHex ?? this.onFinalInvocationHex,
        holyRainCasts: holyRainCasts ?? this.holyRainCasts,
        activeWave: activeWave ?? this.activeWave,
        failureReason: failureReason ?? this.failureReason,
      );
}

class SuroyBakunawaBattleOutcome {
  const SuroyBakunawaBattleOutcome({
    required this.state,
    this.panelEvent,
    this.wave,
    this.message,
  });

  final SuroyBakunawaBattleState state;
  final StoryPanelSemanticEvent? panelEvent;
  final SuroyGabaWaveDefinition? wave;
  final String? message;
}

class SuroyBakunawaBattleService {
  const SuroyBakunawaBattleService({
    this.rules = const SuroyBakunawaBattleRules(),
  });

  final SuroyBakunawaBattleRules rules;

  SuroyBakunawaBattleOutcome apply({
    required SuroyBakunawaBattleState state,
    required SuroyBakunawaActionKind action,
    int? hex,
  }) {
    if (state.finished) {
      return SuroyBakunawaBattleOutcome(
        state: state,
        message: 'The final battle is already resolved.',
      );
    }

    switch (action) {
      case SuroyBakunawaActionKind.beginBattle:
        if (state.phase != SuroyBakunawaBattlePhase.dormant) {
          return SuroyBakunawaBattleOutcome(
            state: state,
            message: 'The battle has already begun.',
          );
        }
        final next = state.copyWith(
          phase: SuroyBakunawaBattlePhase.holyRainOneReady,
          round: 1,
          activeWave: 1,
        );
        return SuroyBakunawaBattleOutcome(
          state: next,
          panelEvent: StoryPanelSemanticEvent.bossPhaseChanged,
          wave: _wave(1),
        );

      case SuroyBakunawaActionKind.clearGabaAnchor:
        if (state.phase != SuroyBakunawaBattlePhase.partialEmergence &&
            state.phase != SuroyBakunawaBattlePhase.anchorBreak) {
          return SuroyBakunawaBattleOutcome(
            state: state,
            message: 'No GABA anchor can be cleared right now.',
          );
        }
        final cleared =
            (state.gabaAnchorsCleared + 1).clamp(0, rules.gabaAnchorsRequired);
        final ready = cleared >= rules.gabaAnchorsRequired;
        return SuroyBakunawaBattleOutcome(
          state: state.copyWith(
            gabaAnchorsCleared: cleared,
            phase: ready
                ? SuroyBakunawaBattlePhase.holyRainOneReady
                : SuroyBakunawaBattlePhase.anchorBreak,
          ),
          panelEvent: ready
              ? StoryPanelSemanticEvent.objectiveReached
              : null,
          message: ready ? 'The first opening is ready.' : null,
        );

      case SuroyBakunawaActionKind.castHolyRain:
        if (state.phase == SuroyBakunawaBattlePhase.holyRainOneReady) {
          return SuroyBakunawaBattleOutcome(
            state: state.copyWith(
              phase: SuroyBakunawaBattlePhase.exposed,
              holyRainCasts: 1,
              activeWave: 2,
            ),
            panelEvent: StoryPanelSemanticEvent.bossPhaseChanged,
            wave: _wave(2),
            message: 'Holy Rain breaks the GABA shroud.',
          );
        }

        if (state.phase == SuroyBakunawaBattlePhase.exposed ||
            state.phase == SuroyBakunawaBattlePhase.holyRainTwoReady) {
          return SuroyBakunawaBattleOutcome(
            state: state.copyWith(
              phase: SuroyBakunawaBattlePhase.finalInvocation,
              holyRainCasts: 2,
              activeWave: 0,
            ),
            panelEvent: StoryPanelSemanticEvent.bossPhaseChanged,
            message: 'GABA Bakunawa fully manifests.',
          );
        }

        return SuroyBakunawaBattleOutcome(
          state: state,
          message: 'Holy Rain is not ready.',
        );

      case SuroyBakunawaActionKind.kidlatSuntok:
        if (state.phase != SuroyBakunawaBattlePhase.finalInvocation ||
            state.holyRainCasts != 2 || state.kaptanGuard <= 0) {
          return SuroyBakunawaBattleOutcome(
            state: state, message: 'Bakunawa must fully manifest first.',
          );
        }
        return SuroyBakunawaBattleOutcome(
          state: state.copyWith(phase: SuroyBakunawaBattlePhase.victory),
          panelEvent: StoryPanelSemanticEvent.victory,
          message: 'Kidlat Suntok defeats GABA Bakunawa.',
        );

      case SuroyBakunawaActionKind.fullWaterBlast:
        if (state.holyRainCasts < 1 || state.finished) {
          return SuroyBakunawaBattleOutcome(state: state,
              message: 'Bakunawa has not entered the battle.');
        }
        final guard = (state.kaptanGuard - 1)
            .clamp(0, rules.initialKaptanGuard);
        return SuroyBakunawaBattleOutcome(
          state: state.copyWith(kaptanGuard: guard,
            round: state.round + 1,
            phase: guard == 0 ? SuroyBakunawaBattlePhase.failure : null,
            failureReason: guard == 0
                ? 'Bakunawa overwhelmed KAPTAN with Full Water Blast.' : null),
          panelEvent: guard == 0 ? StoryPanelSemanticEvent.defeat : null,
          message: 'Bakunawa attacks KAPTAN with Full Water Blast.',
        );

      case SuroyBakunawaActionKind.surviveRound:
        if (state.phase == SuroyBakunawaBattlePhase.exposed) {
          return SuroyBakunawaBattleOutcome(
            state: state.copyWith(
              round: state.round + 1,
              exposedRoundsSurvived: (state.exposedRoundsSurvived + 1)
                  .clamp(0, rules.exposedRoundsRequired),
            ),
            panelEvent: StoryPanelSemanticEvent.waveStarted,
          );
        }

        if (state.phase == SuroyBakunawaBattlePhase.partialEmergence ||
            state.phase == SuroyBakunawaBattlePhase.anchorBreak) {
          final nextRound = state.round + 1;
          final waveNumber = nextRound.clamp(1, rules.waves.length);
          return SuroyBakunawaBattleOutcome(
            state: state.copyWith(
              round: nextRound,
              activeWave: waveNumber,
              phase: SuroyBakunawaBattlePhase.anchorBreak,
            ),
            panelEvent: StoryPanelSemanticEvent.waveStarted,
            wave: _wave(waveNumber),
          );
        }

        return SuroyBakunawaBattleOutcome(
          state: state,
          message: 'Survival pressure is not active in this phase.',
        );

      case SuroyBakunawaActionKind.reachInvocationHex:
        if (state.phase != SuroyBakunawaBattlePhase.finalInvocation) {
          return SuroyBakunawaBattleOutcome(
            state: state,
            message: 'The final invocation is not available yet.',
          );
        }
        if (hex != rules.finalInvocationHex) {
          return SuroyBakunawaBattleOutcome(
            state: state,
            message: 'KAPTAN has not reached the final invocation hex.',
          );
        }
        return SuroyBakunawaBattleOutcome(
          state: state.copyWith(
            phase: SuroyBakunawaBattlePhase.holyRainTwoReady,
            onFinalInvocationHex: true,
          ),
          panelEvent: StoryPanelSemanticEvent.objectiveReached,
          message: 'The final invocation is ready.',
        );

      case SuroyBakunawaActionKind.applyKaptanPressure:
        final guard = (state.kaptanGuard - 1).clamp(0, rules.initialKaptanGuard);
        if (guard == 0) {
          return SuroyBakunawaBattleOutcome(
            state: state.copyWith(
              phase: SuroyBakunawaBattlePhase.failure,
              kaptanGuard: 0,
              failureReason: 'KAPTAN was overwhelmed before the invocation.',
            ),
            panelEvent: StoryPanelSemanticEvent.defeat,
          );
        }
        return SuroyBakunawaBattleOutcome(
          state: state.copyWith(kaptanGuard: guard),
          message: 'KAPTAN is under pressure.',
        );

      case SuroyBakunawaActionKind.forceFailure:
        return SuroyBakunawaBattleOutcome(
          state: state.copyWith(
            phase: SuroyBakunawaBattlePhase.failure,
            failureReason: 'The final battle was lost.',
          ),
          panelEvent: StoryPanelSemanticEvent.defeat,
        );
    }
  }

  SuroyGabaWaveDefinition? _wave(int number) {
    for (final wave in rules.waves) {
      if (wave.wave == number) return wave;
    }
    return null;
  }
}

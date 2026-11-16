import '../domain/suroy_climax_gameplay.dart';

enum SuroyHolyRainVisualStage {
  ready,
  shroudBroken,
  leviathanDefeated,
  climaxFailed,
}

class SuroyHolyRainPresentation {
  const SuroyHolyRainPresentation({
    required this.stage,
    required this.caption,
    required this.rainIntensity,
    required this.showShroudBreak,
    required this.showDefeatDissolve,
  });

  final SuroyHolyRainVisualStage stage;
  final String caption;
  final double rainIntensity;
  final bool showShroudBreak;
  final bool showDefeatDissolve;

  static SuroyHolyRainPresentation fromGameplay(
    SuroyClimaxGameplayState? gameplay,
  ) {
    final phase = gameplay?.leviathan.phase ?? SuroyLeviathanPhase.engaged;

    switch (phase) {
      case SuroyLeviathanPhase.engaged:
        return const SuroyHolyRainPresentation(
          stage: SuroyHolyRainVisualStage.ready,
          caption: 'KAPTAN CALLS THE HOLY RAIN',
          rainIntensity: 0,
          showShroudBreak: false,
          showDefeatDissolve: false,
        );
      case SuroyLeviathanPhase.exposed:
        return const SuroyHolyRainPresentation(
          stage: SuroyHolyRainVisualStage.shroudBroken,
          caption: 'HOLY RAIN BREAKS THE LEVIATHAN SHROUD',
          rainIntensity: 0.72,
          showShroudBreak: true,
          showDefeatDissolve: false,
        );
      case SuroyLeviathanPhase.defeated:
        return const SuroyHolyRainPresentation(
          stage: SuroyHolyRainVisualStage.leviathanDefeated,
          caption: 'THE LEVIATHAN DISSOLVES BENEATH THE HOLY RAIN',
          rainIntensity: 1,
          showShroudBreak: true,
          showDefeatDissolve: true,
        );
      case SuroyLeviathanPhase.overwhelming:
        return const SuroyHolyRainPresentation(
          stage: SuroyHolyRainVisualStage.climaxFailed,
          caption: 'THE LEVIATHAN OVERWHELMS THE CLIMAX',
          rainIntensity: 0.18,
          showShroudBreak: false,
          showDefeatDissolve: false,
        );
    }
  }
}

import 'suroy_objective_pressure.dart';

class SuroyObjectivePressureState {
  const SuroyObjectivePressureState({
    this.emittedWaveIds = const <String>{},
  });

  final Set<String> emittedWaveIds;

  SuroyObjectivePressureState markEmitted(String waveId) =>
      SuroyObjectivePressureState(
        emittedWaveIds: <String>{...emittedWaveIds, waveId},
      );
}

class SuroyObjectivePressureResult {
  const SuroyObjectivePressureResult({
    required this.state,
    required this.directives,
  });

  final SuroyObjectivePressureState state;
  final List<SuroyObjectivePressureDirective> directives;
}

class SuroyObjectivePressureEngine {
  const SuroyObjectivePressureEngine();

  SuroyObjectivePressureResult resolve({
    required SuroyObjectivePressureProfile profile,
    required SuroyObjectivePressureState state,
    required SuroyObjectivePressureTrigger trigger,
    required int progressSequence,
  }) {
    var next = state;
    final directives = <SuroyObjectivePressureDirective>[];

    for (final wave in profile.waves) {
      if (wave.trigger != trigger) continue;
      if (wave.sequence != progressSequence) continue;
      if (next.emittedWaveIds.contains(wave.id)) continue;

      directives.add(
        SuroyObjectivePressureDirective(
          waveId: wave.id,
          sequence: wave.sequence,
          entries: wave.entries,
          storyCaption: wave.storyCaption,
        ),
      );
      next = next.markEmitted(wave.id);
    }

    return SuroyObjectivePressureResult(
      state: next,
      directives: List.unmodifiable(directives),
    );
  }
}

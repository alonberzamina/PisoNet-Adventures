enum SuroyGabaBeingKind {
  duwende,
  aswang,
  tiyanak,
  tikbalang,
  sirena,
  kapre,
}

enum SuroyGabaModifier {
  frenzied,
  malicious,
  anchored,
  veiled,
  corrupting,
  echo,
  relentless,
}

enum SuroyObjectivePressureTrigger {
  onObjectiveStart,
  onHoldProgress,
  onItemFound,
  onExtractionReached,
}

class SuroyGabaWaveEntry {
  const SuroyGabaWaveEntry({
    required this.being,
    required this.count,
    this.modifiers = const <SuroyGabaModifier>{},
  });

  final SuroyGabaBeingKind being;
  final int count;
  final Set<SuroyGabaModifier> modifiers;
}

class SuroyObjectivePressureWave {
  const SuroyObjectivePressureWave({
    required this.id,
    required this.trigger,
    required this.sequence,
    required this.entries,
    this.storyCaption,
  });

  final String id;
  final SuroyObjectivePressureTrigger trigger;
  final int sequence;
  final List<SuroyGabaWaveEntry> entries;
  final String? storyCaption;
}

class SuroyObjectivePressureProfile {
  const SuroyObjectivePressureProfile({
    required this.objectiveId,
    required this.waves,
  });

  final String objectiveId;
  final List<SuroyObjectivePressureWave> waves;
}

class SuroyObjectivePressureDirective {
  const SuroyObjectivePressureDirective({
    required this.waveId,
    required this.sequence,
    required this.entries,
    this.storyCaption,
  });

  final String waveId;
  final int sequence;
  final List<SuroyGabaWaveEntry> entries;
  final String? storyCaption;
}

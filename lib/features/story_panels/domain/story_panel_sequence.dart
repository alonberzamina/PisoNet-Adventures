enum StoryPanelPresentationMode {
  blocking,
  nonBlocking,
}

enum StoryPanelSourceMode {
  suroyStory,
  replayScenario,
  dulaVsAi,
}

enum StoryPanelSemanticEvent {
  storyBeat,
  objectiveReached,
  itemFound,
  signatureSummon,
  specialSkill,
  heartLost,
  strategyShift,
  waveStarted,
  eliteArrived,
  bossPhaseChanged,
  victory,
  defeat,
}

class StoryPanelFrame {
  const StoryPanelFrame({
    required this.id,
    required this.artworkAsset,
    required this.text,
    this.speaker,
    this.caption,
    this.dimBackground = true,
    this.allowSkip = true,
  });

  final String id;
  final String artworkAsset;
  final String text;
  final String? speaker;
  final String? caption;
  final bool dimBackground;
  final bool allowSkip;
}

class StoryPanelSequence {
  const StoryPanelSequence({
    required this.id,
    required this.sourceMode,
    required this.presentationMode,
    required this.frames,
    this.firstViewOnly = false,
    this.autoAdvance = false,
  });

  final String id;
  final StoryPanelSourceMode sourceMode;
  final StoryPanelPresentationMode presentationMode;
  final List<StoryPanelFrame> frames;
  final bool firstViewOnly;
  final bool autoAdvance;

  bool get blocking =>
      presentationMode == StoryPanelPresentationMode.blocking;
}

class StoryPanelTrigger {
  const StoryPanelTrigger({
    required this.id,
    required this.sourceMode,
    required this.event,
    required this.sequenceId,
    this.firstViewOnly = false,
  });

  final String id;
  final StoryPanelSourceMode sourceMode;
  final StoryPanelSemanticEvent event;
  final String sequenceId;
  final bool firstViewOnly;
}

class StoryPanelTriggerContext {
  const StoryPanelTriggerContext({
    required this.sourceMode,
    required this.event,
    this.eventId,
    this.viewedSequenceIds = const <String>{},
  });

  final StoryPanelSourceMode sourceMode;
  final StoryPanelSemanticEvent event;
  final String? eventId;
  final Set<String> viewedSequenceIds;
}

class StoryPanelTriggerPolicy {
  const StoryPanelTriggerPolicy();

  StoryPanelTrigger? select({
    required List<StoryPanelTrigger> triggers,
    required StoryPanelTriggerContext context,
  }) {
    for (final trigger in triggers) {
      if (trigger.sourceMode != context.sourceMode ||
          trigger.event != context.event) {
        continue;
      }

      if (trigger.firstViewOnly &&
          context.viewedSequenceIds.contains(trigger.sequenceId)) {
        continue;
      }

      return trigger;
    }

    return null;
  }
}

class StoryPanelSequenceState {
  const StoryPanelSequenceState({
    required this.sequence,
    this.frameIndex = 0,
    this.completed = false,
  });

  final StoryPanelSequence sequence;
  final int frameIndex;
  final bool completed;

  StoryPanelFrame get currentFrame => sequence.frames[frameIndex];

  bool get hasNext =>
      !completed && frameIndex < sequence.frames.length - 1;

  StoryPanelSequenceState advance() {
    if (completed) return this;

    if (hasNext) {
      return StoryPanelSequenceState(
        sequence: sequence,
        frameIndex: frameIndex + 1,
      );
    }

    return StoryPanelSequenceState(
      sequence: sequence,
      frameIndex: frameIndex,
      completed: true,
    );
  }

  StoryPanelSequenceState skip() => StoryPanelSequenceState(
        sequence: sequence,
        frameIndex: sequence.frames.length - 1,
        completed: true,
      );
}

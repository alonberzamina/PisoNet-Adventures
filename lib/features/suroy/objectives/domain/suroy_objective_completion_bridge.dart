import 'suroy_objective_definition.dart';
import 'suroy_objective_engine.dart';

class SuroyObjectiveCompletion {
  const SuroyObjectiveCompletion({
    required this.objectiveId,
    required this.source,
    required this.status,
    required this.storyFlags,
    required this.scoreEligible,
  });

  final String objectiveId;
  final SuroyObjectiveSource source;
  final SuroyObjectiveStatus status;
  final Set<String> storyFlags;
  final bool scoreEligible;
}

class SuroyObjectiveCompletionBridge {
  const SuroyObjectiveCompletionBridge();

  SuroyObjectiveCompletion resolve(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state,
  ) {
    final flags = <String>{};

    if (definition.source == SuroyObjectiveSource.book1Story &&
        state.status == SuroyObjectiveStatus.completed &&
        definition.storyFlagOnComplete != null) {
      flags.add(definition.storyFlagOnComplete!);
    }

    return SuroyObjectiveCompletion(
      objectiveId: definition.id,
      source: definition.source,
      status: state.status,
      storyFlags: flags,
      scoreEligible:
          definition.source == SuroyObjectiveSource.replayScenario &&
              definition.replayScoreEnabled,
    );
  }
}

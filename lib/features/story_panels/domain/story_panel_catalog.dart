import 'story_panel_sequence.dart';

class StoryPanelCatalog {
  const StoryPanelCatalog({
    this.sequences = const <String, StoryPanelSequence>{},
    this.triggers = const <StoryPanelTrigger>[],
  });

  final Map<String, StoryPanelSequence> sequences;
  final List<StoryPanelTrigger> triggers;

  StoryPanelSequence? sequence(String id) => sequences[id];

  StoryPanelCatalog registerSequence(StoryPanelSequence sequence) =>
      StoryPanelCatalog(
        sequences: <String, StoryPanelSequence>{
          ...sequences,
          sequence.id: sequence,
        },
        triggers: triggers,
      );

  StoryPanelCatalog registerTrigger(StoryPanelTrigger trigger) =>
      StoryPanelCatalog(
        sequences: sequences,
        triggers: <StoryPanelTrigger>[
          ...triggers,
          trigger,
        ],
      );
}

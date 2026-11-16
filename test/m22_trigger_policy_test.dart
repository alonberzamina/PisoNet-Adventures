import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_sequence.dart';

void main() {
  test('M22 first-view trigger does not repeat after sequence was viewed', () {
    const trigger = StoryPanelTrigger(
      id: 'boss_reveal',
      sourceMode: StoryPanelSourceMode.suroyStory,
      event: StoryPanelSemanticEvent.bossPhaseChanged,
      sequenceId: 'bakunawa_reveal',
      firstViewOnly: true,
    );

    const policy = StoryPanelTriggerPolicy();

    final first = policy.select(
      triggers: const <StoryPanelTrigger>[trigger],
      context: const StoryPanelTriggerContext(
        sourceMode: StoryPanelSourceMode.suroyStory,
        event: StoryPanelSemanticEvent.bossPhaseChanged,
      ),
    );
    expect(first, isNotNull);

    final repeated = policy.select(
      triggers: const <StoryPanelTrigger>[trigger],
      context: const StoryPanelTriggerContext(
        sourceMode: StoryPanelSourceMode.suroyStory,
        event: StoryPanelSemanticEvent.bossPhaseChanged,
        viewedSequenceIds: <String>{'bakunawa_reveal'},
      ),
    );
    expect(repeated, isNull);
  });

  test('M22 Dula vs AI trigger remains presentation-only semantic input', () {
    const trigger = StoryPanelTrigger(
      id: 'signature',
      sourceMode: StoryPanelSourceMode.dulaVsAi,
      event: StoryPanelSemanticEvent.signatureSummon,
      sequenceId: 'maya_signature',
    );

    final selected = const StoryPanelTriggerPolicy().select(
      triggers: const <StoryPanelTrigger>[trigger],
      context: const StoryPanelTriggerContext(
        sourceMode: StoryPanelSourceMode.dulaVsAi,
        event: StoryPanelSemanticEvent.signatureSummon,
      ),
    );

    expect(selected?.sequenceId, 'maya_signature');
  });
}

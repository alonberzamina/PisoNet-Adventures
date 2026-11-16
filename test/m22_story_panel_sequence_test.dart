import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_sequence.dart';

void main() {
  test('M22 blocking sequence advances deterministically', () {
    const sequence = StoryPanelSequence(
      id: 'tribute',
      sourceMode: StoryPanelSourceMode.suroyStory,
      presentationMode: StoryPanelPresentationMode.blocking,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: 'a',
          artworkAsset: 'assets/a.png',
          text: 'First',
        ),
        StoryPanelFrame(
          id: 'b',
          artworkAsset: 'assets/b.png',
          text: 'Second',
        ),
      ],
    );

    var state = const StoryPanelSequenceState(sequence: sequence);
    expect(state.currentFrame.id, 'a');
    expect(state.hasNext, isTrue);

    state = state.advance();
    expect(state.currentFrame.id, 'b');
    expect(state.completed, isFalse);

    state = state.advance();
    expect(state.completed, isTrue);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_controller.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_sequence.dart';

void main() {
  test('M22 controller can skip skippable multi-panel sequence', () {
    final controller = StoryPanelController();
    const sequence = StoryPanelSequence(
      id: 'sequence',
      sourceMode: StoryPanelSourceMode.replayScenario,
      presentationMode: StoryPanelPresentationMode.blocking,
      frames: <StoryPanelFrame>[
        StoryPanelFrame(
          id: '1',
          artworkAsset: 'assets/a.png',
          text: 'A',
        ),
        StoryPanelFrame(
          id: '2',
          artworkAsset: 'assets/b.png',
          text: 'B',
        ),
      ],
    );

    controller.start(sequence);
    expect(controller.active, isTrue);
    controller.skip();
    expect(controller.state?.completed, isTrue);
  });
}

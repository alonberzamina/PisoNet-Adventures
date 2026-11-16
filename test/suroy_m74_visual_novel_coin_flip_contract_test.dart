import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/suroy_book1_endgame_davao_story_panels.dart';
import 'package:pisonet_adventures/features/story_panels/domain/story_panel_sequence.dart';

void main() {
  test('M74 uses existing Story Panel sequences and keeps Coin user anonymous', () {
    expect(
      SuroyBook1EndgameDavaoStoryPanels.opening.sourceMode,
      StoryPanelSourceMode.suroyStory,
    );
    expect(SuroyBook1EndgameDavaoStoryPanels.opening.blocking, isTrue);

    final coin = SuroyBook1EndgameDavaoStoryPanels.coinFlipTransition;
    expect(coin.blocking, isTrue);
    expect(coin.frames.length, 2);
    expect(coin.frames.every((frame) => frame.speaker == null), isTrue);
    expect(
      coin.frames.map((frame) => frame.text).where((text) => text.isNotEmpty),
      isEmpty,
    );
  });
}

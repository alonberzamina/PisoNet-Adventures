import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/story_panels/domain/suroy_book1_endgame_biringan_story_panels.dart';

void main() {
  test('M76 Biringan uses anonymous Coin-flip Story Panel cue', () {
    final coin = SuroyBook1EndgameBiringanStoryPanels.coinFlipTransition;
    expect(coin.blocking, isTrue);
    expect(coin.frames.length, 2);
    expect(coin.frames.every((frame) => frame.speaker == null), isTrue);
    expect(coin.frames.every((frame) => frame.text.isEmpty), isTrue);
  });
}

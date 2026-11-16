import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_transition_bridge.dart';

void main() {
  test('M75 Biringan landing remains near center and hidden-map facing', () {
    expect(SuroyBook1EndgameTransitionBridge.kapreAnchorHex, 15);
    expect(SuroyBook1EndgameTransitionBridge.aswangEntryHex, 14);
    expect(SuroyBook1EndgameTransitionBridge.tikbalangEntryHex, 20);
    expect(SuroyBook1EndgameTransitionBridge.duwendeEntryHex, 17);
    expect(
      SuroyBook1EndgameTransitionBridge.initialBiringanReveal,
      <int>{14, 15, 17, 20},
    );
  });
}

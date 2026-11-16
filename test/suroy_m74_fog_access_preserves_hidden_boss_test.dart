import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';

void main() {
  test('M74 Davao gives full access without force-revealing hidden Tiyanak', () {
    final source = File(
      'lib/features/suroy/domain/suroy_book1_story_access_registry.dart',
    ).readAsStringSync();

    expect(source, contains('book1.davao.endgame_hold_ground'));
    expect(source, contains('forcedRevealHexes: <int>{14, 15, 17, 20}'));
    expect(
      <int>{15, 16, 17, 19}.contains(
        SuroyBook1EndgameDavaoProfile.hiddenBossHex,
      ),
      isFalse,
    );
  });
}

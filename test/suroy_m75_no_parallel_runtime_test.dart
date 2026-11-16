import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M75 transition bridge stays glue over current Suroy state', () {
    final bridge = File(
      'lib/features/suroy/domain/suroy_book1_endgame_transition_bridge.dart',
    ).readAsStringSync();
    final service = File(
      'lib/features/suroy/data/suroy_book1_endgame_transition_service.dart',
    ).readAsStringSync();
    final combined = '$bridge\n$service';

    expect(combined.contains('DulaMatchController'), isFalse);
    expect(combined.contains('karmaBalance'), isFalse);
    expect(combined.contains('playerXp'), isFalse);
    expect(combined.contains('class SuroyBook1EndgameSiegeEngine'), isFalse);
    expect(combined, contains('SuroyPersistenceRepository'));
    expect(combined, contains('SuroyPlayerPartyRepository'));
  });
}

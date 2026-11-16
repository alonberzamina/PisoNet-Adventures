import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.1 production Book 1 routing does not depend on Endgame Prototype', () {
    final route = File(
      'lib/features/suroy/domain/suroy_chapter_route.dart',
    ).readAsStringSync();

    expect(route, contains("'book1_endgame_davao_hold'"));
    expect(route, contains("destinationId: 'davao'"));
    expect(route.contains('ENDGAME PROTOTYPE'), isFalse);
    expect(route.contains('SuroyEndgameCourtScreen'), isFalse);
  });
}

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M6 production files stay isolated from Dula and Local Dula', () {
    const files = <String>[
      'lib/features/suroy/domain/suroy_campaign_state.dart',
      'lib/features/suroy/domain/suroy_post_battle_story.dart',
      'lib/features/suroy/domain/suroy_endgame_prototype.dart',
    ];
    for (final path in files) {
      final text = File(path).readAsStringSync();
      expect(text, isNot(contains('features/dula')));
      expect(text, isNot(contains('DulaMatchController')));
      expect(text, isNot(contains('LocalDula')));
      expect(text, isNot(contains('Lan')));
      expect(text, isNot(contains('SnapshotCodec')));
    }
  });
}

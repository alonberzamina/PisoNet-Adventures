import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 does not prematurely insert Nanai into Book 1 chapters', () {
    final feedback = File(
      'lib/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart',
    ).readAsStringSync();
    final overlay = File(
      'lib/features/suroy/replay/presentation/suroy_nanai_tactical_overlay.dart',
    ).readAsStringSync();

    for (final source in <String>[feedback, overlay]) {
      expect(source.contains('chapter_'), isFalse);
      expect(source.contains('storyFlags'), isFalse);
      expect(source.contains('SuroyCampaignState'), isFalse);
    }
  });
}

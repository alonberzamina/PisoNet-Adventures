import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 Nanai result feedback does not insert her into Story chapters', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_outcome.dart',
    ).readAsStringSync();

    expect(source.contains('chapter_'), isFalse);
    expect(source.contains('SuroyCampaignState'), isFalse);
    expect(source.contains('storyFlags'), isFalse);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.4 preserves recovery screen for damaged or stale saves', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    final recovery = source.indexOf('case SuroyStoryEntryKind.recovery:');
    final current = source.indexOf('case SuroyStoryEntryKind.currentJourney:');
    expect(recovery, isNonNegative);
    expect(current, greaterThan(recovery));

    final branch = source.substring(recovery, current);
    expect(branch, contains('SuroyJourneyResumeScreen('));
    expect(branch, contains('recoveryMessage:'));
  });
}

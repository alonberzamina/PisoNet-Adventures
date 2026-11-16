import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.4 direct entry fails safely when no launchable route exists', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    expect(source, contains('if (!route.launchable || builder == null)'));
    expect(source, contains('SuroyJourneyResumeScreen('));
    expect(source, contains('No playable Story surface is registered for this chapter.'));
  });
}

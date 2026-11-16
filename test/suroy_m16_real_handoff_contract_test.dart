import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16 replaces the temporary current-journey snackbar with a screen', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    expect(source.contains('SuroyJourneyResumeScreen('), isTrue);
    expect(source.contains('CONTINUING SIQUIJOR'), isFalse);
  });

  test('M16 recovery screen persists repaired campaign and clears checkpoint', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_journey_resume_screen.dart',
    ).readAsStringSync();

    expect(source.contains('saveCampaign(repaired)'), isTrue);
    expect(source.contains('clearEndgameCheckpoint()'), isTrue);
    expect(source.contains("Key('m16_recover_journey')"), isTrue);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M22 shared story panel feature imports no combat controllers', () {
    final files = <String>[
      File('lib/features/story_panels/domain/story_panel_sequence.dart').readAsStringSync(),
      File('lib/features/story_panels/domain/story_panel_controller.dart').readAsStringSync(),
      File('lib/features/story_panels/domain/story_panel_catalog.dart').readAsStringSync(),
      File('lib/features/story_panels/presentation/story_panel_overlay.dart').readAsStringSync(),
      File('lib/features/story_panels/presentation/story_panel_host.dart').readAsStringSync(),
    ];

    for (final source in files) {
      expect(source.contains('DulaMatchController'), isFalse);
      expect(source.contains('SuroyClimaxGameplayService'), isFalse);
      expect(source.contains('LocalDula'), isFalse);
      expect(source.contains('DulaAi'), isFalse);
    }
  });
}

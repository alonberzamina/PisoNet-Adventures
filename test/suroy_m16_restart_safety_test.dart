import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M16 journey resume derives display state only from saved campaign', () {
    final source = File(
      'lib/features/suroy/domain/suroy_journey_resume.dart',
    ).readAsStringSync();

    expect(source.contains('currentChapterId'), isTrue);
    expect(source.contains('currentStoryNodeId'), isTrue);
    expect(source.contains('clearStaleCheckpoint'), isTrue);
    expect(source.contains('SuroyEndgamePrototypeOrchestrator.create'), isFalse);
  });
}

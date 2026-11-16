import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.2 route location label stays internal to Continue Journey', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_journey_resume_screen.dart',
    ).readAsStringSync();

    expect(source.contains('route.locationLabel'), isFalse);
    expect(
      source,
      contains('No playable Story surface is registered for this chapter.'),
    );
    expect(source, contains('SuroyChapterRouteRegistry().resolve'));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.2 Continue Journey shows chapter and story without court name', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_journey_resume_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m16_resume_chapter')"));
    expect(source, contains("Key('m16_resume_story_node')"));
    expect(source.contains('snapshot.locationLabel'), isFalse);
    expect(source.contains("Key('m16_resume_location')"), isFalse);
  });
}

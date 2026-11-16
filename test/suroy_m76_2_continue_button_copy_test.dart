import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.2 production journey action is generic Continue', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_journey_resume_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m17_continue_destination')"));
    expect(source, contains("_route.launchable ? 'CONTINUE' : 'JOURNEY UNAVAILABLE'"));
    expect(source.contains("'OPEN \${_route.locationLabel}'"), isFalse);
    expect(source, contains('route.destinationId'));
  });
}

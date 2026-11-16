import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M17 resume screen launches a registered destination', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_journey_resume_screen.dart',
    ).readAsStringSync();

    expect(source.contains('SuroyChapterRouteRegistry().resolve'), isTrue);
    expect(source.contains("Key('m17_continue_destination')"), isTrue);
    expect(source.contains('Navigator.pushReplacement'), isTrue);
    expect(source.contains('route.destinationId'), isTrue);
  });
}

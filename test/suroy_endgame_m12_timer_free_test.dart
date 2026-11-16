import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12 Holy Rain presentation adds no timer-backed sequencing', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_holy_rain_presentation.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();

    expect(source.contains('Timer('), isFalse);
    expect(source.contains('Future.delayed'), isFalse);
    expect(court.contains('_holdHolyRain'), isFalse);
  });
}

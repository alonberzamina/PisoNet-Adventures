import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12 leaves the validated M11 climax gameplay implementation untouched', () {
    final domain = File(
      'lib/features/suroy/domain/suroy_climax_gameplay.dart',
    ).readAsStringSync();

    expect(domain.contains('SuroyKaptanClimaxAction.holyRain'), isTrue);
    expect(domain.contains('holyRainStrikes + 1'), isTrue);
    expect(domain.contains('SuroyLeviathanPhase.exposed'), isTrue);
    expect(domain.contains('SuroyLeviathanPhase.defeated'), isTrue);
  });
}

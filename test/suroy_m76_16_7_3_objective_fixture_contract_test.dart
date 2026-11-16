import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.7.3 objective widget fixture supplies real action label', () {
    final source = File(
      'test/suroy_m76_16_hud_widget_test.dart',
    ).readAsStringSync();

    expect(source, contains('String? objectiveActionLabel'));
    expect(source, contains('objectiveActionLabel: objectiveActionLabel'));
    expect(source, contains("objectiveActionLabel: 'HOLD POSITION'"));
    expect(source, contains('m76_16_7_center_objective_action'));
  });
}

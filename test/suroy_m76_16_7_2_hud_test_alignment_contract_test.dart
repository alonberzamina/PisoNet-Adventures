import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.7.2 stale HUD tests follow objective-centered parity', () {
    final sourceContract = File(
      'test/suroy_m76_16_4_hud_state_rewire_contract_test.dart',
    ).readAsStringSync();
    final widgetTest = File(
      'test/suroy_m76_16_hud_widget_test.dart',
    ).readAsStringSync();

    expect(sourceContract, contains("maxActions: 5"));
    expect(sourceContract, contains("widget.actionsRemaining.clamp(0, 5)"));
    expect(sourceContract, contains("showTurnOrbs: true"));
    expect(sourceContract, isNot(contains("maxActions: 2")));

    expect(widgetTest, contains("m76_16_7_center_objective_status"));
    expect(widgetTest, contains("m76_16_7_center_objective_action"));
    expect(widgetTest, isNot(contains("m76_16_4_pixel_objective")));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.16.5.1 has one merged SuroyPixelCombatHud didUpdateWidget', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_combat_hud_parity.dart',
    ).readAsStringSync();

    final matches = RegExp(
      r'void didUpdateWidget\(covariant SuroyPixelCombatHud oldWidget\)',
    ).allMatches(source);

    expect(matches.length, 1);
    expect(source, contains('widget.trayCoins.isEmpty'));
    expect(source, contains('oldWidget.round != widget.round'));
    expect(
      source,
      contains('widget.feedbackSerial != oldWidget.feedbackSerial'),
    );
    expect(source, contains('_message = widget.feedbackMessage'));
    expect(source, contains('_nanaiCollapsed = false'));
  });
}

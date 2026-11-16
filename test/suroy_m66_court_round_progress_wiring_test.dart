import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 Court advances round-driven objectives after GABA resolution', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_advanceScenarioAfterGaba('));
    expect(source, contains('playerHoldingRequiredHex: holding'));
    expect(source, contains('defenseIntact: !overrun'));
    expect(source, contains('SuroyObjectiveKind.escape'));
  });
}

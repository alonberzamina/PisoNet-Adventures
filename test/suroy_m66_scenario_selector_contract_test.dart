import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 setup exposes encounter selector backed by M64 catalog', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m66_replay_scenario')"));
    expect(source, contains('SuroyReplayScenarioCatalog.expandableScenarioIds'));
    expect(source, contains('beginById('));
    expect(source, contains('scenarioId: _scenarioId'));
  });
}

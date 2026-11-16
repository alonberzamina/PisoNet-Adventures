import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 marks hold defense and ritual objective hexes', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart',
    ).readAsStringSync();

    expect(source, contains('objective.holdHexes.contains(hex)'));
    expect(source, contains('objective.defenseHexes.contains(hex)'));
    expect(source, contains('objective.ritualHexes.contains(hex)'));
  });
}

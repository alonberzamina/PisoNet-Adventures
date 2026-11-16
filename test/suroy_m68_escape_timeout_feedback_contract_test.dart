import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M68 Escape timeout has route-closed result path', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_outcome.dart',
    ).readAsStringSync();

    expect(source, contains('objective.timeLimitRounds != null'));
    expect(source, contains('ROUTE CLOSED'));
    expect(source, contains('round limit expired'));
  });
}

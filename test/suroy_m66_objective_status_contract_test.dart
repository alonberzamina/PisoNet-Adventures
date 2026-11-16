import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 status formatter covers all current Replay objective families', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyObjectiveKind.searchRetrieval'));
    expect(source, contains('SuroyObjectiveKind.holdGround'));
    expect(source, contains('SuroyObjectiveKind.survival'));
    expect(source, contains('SuroyObjectiveKind.defense'));
    expect(source, contains('SuroyObjectiveKind.escape'));
    expect(source, contains('SuroyObjectiveKind.ritualDisruption'));
  });
}

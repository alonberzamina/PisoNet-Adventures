import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 stays Replay-only and does not add economy or Dula coupling', () {
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    final combined = '$runtime\n$screen';
    expect(combined.contains('saveCampaign('), isFalse);
    expect(combined.contains('campaignCompleted'), isFalse);
    expect(combined.contains('karmaBalance'), isFalse);
    expect(combined.contains('playerXp'), isFalse);
    expect(combined.contains('LocalDula'), isFalse);
    expect(combined.contains('DulaMatchController'), isFalse);
  });
}

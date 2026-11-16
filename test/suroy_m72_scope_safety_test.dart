import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M72 completion audit does not add economy Story commits or Dula coupling', () {
    final audit = File(
      'lib/features/suroy/replay/domain/suroy_replay_completion_audit.dart',
    ).readAsStringSync();
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_runtime.dart',
    ).readAsStringSync();

    final combined = '$audit\n$runtime';
    expect(combined.contains('saveCampaign('), isFalse);
    expect(combined.contains('karmaBalance'), isFalse);
    expect(combined.contains('playerXp'), isFalse);
    expect(combined.contains('marketplace'), isFalse);
    expect(combined.contains('LocalDula'), isFalse);
    expect(combined.contains('DulaMatchController'), isFalse);
  });
}

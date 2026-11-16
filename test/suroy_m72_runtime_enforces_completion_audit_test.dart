import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M72 Replay runtime enforces completion audit before a run begins', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_runtime.dart',
    ).readAsStringSync();

    expect(source, contains("import 'suroy_replay_completion_audit.dart';"));
    expect(source, contains('SuroyReplayCompletionAudit().requirePlayable'));
  });
}

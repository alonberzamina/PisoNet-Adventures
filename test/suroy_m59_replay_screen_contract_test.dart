import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M59 Replay screen exposes setup run HUD retry and results contracts', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m59_replay_screen')"));
    expect(source, contains("Key('m59_replay_difficulty')"));
    expect(source, contains("Key('m59_replay_seed')"));
    expect(source, contains("Key('m59_begin_replay')"));
    expect(source, contains("Key('m59_replay_status_hud')"));
    expect(source, contains("Key('m59_replay_objective_hud')"));
    expect(source, contains("Key('m59_replay_results')"));
    expect(source, contains("Key('m59_retry_same_run')"));
    expect(source, contains("Key('m59_new_seed')"));
    expect(source, contains("Key('m59_exit_replay')"));
  });
}

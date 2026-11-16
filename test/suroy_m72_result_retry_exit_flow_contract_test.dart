import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M72 results retain retry new-seed and exit actions', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m59_retry_same_run')"));
    expect(source, contains("Key('m59_new_seed')"));
    expect(source, contains("Key('m59_exit_replay')"));
    expect(source, contains('RETRY SAME RUN'));
    expect(source, contains('NEW SEED'));
    expect(source, contains('EXIT REPLAY'));
  });
}

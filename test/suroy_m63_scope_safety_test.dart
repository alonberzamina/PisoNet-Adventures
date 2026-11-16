import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 Nanai Replay pass does not touch Dula systems', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
    expect(source.contains('consumedCoinIds'), isFalse);
  });
}

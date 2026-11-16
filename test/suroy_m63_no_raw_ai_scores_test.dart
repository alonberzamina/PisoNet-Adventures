import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 player feedback does not expose raw AI calculation language', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_nanai_feedback.dart',
    ).readAsStringSync();

    expect(source.contains('targetScore'), isFalse);
    expect(source.contains('pathWeight'), isFalse);
    expect(source.contains('adjacentSupport ='), isFalse);
    expect(source.contains('preferredTarget ='), isFalse);
  });
}

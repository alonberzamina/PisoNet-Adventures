import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M59 Replay presentation does not touch Dula or permanent sacrifice', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source.contains('DulaMatchController'), isFalse);
    expect(source.contains('LocalDula'), isFalse);
    expect(source.contains('dula_ai'), isFalse);
    expect(source.contains('TributeTransaction'), isFalse);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M59 player Replay setup does not expose implementation map selection', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source.contains('map dropdown'), isFalse);
    expect(source.contains('Siquijor'), isFalse);
    expect(source.contains('Davao'), isFalse);
    expect(source.contains('Biringan'), isFalse);
    expect(source.contains('choose a map'), isFalse);
  });
}

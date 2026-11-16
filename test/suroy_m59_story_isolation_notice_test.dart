import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M59 presentation states Replay Story and Coin isolation clearly', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains('Replay does not change Book 1 Story progress'));
    expect(source, contains('does not consume Coins'));
    expect(source.contains('saveCampaign'), isFalse);
    expect(source.contains('consumedCoinIds'), isFalse);
  });
}

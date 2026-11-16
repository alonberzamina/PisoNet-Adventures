import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';

void main() {
  test('M58 replay runtime cannot commit canonical Story state', () {
    final run = const SuroyReplayRuntime().beginLostKey(seed: 1);
    expect(const SuroyReplayRuntime().mayCommitCanonicalStory(run), isFalse);

    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_runtime.dart',
    ).readAsStringSync();
    expect(source.contains('SuroyCampaignState'), isFalse);
    expect(source.contains('saveCampaign'), isFalse);
    expect(source.contains('consumedCoinIds'), isFalse);
  });
}

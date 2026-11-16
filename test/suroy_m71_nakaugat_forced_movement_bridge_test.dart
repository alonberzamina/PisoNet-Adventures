import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 Replay forced movement routes through canonical Nakaugat authority', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('forceMoveAlliedBeing('));
    expect(source, contains('SuroyCrossBeingInteractionRuntime()'));
    expect(source, contains('.forceMovePlayerBody('));
    expect(source, contains('mapId: replayMapId'));
  });
}

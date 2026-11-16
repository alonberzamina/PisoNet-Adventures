import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_endgame_court_bridge.dart';

void main() {
  test('M8 rejects unknown Court ids instead of silently falling back', () {
    const bridge = SuroyEndgameCourtBridge();
    expect(() => bridge.resolveCourt('missing_suroy_court'), throwsStateError);
  });
}

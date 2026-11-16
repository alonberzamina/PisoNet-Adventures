import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M71 Replay surfaces Nakaugat status for selected Forest Kapre', () {
    final runtime = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();
    final screen = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(runtime, contains('selectedKapreNakaugatActive'));
    expect(screen, contains("Key('m71_nakaugat_status')"));
    expect(screen, contains('NAKAUGAT +8 / NEW ROUND'));
  });
}

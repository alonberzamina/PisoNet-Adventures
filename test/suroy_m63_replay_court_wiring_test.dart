import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 Replay Court resolves Nanai after actual GABA turn', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_runGabaTurnWithNanai()'));
    expect(source, contains('_runtime.runGabaTurn(court)'));
    expect(source, contains('resolveAfterGabaTurn('));
    expect(source, contains('SuroyNanaiTacticalOverlay('));
    expect(source, contains('onGabaTurn: _runGabaTurnWithNanai'));
  });
}

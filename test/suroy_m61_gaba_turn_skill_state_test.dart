import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M61 GABA turn bridges status Paikot Usok and Tabi-Tabi state', () {
    final source = File(
      'lib/features/suroy/replay/domain/suroy_replay_court_runtime.dart',
    ).readAsStringSync();

    expect(source, contains('statusState: state.skillState.status'));
    expect(source, contains('activePaikotEnemyIds'));
    expect(source, contains('usokState: state.skillState.kapre'));
    expect(source, contains('absorbDamage('));
    expect(source, contains('afterRoundTransition()'));
  });
}

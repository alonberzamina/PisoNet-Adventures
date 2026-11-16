import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M4 orchestrator stays isolated from Dula Local Dula AI and snapshots', () {
    final source = File(
      'lib/features/suroy/domain/suroy_endgame_prototype.dart',
    ).readAsStringSync();

    expect(source, isNot(contains('features/dula')));
    expect(source, isNot(contains('DulaMatchController')));
    expect(source, isNot(contains('local_dula')));
    expect(source, isNot(contains('lan_session')));
    expect(source, isNot(contains('match_sync')));
    expect(source, isNot(contains('ai_controller')));
    expect(source, isNot(contains('snapshot_codec')));
    expect(source, isNot(contains('SharedPreferences')));
  });
}

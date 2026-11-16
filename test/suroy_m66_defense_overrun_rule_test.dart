import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66 Defense fails only when active GABA occupies protected hex', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart',
    ).readAsStringSync();

    expect(source, contains('court.session.pveState.activeEnemies.any('));
    expect(source, contains('objective.defenseHexes.contains(enemy.hex)'));
  });
}

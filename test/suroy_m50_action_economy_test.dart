import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M50 both Manananggal attacks consume the active Suroy action economy', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final dagitStart =
        source.indexOf('if (attacker.kind == SuroyPlayerBeingKind.manananggal)');
    expect(dagitStart, greaterThanOrEqualTo(0));
    final dagitRegion = source.substring(
      dagitStart,
      source.indexOf('if (attacker.kind == SuroyPlayerBeingKind.kapre)', dagitStart),
    );
    expect(dagitRegion, contains('_consumePlayerAttackAction(attacker.runtimeId)'));

    final hagupitStart = source.indexOf('Future<void> _useHagupit()');
    expect(hagupitStart, greaterThanOrEqualTo(0));
    final hagupitEnd = source.indexOf('Future<void> _useTikTik()', hagupitStart);
    final hagupitRegion = source.substring(hagupitStart, hagupitEnd);
    expect(hagupitRegion, contains('_consumePlayerAttackAction(attacker.runtimeId)'));
  });
}

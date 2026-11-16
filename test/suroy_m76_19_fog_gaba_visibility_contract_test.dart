import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.21.3 live GABA existence persists while court rendering obeys fog', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(
      source,
      contains(
        'for (final enemy in _pveState.activeEnemies)\n'
        '                if (visible.contains(enemy.hex))',
      ),
    );
    expect(source, contains('gabaManifestation: true'));
  });

  test('M76.19 endgame visibility is based on current allied sight', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final sight = File(
      'lib/features/suroy/domain/suroy_endgame_party_sight.dart',
    ).readAsStringSync();
    expect(source, contains('return const SuroyEndgamePartySight().visibleNow('));
    expect(source, contains('party: _playerParty, fallbackHex: fallbackHex, adjacency: _adjacency'));
    expect(sight, contains('for (final being in party.activeBeings)'));
    expect(source, contains('Set<int> _endgameVisibleNow(int fallbackHex)'));
    expect(source, contains('for (final being in _playerParty.activeBeings)'));
    expect(
      sight,
      contains('radius: SuroyDulaGameplayParity.moveAllowance(being)'),
    );
    expect(
      sight,
      contains('if (being.kind != SuroyPlayerBeingKind.kapre)'),
    );
    expect(
      source,
      contains('final visible = _endgameVisibleNow(current);'),
    );
  });

  test('M76.21.3 fog overlay and live GABA presentation share current sight', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyFogOfWarOverlay('));
    expect(source, contains('terrainVeil: true'));
    expect(source, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(source, contains('if (visible.contains(enemy.hex))'));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.21.3 active GABA existence is preserved while rendering obeys fog', () {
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
  });

  test('M76.21.4 screen passes explicit defeated GABA ids', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('defeatedGabaInstanceIds: <String>{'));
    expect(source, contains('for (final enemy in _pveState.enemies.values)'));
    expect(
      source,
      contains('if (enemy.isDefeated || enemy.hp <= 0) enemy.runtimeId'),
    );
  });


  test('M76.21.4 fog gate still controls live GABA presentation', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        'for (final enemy in _pveState.activeEnemies)\n'
        '                if (visible.contains(enemy.hex))',
      ),
    );
    expect(source, isNot(contains('visible.contains(enemy.hex) || enemy.hp <= 0')));
  });

  test('M76.21.2 copied Dula death lifecycle requires actual defeat truth', () {
    final source = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(source, contains('final Set<String> defeatedGabaInstanceIds;'));
    expect(
      source,
      contains(
        'if (!widget.defeatedGabaInstanceIds.contains(oldVisual.instanceId))',
      ),
    );
    expect(source, contains('Timer(const Duration(milliseconds: 1550)'));
    expect(source, contains('defeatOnMount: true,'));
  });

  test('M76.21.2 keeps orientation and Dula animation inputs intact', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(court, contains('bool? _gabaFacingTowardKapre('));
    expect(court, contains('return gabaX < kapreX;'));
    expect(
      art,
      contains("widget.facesRightOverride ?? widget.ownerId == 'player_a'"),
    );
    expect(art, contains('_defeatOnMountPending'));
  });
}

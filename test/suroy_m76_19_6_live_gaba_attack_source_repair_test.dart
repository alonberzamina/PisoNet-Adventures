import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.21.3 pixel court renders only combat-active GABA in current sight', () {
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

  test('M76.19.6 combat and HUD remain on activeEnemies', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_pveState.activeEnemies.isEmpty'));
    expect(source, contains(r"'${_pveState.activeEnemies.length} ACTIVE"));
  });

  test('M76.19.6 keeps GABA visual identity and animation routing', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('gabaManifestation: true'));
    expect(source, contains('_gabaAttackPulseById[enemy.runtimeId] ?? 0'));
    expect(source, contains('_gabaMoveSerialById[enemy.runtimeId] ?? 0'));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.5 defeated GABA stay mounted but cannot intercept taps', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(court, contains('final figure=IgnorePointer('));
    expect(court, contains('ignoring:being.isDefeated'));
    expect(court, contains('child:GestureDetector('));
  });

  test('M76.19.5 defeated beings never contribute legal attack targets', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      court,
      contains(
        'if(target.ownerId==attacker.ownerId || target.isDefeated)continue;',
      ),
    );
  });

  test('M76.19.6 preserves attackability repair and GABA aura presentation', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    // Gameplay existence remains on the active source while presentation
    // obeys current controlled-Being sight.
    expect(screen, contains('for (final enemy in _pveState.activeEnemies)'));
    expect(screen, contains('if (visible.contains(enemy.hex))'));

    // GABA identity remains intact.
    expect(court, contains('_GabaCorruptionAura(size: size)'));
    expect(court, contains("key: const Key('suroy_gaba_marker')"));
  });
}

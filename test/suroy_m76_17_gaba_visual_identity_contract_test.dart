import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.17 marks only endgame GABA snapshots for hostile presentation', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(screen, contains('gabaManifestation: true'));
    expect(
      screen,
      contains("ownerId: 'player_b', // Suroy visual side B: GABA"),
    );
    expect(
      screen,
      isNot(contains(
        "ownerId: 'player_a', // Suroy visual side A: allied party\n"
        "                    hex: being.hex,\n"
        "                    hp: being.hp,\n"
        "                    maxHp: being.maxHp,\n"
        "                    gabaManifestation: true",
      )),
    );
  });

  test('M76.17 court model keeps GABA identity presentation-only', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/dula_court_presentation_parity.dart',
    ).readAsStringSync();

    expect(court, contains('this.gabaManifestation = false'));
    expect(court, contains('final bool gabaManifestation;'));
    expect(court, contains('gabaManifestationInstanceIds: <String>{'));
    expect(court, contains('if (being.gabaManifestation) being.instanceId'));
  });

  test('M76.17 reuses normal Being asset inside a distinct GABA shell', () {
    final copiedCourt = File(
      'lib/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(copiedCourt, contains('class _GabaManifestationShell'));
    expect(copiedCourt, contains('class _GabaWrongShadowPainter'));
    expect(copiedCourt, contains("child:BeingBattleFigure("));
    expect(copiedCourt, contains("key: const Key('suroy_gaba_marker')"));
    expect(copiedCourt, contains("'GABA'"));
    expect(copiedCourt, contains('disableAnimations'));
    expect(copiedCourt, contains('gabaManifestationInstanceIds.contains'));
  });
}

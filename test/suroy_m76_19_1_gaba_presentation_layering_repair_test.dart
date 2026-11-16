import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.1 GABA instability belongs to creature art, not outer shell', () {
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(art, contains('this.gabaManifestation = false'));
    expect(art, contains('final bool gabaManifestation;'));
    expect(
      art,
      contains('widget.gabaManifestation && !_motionDisabled'),
    );

    // HP gauge remains outside the creature-only transform.
    final hpIndex = art.indexOf('if(widget.showHpGauge)');
    final creatureIndex = art.indexOf(
      'left: widget.size * .02',
      hpIndex,
    );
    final gabaTransformIndex = art.indexOf(
      'widget.gabaManifestation && !_motionDisabled',
      creatureIndex,
    );
    expect(hpIndex, greaterThanOrEqualTo(0));
    expect(creatureIndex, greaterThan(hpIndex));
    expect(gabaTransformIndex, greaterThan(creatureIndex));

    // The outer shell is now decoration-only; it no longer owns an animation
    // controller or translates/fades the complete BeingBattleFigure.
    final shellStart = court.indexOf(
      'class _GabaManifestationShell extends StatelessWidget',
    );
    final auraStart = court.indexOf(
      'class _GabaCorruptionAura',
      shellStart,
    );
    final shell = court.substring(shellStart, auraStart);

    expect(shell, isNot(contains('AnimationController')));
    expect(shell, isNot(contains('Transform.translate')));
    expect(shell, isNot(contains('Opacity(')));
    expect(shell, contains('bottom: -size * .075'));
    expect(shell, contains('_GabaCorruptionAura(size: size)'));
  });

  test('M76.19.1 court passes GABA identity into BeingBattleFigure', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      court,
      contains(
        'gabaManifestation:\n'
        '                                  gabaManifestationInstanceIds.contains(',
      ),
    );
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.14 all known court surfaces keep the landscape policy', () {
    final policy = File('lib/app/orientation_policy.dart').readAsStringSync();
    final dulaCourt =
        File('lib/features/dula/presentation/dula_court_screen.dart')
            .readAsStringSync();
    final dulaExactHex = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    final suroy = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(policy, contains('DeviceOrientation.landscapeLeft'));
    expect(policy, contains('DeviceOrientation.landscapeRight'));

    expect(dulaCourt, contains('OrientationPolicy.applyCourtPolicy()'));
    expect(dulaCourt, contains('OrientationPolicy.applyMenuPolicy()'));
    expect(dulaExactHex, contains('OrientationPolicy.applyCourtPolicy()'));
    expect(dulaExactHex, contains('OrientationPolicy.applyMenuPolicy()'));

    expect(
      suroy,
      contains("import '../../../app/orientation_policy.dart';"),
    );
    expect(suroy, contains('OrientationPolicy.applyCourtPolicy();'));
    expect(suroy, contains('OrientationPolicy.applyMenuPolicy();'));
  });

  test('M77.14 responsive VN contract survives continuous Scene 1 to Scene 2 flow', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('final viewport = MediaQuery.sizeOf(context);'));
    expect(source, contains('(viewport.width * .30).clamp(220.0, 390.0)'));
    expect(source, contains('final compactLandscape = viewport.height < 500;'));
    expect(source, contains('(viewport.width * .26).clamp(150.0, 210.0)'));
    expect(source, contains('final portraitTop = compactLandscape'));
    expect(source, contains('final portraitBottom = compactLandscape'));
    expect(
      source,
      contains(
        'final dialogueTop = compactLandscape ? viewport.height * .34 : null;',
      ),
    );

    expect(source, contains('right: contentRight'));
    expect(source, contains('width: portraitWidth'));
    expect(source, contains('SingleChildScrollView('));
    expect(source, contains('fit: BoxFit.cover'));

    expect(source, contains("label: const Text('CONTINUE')"));
    expect(source, isNot(contains("'BEGIN SCENE 2'")));

    expect(source, isNot(contains('width: 390,')));
    expect(source, isNot(contains('right: portrait == null ? 40 : 430,')));
  });
}

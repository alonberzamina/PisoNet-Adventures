import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.1.1 GABA opacity ternary uses valid Dart syntax', () {
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(art, isNot(contains('?.94')));
    expect(art, contains('? 0.94'));
    expect(art, contains('widget.gabaManifestation'));
  });

  test('M76.19.1.1 keeps the corrected stable outer shell baseline', () {
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      court,
      contains('class _GabaManifestationShell extends StatelessWidget'),
    );
    expect(court, contains("key: const Key('suroy_gaba_marker')"));
    expect(court, contains("'GABA'"));
  });
}

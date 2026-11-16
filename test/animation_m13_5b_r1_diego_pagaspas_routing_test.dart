import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13.5B-R1 forces Manananggal upper frame refresh by asset key', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(
      source,
      contains('gaplessPlayback:usesTiyanakFrames||isManananggal'),
    );
    expect(source, contains('manananggalMovePoseKey'));
  });

  test('Diego Pagaspas uses left semantic frame assets', () {
    final source = File('lib/features/dula/presentation/being_battle_art.dart')
        .readAsStringSync();

    expect(
      source,
      contains("final manananggalFrameDirection=_facesRight?'right':'left';"),
    );
    expect(source, contains('manananggalPagaspasPoseName('));
    expect(source, contains('facesRight:_facesRight'));
    expect(
      source,
      contains(
        "'manananggal_\${manananggalFrameDirection}_\$manananggalUpperFrameName.png'",
      ),
    );
  });

  test('all six Diego Pagaspas PNGs exist', () {
    const root = 'assets/beings/manananggal_production_atlas';
    const files = <String>[
      'manananggal_left_pagaspas_anticipation.png',
      'manananggal_left_pagaspas_upstroke.png',
      'manananggal_left_pagaspas_peak.png',
      'manananggal_left_pagaspas_downstroke.png',
      'manananggal_left_pagaspas_recovery.png',
      'manananggal_left_pagaspas_reset.png',
    ];
    for (final name in files) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });
}

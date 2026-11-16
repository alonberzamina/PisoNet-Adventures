import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13.5B-R2 preserves dedicated Manananggal move key', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('manananggalMovePoseKey'));
    expect(
      source,
      contains('manananggalState==ManananggalAnimationState.move'),
    );
  });

  test('M13.7C.2 supersedes asset-path frame keys with gapless playback', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      source,
      isNot(contains('ValueKey<String>(manananggalUpperFrameAsset)')),
    );
    expect(source, contains('gaplessPlayback:usesTiyanakFrames||isManananggal'));
    expect(source, contains('manananggalPagaspasPoseName('));
  });

  test('Diego Pagaspas semantic assets remain present', () {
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

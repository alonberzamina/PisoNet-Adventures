import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/manananggal_pagaspas_presentation.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M13.5 complete Pagaspas installs twelve standalone PNGs', () {
    const names = <String>[
      'manananggal_right_pagaspas_anticipation.png',
      'manananggal_right_pagaspas_upstroke.png',
      'manananggal_right_pagaspas_peak.png',
      'manananggal_right_pagaspas_downstroke.png',
      'manananggal_right_pagaspas_recovery.png',
      'manananggal_right_pagaspas_reset.png',
      'manananggal_left_pagaspas_anticipation.png',
      'manananggal_left_pagaspas_upstroke.png',
      'manananggal_left_pagaspas_peak.png',
      'manananggal_left_pagaspas_downstroke.png',
      'manananggal_left_pagaspas_recovery.png',
      'manananggal_left_pagaspas_reset.png',
    ];

    for (final name in names) {
      final file = File('$root/$name');
      expect(file.existsSync(), isTrue, reason: 'Missing $name');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000), reason: '$name looks too small');
      expect(bytes.sublist(0, 4), <int>[137, 80, 78, 71]);
      final width =
          (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
      final height =
          (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
      expect(width, 512);
      expect(height, 512);
      expect(bytes[25], 6, reason: '$name must be RGBA');
    }
  });

  test('Maya and Diego share six semantic Pagaspas stages', () {
    const samples = <double>[.00, .20, .40, .58, .76, .94];
    const expected = <String>[
      'pagaspas_anticipation',
      'pagaspas_upstroke',
      'pagaspas_peak',
      'pagaspas_downstroke',
      'pagaspas_recovery',
      'pagaspas_reset',
    ];

    for (var i = 0; i < samples.length; i++) {
      expect(
        manananggalPagaspasPoseName(samples[i], facesRight: true),
        expected[i],
      );
      expect(
        manananggalPagaspasPoseName(samples[i], facesRight: false),
        expected[i],
      );
    }
  });

  test('renderer routes Pagaspas through semantic selector', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();
    expect(source, contains("import 'manananggal_pagaspas_presentation.dart';"));
    expect(source, contains('manananggalPagaspasPoseName('));
    expect(source, contains('facesRight:_facesRight'));
  });

  test('Pagaspas runtime contract remains present', () {
    final source = File(
      'lib/features/dula/presentation/manananggal_animation_runtime.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('ManananggalAnimationState.pagaspas: BeingAnimationContract('),
    );
  });
}

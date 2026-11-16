import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M13.5B Diego Pagaspas assets are production atlas PNGs', () {
    const root = 'assets/beings/manananggal_production_atlas';
    const names = <String>[
      'manananggal_left_pagaspas_anticipation.png',
      'manananggal_left_pagaspas_upstroke.png',
      'manananggal_left_pagaspas_peak.png',
      'manananggal_left_pagaspas_downstroke.png',
      'manananggal_left_pagaspas_recovery.png',
      'manananggal_left_pagaspas_reset.png',
    ];
    for (final name in names) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });
}

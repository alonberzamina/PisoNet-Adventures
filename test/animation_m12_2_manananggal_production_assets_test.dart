import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('M12.2 production assets use semantic directional attack frames', () {
    const required = <String>[
      'manananggal_right_dagit_impact.png',
      'manananggal_left_dagit_impact.png',
      'manananggal_right_hagupit_impact.png',
      'manananggal_left_hagupit_impact.png',
      'manananggal_right_pagaspas_peak.png',
      'manananggal_left_pagaspas_peak.png',
    ];

    for (final name in required) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });

  test('legacy numbered attack frames are retired', () {
    const retired = <String>[
      'manananggal_left_dagit_2.png',
      'manananggal_right_dagit_2.png',
      'manananggal_left_hagupit_2.png',
      'manananggal_right_hagupit_2.png',
      'manananggal_left_pagaspas_2.png',
      'manananggal_right_pagaspas_2.png',
    ];
    for (final name in retired) {
      expect(File('$root/$name').existsSync(), isFalse, reason: '$name should be retired');
    }
  });
}

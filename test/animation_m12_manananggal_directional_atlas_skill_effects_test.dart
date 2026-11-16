import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';

  test('directional Manananggal semantic attack assets exist for both owners', () {
    const required = <String>[
      'manananggal_right_dagit_anticipation.png',
      'manananggal_left_dagit_anticipation.png',
      'manananggal_right_hagupit_anticipation.png',
      'manananggal_left_hagupit_anticipation.png',
      'manananggal_right_pagaspas_anticipation.png',
      'manananggal_left_pagaspas_anticipation.png',
    ];

    for (final name in required) {
      expect(File('$root/$name').existsSync(), isTrue, reason: 'Missing $name');
    }
  });

  test('production effects remain present', () {
    const fx = 'assets/beings/manananggal_production_fx';
    expect(File('$fx/dagit_fx.png').existsSync(), isTrue);
    expect(File('$fx/hagupit_fx.png').existsSync(), isTrue);
    expect(File('$fx/pagaspas_fx.png').existsSync(), isTrue);
  });
}

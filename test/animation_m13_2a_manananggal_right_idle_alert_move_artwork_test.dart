import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';
  const states = <String>[
    'idle_1', 'idle_2', 'idle_3', 'alert', 'move_1', 'move_2', 'move_3',
  ];

  test('M13.2A has seven standalone Maya/right Manananggal PNG poses', () {
    final payloads = <String>{};
    for (final state in states) {
      final file = File('$root/manananggal_right_$state.png');
      expect(file.existsSync(), isTrue, reason: 'Missing $state artwork');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000), reason: '$state should be a real production artwork');
      payloads.add(base64Encode(bytes));
    }
    expect(payloads.length, states.length,
        reason: 'Every semantic pose must be its own distinct PNG, not duplicated artwork');
  });

  test('M13.2A pose PNGs are 512x512 RGBA', () {
    for (final state in states) {
      final bytes = File('$root/manananggal_right_$state.png').readAsBytesSync();
      expect(bytes.length, greaterThanOrEqualTo(26));
      expect(bytes.sublist(1, 4), equals(<int>[80, 78, 71]));
      final width = (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
      final height = (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
      final colorType = bytes[25];
      expect(width, 512, reason: '$state width');
      expect(height, 512, reason: '$state height');
      expect(colorType, 6, reason: '$state must be RGBA PNG');
    }
  });

  test('M13.2A artwork workflow manifest locks Sirena-style standalone-pose policy', () {
    final manifest = File('docs/manananggal_m13_2a_manifest.json');
    expect(manifest.existsSync(), isTrue);
    final text = manifest.readAsStringSync();
    expect(text, contains('separately authored complete transparent PNG'));
    expect(text, contains('No cut-and-splice'));
    expect(text, contains('assets/beings/manananggal_upper.png'));
    expect(text, contains('left_facing_status'));
  });

  test('M13.2A does not remove the existing Diego/left production poses', () {
    for (final state in states) {
      expect(File('$root/manananggal_left_$state.png').existsSync(), isTrue,
          reason: 'M13.2A must leave Diego/left assets intact until M13.2B');
    }
  });
}

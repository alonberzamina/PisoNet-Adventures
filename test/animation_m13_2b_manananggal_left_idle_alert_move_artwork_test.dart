import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/manananggal_production_atlas';
  const states = <String>[
    'idle_1', 'idle_2', 'idle_3', 'alert', 'move_1', 'move_2', 'move_3',
  ];

  test('M13.2B installs seven standalone Diego/left Manananggal PNG poses', () {
    final payloads = <String>{};
    for (final state in states) {
      final file = File('$root/manananggal_left_$state.png');
      expect(file.existsSync(), isTrue, reason: 'Missing left $state artwork');
      final bytes = file.readAsBytesSync();
      expect(bytes.length, greaterThan(50000),
          reason: '$state should be a real production artwork');
      payloads.add(base64Encode(bytes));
    }
    expect(payloads.length, states.length,
        reason: 'Every Diego semantic pose must be a distinct standalone PNG');
  });

  test('M13.2B Diego pose PNGs are 512x512 RGBA', () {
    for (final state in states) {
      final bytes = File('$root/manananggal_left_$state.png').readAsBytesSync();
      expect(bytes.length, greaterThanOrEqualTo(26));
      expect(bytes.sublist(1, 4), equals(<int>[80, 78, 71]));
      final width =
          (bytes[16] << 24) | (bytes[17] << 16) | (bytes[18] << 8) | bytes[19];
      final height =
          (bytes[20] << 24) | (bytes[21] << 16) | (bytes[22] << 8) | bytes[23];
      final colorType = bytes[25];
      expect(width, 512, reason: '$state width');
      expect(height, 512, reason: '$state height');
      expect(colorType, 6, reason: '$state must be RGBA PNG');
    }
  });

  test('M13.2B preserves Maya/right production poses', () {
    for (final state in states) {
      expect(File('$root/manananggal_right_$state.png').existsSync(), isTrue,
          reason: 'M13.2B must not remove Maya/right $state');
    }
  });

  test('M13.2B manifest locks Sirena-style pre-rendered directional PNG workflow', () {
    final manifest = File('docs/manananggal_m13_2b_manifest.json');
    expect(manifest.existsSync(), isTrue);
    final text = manifest.readAsStringSync();
    expect(text, contains('Sirena left-facing atlas PNGs are pixel-exact'));
    expect(text, contains('No sprite-sheet crop'));
    expect(text, contains('no body-part cut-and-splice'));
    expect(text, contains('no runtime mirroring'));
    expect(text, contains('assets/beings/manananggal_upper.png'));
  });
}

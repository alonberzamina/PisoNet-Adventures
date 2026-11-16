import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('R2A-R1 pubspec explicitly declares Tikbalang production atlas', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(
      pubspec,
      contains('assets/beings/tikbalang_production_atlas/'),
    );
  });

  test('R2A-R1 Tikbalang production atlas contains all 14 required PNGs', () {
    const root = 'assets/beings/tikbalang_production_atlas';
    const poses = <String>[
      'idle_1',
      'idle_2',
      'idle_3',
      'alert',
      'move_1',
      'move_2',
      'move_3',
    ];

    for (final direction in <String>['right', 'left']) {
      for (final pose in poses) {
        final path = '$root/tikbalang_${direction}_$pose.png';
        expect(
          File(path).existsSync(),
          isTrue,
          reason: 'Missing required Tikbalang asset: $path',
        );
      }
    }
  });
}

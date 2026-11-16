import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const root = 'assets/beings/tikbalang_production_atlas';
  const stages = <String>[
    'idle_1',
    'idle_2',
    'idle_3',
    'alert',
    'move_1',
    'move_2',
    'move_3',
  ];

  test('R8 installs generated Tikbalang atlas frames for both directions', () {
    for (final direction in <String>['right', 'left']) {
      for (final stage in stages) {
        final file = File('$root/tikbalang_${direction}_$stage.png');
        expect(file.existsSync(), isTrue, reason: 'Missing $direction $stage');
      }
    }
  });

  test('renderer still references Tikbalang production routing', () {
    final source = File(
      'lib/features/dula/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(source, contains('tikbalangProductionFrameActive'));
    expect(source, contains('tikbalangFrameAsset'));
  });
}

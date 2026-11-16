import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.17 cinematic waits for player Continue on every panel', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final cinematicStart = source.indexOf(
      'class _Chapter16KapreWaterDefenseCinematic extends StatefulWidget',
    );
    final cinematicEnd = source.indexOf(
      'class _Chapter16Scene1PortraitFrame extends StatelessWidget',
      cinematicStart,
    );
    expect(cinematicStart, isNonNegative);
    expect(cinematicEnd, greaterThan(cinematicStart));
    final cinematic = source.substring(cinematicStart, cinematicEnd);

    expect(source, contains("key: const Key('m77_17_cinematic_continue')"));
    expect(source, contains('void _advancePanel()'));
    expect(source, contains('int get _panel => widget.panel;'));
    expect(source, contains('void _advancePanel() => widget.onComplete();'));
    expect(source, contains('_commitChapter16Progress('));
    expect(source, contains('widget.onComplete();'));

    expect(cinematic, isNot(contains('Future<void> _runSequence() async')));
    expect(cinematic, isNot(contains('await Future<void>.delayed')));
  });

  test('M77.17 uses approved PNG cinematic assets and canonical Kapre close-up', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    for (final asset in <String>[
      'suroy_ch16_kapre_cinematic_01_calm.png',
      'suroy_ch16_kapre_cinematic_02_stands.png',
      'suroy_ch16_kapre_cinematic_03_water_strike.png',
      'suroy_ch16_kapre_cinematic_04_after.png',
      'suroy_ch16_kapre_scene2_closeup.png',
    ]) {
      expect(source, contains(asset));
    }
  });
}

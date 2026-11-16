import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.16 Kapre entry keeps dedicated VN close-up under M77.19 transition refinement', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('12 => _chapter16KapreVnAsset'));
    expect(
      source,
      contains(
        "'assets/ui/mockup_graphics/suroy_ch16_kapre_scene2_closeup.png'",
      ),
    );
    expect(source, contains("12 => 'Don’t move.'"));
    expect(source, contains("12 => '…This isn’t mine.'"));

    expect(
      source,
      contains("transitionKeyPrefix: 'm77_19_scene2_ocean_warning'"),
    );
    expect(
      source,
      contains("key: Key('\${widget.transitionKeyPrefix}_pan_shake')"),
    );
  });

  test('M77.17 uses four approved full-screen panels with manual Continue', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains("key: const Key('m77_17_kapre_water_defense_cinematic')"),
    );
    expect(source, contains('_chapter16KapreDefenseCinematicAssets'));
    expect(source, contains("key: const Key('m77_17_cinematic_continue')"));
    expect(source, contains('void _advancePanel()'));
    expect(source, contains('int get _panel => widget.panel;'));
    expect(source, contains('void _advancePanel() => widget.onComplete();'));
    expect(source, contains('_commitChapter16Progress('));
    expect(source, contains('AnimatedSwitcher('));
    expect(source, contains('fit: BoxFit.cover'));

    expect(source, isNot(contains('Future<void> _runSequence() async')));
  });

  test('M77.19 still hides the source of the water attack', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final start = source.indexOf('class _Chapter16Scene1OpeningCutscene');
    final end = source.indexOf('class _Chapter16Scene1PortraitFrame');
    final scene = source.substring(start, end).toLowerCase();

    expect(scene, isNot(contains('bakunawa')));
    expect(scene, isNot(contains('teleport coin')));
    expect(scene, isNot(contains('portal')));
  });

  test('M77.19 preserves Chapter 16 beat cap and compact landscape VN', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(source, contains('final compactLandscape = viewport.height < 500;'));
    expect(source, contains('(viewport.width * .26).clamp(150.0, 210.0)'));
  });
}

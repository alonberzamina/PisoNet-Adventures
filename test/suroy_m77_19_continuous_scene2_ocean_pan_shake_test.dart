import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.20 Scene 1 connects to Scene 2 with the same pan-shake transition and no BEGIN SCENE 2 click', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("if (beat == 5)"));
    expect(source, contains("transitionKeyPrefix: 'm77_20_scene1_scene2'"));
    expect(source, contains('6 => 1400'));
    expect(source, contains("key: Key('m77_19_scene_bridge_\$beat')"));
    expect(source, contains("label: const Text('CONTINUE')"));

    expect(source, isNot(contains("'BEGIN SCENE 2'")));
    expect(source, isNot(contains('_scene1Complete')));
    expect(source, isNot(contains("5 => 'SCENE 1 — COMPLETE'")));
  });

  test('M77.20 both transitions pan toward the ocean, shake, and build a seven-hex gaba aura without revealing Bakunawa', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("transitionKeyPrefix: 'm77_20_scene1_scene2'"));
    expect(source, contains("transitionKeyPrefix: 'm77_19_scene2_ocean_warning'"));
    expect(source, contains("key: Key('\${widget.transitionKeyPrefix}_pan_shake')"));
    expect(source, contains("key: Key('\${widget.transitionKeyPrefix}_court')"));
    expect(source, contains('duration: const Duration(milliseconds: 5200)'));
    expect(
      source,
      contains('panProgress = 1 - Curves.easeInOutCubic.transform(local);'),
    );
    expect(source, contains('panProgress = 0;'));
    expect(
      source,
      contains('panProgress = Curves.easeInOutCubic.transform(local);'),
    );
    expect(source, contains('final strength = local < .38 ? 3.0 : 7.5;'));
    expect(
      source,
      contains('take(7).toList(growable: false);'),
    );
    expect(source, contains('showGabaAura: true'));

    // M77.21 reuses the approved GABA-being corruption aura treatment.
    expect(source, contains('class _Chapter16ApprovedGabaCorruptionAura'));
    expect(source, contains('Color(0xB04A126F)'));
    expect(source, contains('Color(0x8FC6283D)'));
    expect(source, contains('Color(0xFF6E238F)'));
    expect(source, contains('Color(0xFFE03850)'));
    expect(source, contains('duration: const Duration(milliseconds: 2200)'));

    // First transition is half-saturated; second is full saturation.
    expect(source, contains('gabaAuraSaturation: .50'));
    expect(source, contains('gabaAuraSaturation: 1.0'));
    expect(source, contains('_saturationMatrix(widget.saturation)'));

    // The rejected blue ring treatment must be gone.
    expect(source, isNot(contains('0xFFAAEEFF')));
    expect(source, isNot(contains('0xFF53B5FF')));
    expect(source, isNot(contains('0xFF5737C8')));

    expect(source, contains('do not reveal the Gaba Bakunawa here; only its spreading'));
  });

  test('M77.20 aura transitions still preserve Kapre timing and cinematic order', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('_chapter16QaBeat >= 12'));
    expect(source, contains('12 => _chapter16KapreVnAsset'));
    expect(source, contains('if (beat == 11)'));
    expect(source, contains('if (beat == 13)'));
    expect(
      source,
      contains("key: const Key('m77_17_kapre_water_defense_cinematic')"),
    );
  });
}

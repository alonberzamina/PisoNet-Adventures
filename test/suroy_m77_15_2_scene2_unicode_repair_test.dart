import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.15.2 Chapter 16 Scene 2 text is valid UTF-8, not mojibake', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains("12 => 'Don\u2019t move.'"));
    expect(source, contains("12 => '\u2026This isn\u2019t mine.'"));
    expect(source, contains("'CHAPTER 16 \u00B7 SIQUIJOR'"));
    // M77.19 intentionally removed the obsolete Scene 1 completion card.
    expect(source, isNot(contains("'SCENE 1 — COMPLETE'")));
    expect(source, isNot(contains("'BEGIN SCENE 2'")));
    expect(source, isNot(contains("'SCENE 2 \u2014 COMPLETE'")));
    expect(source, contains("_departChapter16ForDavao"));

    expect(source, isNot(contains('Don\u00E2\u20AC\u2122t move.')));
    expect(source, isNot(contains('\u00E2\u20AC\u00A6This isn\u00E2\u20AC\u2122t mine.')));
    expect(source, isNot(contains('CHAPTER 16 \u00C2\u00B7 SIQUIJOR')));
  });

  test('M77.15.2 keeps Scene 2 progression and compact landscape behavior', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('if (_chapter16QaBeat >= 16) return;'));
    expect(source, contains('_chapter16QaBeat >= 12'));
    expect(source, contains('final compactLandscape = viewport.height < 500;'));
    expect(source, contains('(viewport.width * .26).clamp(150.0, 210.0)'));
    expect(
      source,
      contains("key: const Key('m77_15_scene2_displacement_blackout')"),
    );
  });
}

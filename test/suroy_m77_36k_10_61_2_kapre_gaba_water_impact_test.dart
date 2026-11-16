import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('K61.2 makes the ambush a broad corrupted flood, not a thin beam', () {
    final presentation = File(
      'lib/features/suroy/presentation/'
      'suroy_kapre_defeat_court_cinematic.dart',
    ).readAsStringSync();

    expect(presentation, contains('radius * 2.25'));
    expect(presentation, contains('radius * 1.86'));
    expect(presentation, contains('radius * 1.48'));
    expect(presentation, contains('for (var band = -5; band <= 5; band++)'));
    expect(presentation, contains('k10611_kapre_waterblast'));
    expect(presentation, isNot(contains('_KapreGabaAssaultPainter')));
  });

  test('K61.2 builds threat, impact flash, shockwaves, spray and mist', () {
    final presentation = File(
      'lib/features/suroy/presentation/'
      'suroy_kapre_defeat_court_cinematic.dart',
    ).readAsStringSync();

    expect(presentation, contains('_KapreGabaAuraGatherPainter'));
    expect(presentation, contains('for (var stream = 0; stream < 18; stream++)'));
    expect(presentation, contains('Colors.white.withValues(alpha: .95 * flash)'));
    expect(presentation, contains('for (var ring = 0; ring < 3; ring++)'));
    expect(presentation, contains('for (var drop = 0; drop < 28; drop++)'));
    expect(presentation, contains('_KapreImpactAftermathPainter'));
    expect(presentation, contains('k10612_kapre_impact_mist'));
  });

  test('K61.2 shakes only the Court and honors Reduce Motion', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final presentation = File(
      'lib/features/suroy/presentation/'
      'suroy_kapre_defeat_court_cinematic.dart',
    ).readAsStringSync();

    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();
    expect(screen, contains('return SuroyPixelCourt('));
    expect(screen, contains('impactShakeActive:'));
    expect(screen, contains('impactShakeSerial:'));
    expect(court, contains('k10612_kapre_impact_court_shake'));
    expect(court, contains('Transform.translate('));
    expect(court, contains('disableAnimations'));
    expect(presentation, contains('reducedDuration = Duration(milliseconds: 650)'));
  });

  test('K61.2 preserves the impact-before-defeat persistence boundary', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final methodStart = screen.indexOf(
      'Future<void> _playKapreWaterBlastAmbush() async',
    );
    final methodEnd = screen.indexOf(
      '// M77.36K.10.61 END:',
      methodStart,
    );
    final method = screen.substring(methodStart, methodEnd);

    final blastDuration = method.indexOf(
      'SuroyKapreImpactPresentation.blastDurationFor(reducedMotion)',
    );
    final completes = method.indexOf(
      'SuroyBook1KapreDefeatCinematicFactory().complete(',
    );
    final commits = method.indexOf('.commitCompletion(');
    final applies = method.indexOf('_applyKapreDefeatCinematic(completed);');

    expect(blastDuration, greaterThan(-1));
    expect(completes, greaterThan(blastDuration));
    expect(commits, greaterThan(completes));
    expect(applies, greaterThan(commits));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}

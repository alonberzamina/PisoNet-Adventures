import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_kapre_defeat_progress.dart';

void main() {
  test('K61.1 has six false-victory lines before the armed ambush', () {
    expect(SuroyKapreDefeatProgress.lineCount, 6);
    expect(SuroyKapreDefeatProgress.ambushArmedStage, 6);
    expect(SuroyKapreDefeatProgress.completeStage, 7);

    var campaign = const SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_17',
      currentStoryNodeId: 'book1_endgame_siquijor_hold',
    );
    for (var stage = 0;
        stage <= SuroyKapreDefeatProgress.completeStage;
        stage++) {
      final progress = SuroyKapreDefeatProgress(stage: stage);
      campaign = progress.stamp(campaign);
      final restored = SuroyKapreDefeatProgress.read(campaign);
      expect(restored.stage, stage);
      expect(restored.ambushArmed, stage == 6);
      expect(restored.complete, stage == 7);
    }
  });

  test('K61.1 preserves already completed K61 saves without replay', () {
    const legacyComplete = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_17',
      currentStoryNodeId: 'book1_endgame_siquijor_hold',
      storyFlags: <String>{'ch17.kapre.defeat_scene.v1.4'},
    );

    final restored = SuroyKapreDefeatProgress.read(legacyComplete);
    expect(restored.complete, isTrue);
    expect(restored.stage, SuroyKapreDefeatProgress.completeStage);
  });

  test('K61.1 commits Kapre defeat only after the visible water impact', () {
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

    final blastStarts = method.indexOf(
      '_kapreDefeatWaterBlastPlaying = true;',
    );
    final impactDuration = method.indexOf(
      'SuroyKapreImpactPresentation.blastDurationFor(reducedMotion)',
    );
    final completesParty = method.indexOf(
      'SuroyBook1KapreDefeatCinematicFactory().complete(',
    );
    final commits = method.indexOf('.commitCompletion(');
    final applies = method.indexOf('_applyKapreDefeatCinematic(completed);');

    expect(blastStarts, greaterThan(-1));
    expect(impactDuration, greaterThan(blastStarts));
    expect(completesParty, greaterThan(impactDuration));
    expect(commits, greaterThan(completesParty));
    expect(applies, greaterThan(commits));
    expect(method, contains('_kapreDefeatProgress.ambushArmed'));
  });

  test('K61.1 is a Court-only right-pan GABA water presentation', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/suroy/pixel_parity/presentation/'
      'dula_court_presentation_parity.dart',
    ).readAsStringSync();
    final presentation = File(
      'lib/features/suroy/presentation/'
      'suroy_kapre_defeat_court_cinematic.dart',
    ).readAsStringSync();

    expect(screen, contains('_kapreDefeatPanRequest++'));
    expect(screen, contains('animateIntroductionPanRestore:'));
    expect(court, contains('animateIntroductionPanRestore'));
    expect(court, contains('_introductionPan.reverse(from: 1)'));
    expect(presentation, contains('_KapreGabaAuraGatherPainter'));
    expect(presentation, contains('_KapreGabaWaterBlastPainter'));
    expect(presentation, contains('Color(0xFF5D1B73)'));
    expect(presentation, contains('Color(0xFFD93651)'));
    expect(presentation, contains('Color(0xFF35DCEB)'));
    expect(presentation, contains("'BOY: Kapre!'"));
    expect(presentation, isNot(contains('Image.asset(')));
    expect(presentation, isNot(contains('Navigator.')));
    expect(screen, isNot(contains('SuroyGabaBeingKind.manananggal')));
  });
}

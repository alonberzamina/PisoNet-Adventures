import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.36K.5.1 resume projection covers canonical route families', () {
    final source = File(
      'lib/features/suroy/domain/suroy_book1_endgame_resume_projection.dart',
    ).readAsStringSync();

    expect(source.contains("return 'book1_endgame_davao_hold';"), isTrue);
    expect(source.contains("return 'book1_endgame_biringan_hold';"), isTrue);
    expect(source.contains("return 'book1_endgame_siquijor_hold';"), isTrue);
    expect(source.contains("return 'chapter_19_kaptan_climax';"), isTrue);
    expect(source.contains('phaseForCampaign(campaign)'), isTrue);
  });

  test('chapter route prefers canonical savepoint map before legacy node route', () {
    final source = File(
      'lib/features/suroy/domain/suroy_chapter_route.dart',
    ).readAsStringSync();

    final resumeIndex = source.indexOf('mapIdForCampaign(campaign)');
    final legacyIndex =
        source.indexOf("storyNodeId == 'book1_endgame_davao_hold'");
    expect(resumeIndex, greaterThanOrEqualTo(0));
    expect(legacyIndex, greaterThan(resumeIndex));
    expect(source.contains("locationLabel: 'DAVAO'"), isTrue);
    expect(source.contains("locationLabel: 'BIRINGAN'"), isTrue);
    expect(source.contains("locationLabel: 'SIQUIJOR'"), isTrue);
  });

  test('Story startup projects persisted canonical savepoint before objective binding', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final projectionIndex = source.indexOf('projectCampaignForResume(startup.campaign)');
    final objectiveIndex = source.indexOf('SuroyBook1StoryObjectiveRegistry().resolve(_campaign)');

    expect(projectionIndex, greaterThanOrEqualTo(0));
    expect(objectiveIndex, greaterThan(projectionIndex));
    expect(source.contains('startup.campaign'), isTrue);
  });
}

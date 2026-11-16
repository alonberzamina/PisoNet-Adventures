import 'package:flutter_test/flutter_test.dart';
import '../lib/features/suroy/domain/suroy_book1_endgame_nanai_cues.dart';
import '../lib/features/suroy/domain/suroy_book1_endgame_phase.dart';
import '../lib/features/suroy/domain/suroy_campaign_state.dart';

void main() {
  const catalog = SuroyBook1EndgamePhaseCatalog();

  test('M77.36K.3.3 chapter ownership is canonical', () {
    expect(
      catalog
          .definitionFor(SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss)
          .chapterId,
      'chapter_16',
    );
    expect(
      catalog
          .definitionFor(SuroyBook1EndgamePhase.ch16BiringanManananggalBoss)
          .chapterId,
      'chapter_16',
    );
    expect(
      catalog
          .definitionFor(SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss)
          .chapterId,
      'chapter_17',
    );
    expect(
      catalog
          .definitionFor(SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand)
          .chapterId,
      'chapter_18',
    );
    expect(
      catalog
          .definitionFor(SuroyBook1EndgamePhase.ch19KaptanTributeCinematic)
          .chapterId,
      'chapter_19',
    );
  });

  test('savepoint ids round trip', () {
    for (final phase in SuroyBook1EndgamePhase.values) {
      final id = catalog.definitionFor(phase).savepointId;
      expect(catalog.phaseForSavepointId(id), phase);
    }
  });

  test('savepoint stamp uses existing activeCheckpointId', () {
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_16',
      currentStoryNodeId: 'chapter16_siquijor_leviathan',
    );

    final updated = catalog.stampSavepoint(
      campaign: campaign,
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
    );

    expect(updated.currentChapterId, 'chapter_17');
    expect(updated.currentStoryNodeId, 'chapter16_siquijor_leviathan');
    expect(updated.activeCheckpointId, 'ch17.siquijor.sirena_boss');
  });

  test('every phase has a Nanai cue and secrecy is preserved', () {
    expect(
      SuroyBook1EndgameNanaiCues.messages.length,
      SuroyBook1EndgamePhase.values.length,
    );

    for (final message in SuroyBook1EndgameNanaiCues.messages.values) {
      final lower = message.toLowerCase();
      expect(message.trim(), isNotEmpty);
      expect(lower.contains('teleportation coin'), isFalse);
      expect(lower.contains('teleport coin'), isFalse);
    }
  });
}

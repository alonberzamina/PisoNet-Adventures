import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../lib/features/suroy/domain/suroy_book1_endgame_phase.dart';
import '../lib/features/suroy/domain/suroy_book1_endgame_runtime_reconstruction_adapter.dart';
import '../lib/features/suroy/domain/suroy_campaign_state.dart';

void main() {
  test('M77.36K.8 adapter resolves every canonical phase and K.6 contract', () {
    const adapter = SuroyBook1EndgameRuntimeReconstructionAdapter();

    for (final entry in SuroyBook1EndgamePhaseCatalog.definitions.entries) {
      final definition = entry.value;
      final campaign = SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: definition.chapterId,
        currentStoryNodeId: 'compatibility_node',
        activeCheckpointId: definition.savepointId,
      );

      final resolution = adapter.resolve(campaign);
      expect(resolution, isNotNull, reason: definition.savepointId);
      expect(resolution!.campaign, same(campaign));
      expect(resolution.phase, entry.key);
      expect(resolution.phaseDefinition, same(definition));
      expect(resolution.runtimeContract.phase, entry.key);
    }
  });

  test('M77.36K.8 adapter ignores non-canonical campaign state', () {
    const adapter = SuroyBook1EndgameRuntimeReconstructionAdapter();
    expect(adapter.resolve(null), isNull);
    expect(
      adapter.resolve(
        const SuroyCampaignState(
          campaignId: 'suroy_story',
          currentChapterId: 'chapter_15',
          currentStoryNodeId: 'chapter_15_complete',
        ),
      ),
      isNull,
    );
  });

  test('M77.36K.8 normal Story resolves after projection before binding', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    final projection =
        source.indexOf('projectCampaignForResume(startup.campaign)');
    final adapter = source.indexOf(
      'const SuroyBook1EndgameRuntimeReconstructionAdapter()',
      projection,
    );
    final objectiveBinding = source.indexOf(
      'SuroyBook1StoryObjectiveRegistry().resolve(_campaign)',
      projection,
    );

    expect(projection, greaterThanOrEqualTo(0));
    expect(adapter, greaterThan(projection));
    expect(objectiveBinding, greaterThan(adapter));
  });

  test('M77.36K.8 canonical QA uses the same adapter', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final qaStart = source.indexOf('void _loadCanonicalPhaseQaPreset()');
    final qaEnd = source.indexOf(
      'void _loadChapter16SiquijorQaPreset()',
      qaStart,
    );
    final qaBody = source.substring(qaStart, qaEnd);

    expect(qaStart, greaterThanOrEqualTo(0));
    expect(qaEnd, greaterThan(qaStart));
    expect(
      qaBody.contains(
        'const SuroyBook1EndgameRuntimeReconstructionAdapter()',
      ),
      isTrue,
    );
    expect(qaBody.contains('canonicalRuntimeResolution.phase != phase'), isTrue);
    expect(qaBody.contains('switch (phase)'), isFalse);
  });

  test('M77.36K.8 preserves architecture locks', () {
    final adapter = File(
      'lib/features/suroy/domain/'
      'suroy_book1_endgame_runtime_reconstruction_adapter.dart',
    ).readAsStringSync();
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(adapter.contains('features/dula'), isFalse);
    expect(adapter.contains('SuroyGabaBeingKind.manananggal'), isFalse);
    expect(story.contains('SuroyGabaBeingKind.manananggal'), isFalse);
  });
}

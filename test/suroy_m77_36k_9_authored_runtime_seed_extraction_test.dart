import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../lib/features/suroy/domain/suroy_book1_endgame_authored_runtime_seed.dart';
import '../lib/features/suroy/domain/suroy_book1_endgame_phase.dart';
import '../lib/features/suroy/domain/suroy_book1_endgame_runtime_reconstruction_adapter.dart';
import '../lib/features/suroy/domain/suroy_campaign_state.dart';

void main() {
  test('M77.36K.9 maps only proven Chapter 16 authored runtime seeds', () {
    const catalog = SuroyBook1EndgameAuthoredRuntimeSeedCatalog();
    const expected = <
        SuroyBook1EndgamePhase,
        SuroyBook1EndgameAuthoredRuntimeSeed>{
      SuroyBook1EndgamePhase.ch16DavaoArrival:
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival,
      SuroyBook1EndgamePhase.ch16DavaoHoldGround:
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoHoldGround,
      SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss:
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss,
      SuroyBook1EndgamePhase.ch16BiringanArrival:
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanArrival,
      SuroyBook1EndgamePhase.ch16BiringanHoldGround:
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanHoldGround,
      SuroyBook1EndgamePhase.ch16BiringanManananggalBoss:
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss,
    };

    for (final phase in SuroyBook1EndgamePhase.values) {
      expect(catalog.seedForPhase(phase), expected[phase], reason: phase.name);
    }
  });

  test('M77.36K.9 preserves arrival hold and boss seed semantics', () {
    expect(
      SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival.seededWaveCount,
      0,
    );
    expect(
      SuroyBook1EndgameAuthoredRuntimeSeed.davaoHoldGround.seededWaveCount,
      3,
    );
    expect(
      SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss.bossRevealed,
      isTrue,
    );
    expect(
      SuroyBook1EndgameAuthoredRuntimeSeed.biringanArrival.isDavao,
      isFalse,
    );
    expect(
      SuroyBook1EndgameAuthoredRuntimeSeed
          .biringanManananggalBoss.bossRevealed,
      isTrue,
    );
  });

  test('M77.36K.9 adapter exposes the same neutral selection', () {
    const phaseCatalog = SuroyBook1EndgamePhaseCatalog();
    const seedCatalog = SuroyBook1EndgameAuthoredRuntimeSeedCatalog();
    const adapter = SuroyBook1EndgameRuntimeReconstructionAdapter();

    for (final phase in SuroyBook1EndgamePhase.values) {
      final definition = phaseCatalog.definitionFor(phase);
      final campaign = SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: definition.chapterId,
        currentStoryNodeId: 'compatibility_node',
        activeCheckpointId: definition.savepointId,
      );
      final resolution = adapter.resolve(campaign);
      expect(resolution, isNotNull, reason: phase.name);
      expect(
        resolution!.authoredRuntimeSeed,
        seedCatalog.seedForPhase(phase),
        reason: phase.name,
      );
    }
  });

  test('M77.36K.9 legacy QA delegates to one neutral authored helper', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final wrapperStart = source.indexOf(
      'void _loadEndgameQaPreset(SuroyEndgameQaPreset preset)',
    );
    final helperStart = source.indexOf(
      'void _reconstructAuthoredEndgameRuntime(',
      wrapperStart,
    );
    final canonicalStart = source.indexOf(
      'void _loadCanonicalPhaseQaPreset()',
      helperStart,
    );
    expect(wrapperStart, greaterThanOrEqualTo(0));
    expect(helperStart, greaterThan(wrapperStart));
    expect(canonicalStart, greaterThan(helperStart));

    final wrapper = source.substring(wrapperStart, helperStart);
    final helper = source.substring(helperStart, canonicalStart);
    expect(
      source.contains('_authoredRuntimeSeedForQaPreset('),
      isTrue,
    );
    expect(
      wrapper.contains('_authoredRuntimeSeedForQaPreset(preset)'),
      isTrue,
    );
    expect(wrapper.contains('_reconstructAuthoredEndgameRuntime(seed)'), isTrue);
    expect(helper.contains('SuroyEndgameQaPreset'), isFalse);
    expect(helper.contains('SuroyBook1EndgameDavaoProfile'), isTrue);
    expect(helper.contains('SuroyBook1EndgameBiringanProfile'), isTrue);
    expect(helper.contains('ensureDavaoOpening'), isTrue);
    expect(helper.contains('ensureBiringanOpening'), isTrue);
    expect(helper.contains('SuroyBook1BiringanManananggalProgression().spawn('), isTrue);
    final progression = File('lib/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart').readAsStringSync();
    expect(progression, contains('spawnBook1Boss('));
  });

  test('M77.36K.9 canonical QA consumes adapter-selected authored seed', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final start = source.indexOf('void _loadCanonicalPhaseQaPreset()');
    final end = source.indexOf('void _loadChapter16SiquijorQaPreset()', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final body = source.substring(start, end);
    expect(body.contains('canonicalRuntimeResolution.authoredRuntimeSeed'), isTrue);
    expect(
      body.contains('_reconstructAuthoredEndgameRuntime('),
      isTrue,
    );
    expect(body.contains('canonicalCampaign: _campaign'), isTrue);
  });

  test('M77.36K.9 keeps architecture locks', () {
    final seed = File(
      'lib/features/suroy/domain/'
      'suroy_book1_endgame_authored_runtime_seed.dart',
    ).readAsStringSync();
    final adapter = File(
      'lib/features/suroy/domain/'
      'suroy_book1_endgame_runtime_reconstruction_adapter.dart',
    ).readAsStringSync();
    final story = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final combined = '$seed\n$adapter\n$story';
    expect(combined.contains('features/dula'), isFalse);
    expect(combined.contains('SuroyGabaBeingKind.manananggal'), isFalse);
  });
}

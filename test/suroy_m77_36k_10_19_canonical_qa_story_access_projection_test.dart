import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_resume_projection.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_runtime_reconstruction_adapter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_story_access_registry.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_hex_access.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';

void main() {
  const catalog = SuroyBook1EndgamePhaseCatalog();
  const projection = SuroyBook1EndgameResumeProjection();
  const adapter = SuroyBook1EndgameRuntimeReconstructionAdapter();
  const registry = SuroyBook1StoryAccessRegistry();
  const authoredNodes = <SuroyBook1EndgamePhase, String>{
    SuroyBook1EndgamePhase.ch16DavaoArrival: SuroyBook1EndgameDavaoProfile.storyNodeId,
    SuroyBook1EndgamePhase.ch16DavaoHoldGround: SuroyBook1EndgameDavaoProfile.storyNodeId,
    SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss: SuroyBook1EndgameDavaoProfile.storyNodeId,
    SuroyBook1EndgamePhase.ch16BiringanArrival: SuroyBook1EndgameBiringanProfile.storyNodeId,
    SuroyBook1EndgamePhase.ch16BiringanHoldGround: SuroyBook1EndgameBiringanProfile.storyNodeId,
    SuroyBook1EndgamePhase.ch16BiringanManananggalBoss:
        SuroyBook1EndgameBiringanProfile.storyNodeId,
  };

  for (final entry in authoredNodes.entries) {
    test('${entry.key.name} uses authored court access after QA projection', () {
      final definition = catalog.definitionFor(entry.key);
      final rawQaCampaign = SuroyCampaignState(
        campaignId: 'suroy_story',
        currentChapterId: definition.chapterId,
        currentStoryNodeId: 'qa_canonical_phase',
        activeCheckpointId: definition.savepointId,
        unlockedCourtIds: <String>{definition.mapId},
      );
      // Legacy authoring has its own chapter identity. It must not borrow the
      // canonical Chapter 16 metadata or checkpoint for this parity control.
      final isDavao = definition.mapId == 'davao';
      final legacyAuthoredCampaign = rawQaCampaign.copyWith(
        currentChapterId: isDavao
            ? SuroyBook1EndgameDavaoProfile.chapterId
            : SuroyBook1EndgameBiringanProfile.chapterId,
        currentStoryNodeId: entry.value,
        clearActiveCheckpoint: true,
      );
      expect(legacyAuthoredCampaign.activeCheckpointId, isNull);
      final expectedProfile = registry.resolve(
        mapId: definition.mapId,
        campaign: legacyAuthoredCampaign,
      );
      expect(
        expectedProfile.id,
        'book1.${definition.mapId}.endgame_hold_ground',
      );

      // Canonical checkpoint access must not depend on a legacy chapter ID.
      final rawProfile = registry.resolve(
        mapId: definition.mapId,
        campaign: rawQaCampaign,
      );
      expect(rawProfile.id, expectedProfile.id);
      expect(rawProfile.accessibleHexes, expectedProfile.accessibleHexes);
      expect(rawQaCampaign.currentChapterId, 'chapter_16');

      // A stale legacy identity for another map cannot override the checkpoint.
      final otherMap = isDavao ? 'biringan' : 'davao';
      final wrongMapProfile = registry.resolve(
        mapId: otherMap,
        campaign: rawQaCampaign.copyWith(
          currentChapterId: isDavao
              ? SuroyBook1EndgameBiringanProfile.chapterId
              : SuroyBook1EndgameDavaoProfile.chapterId,
          currentStoryNodeId: isDavao
              ? SuroyBook1EndgameBiringanProfile.storyNodeId
              : SuroyBook1EndgameDavaoProfile.storyNodeId,
        ),
      );
      expect(wrongMapProfile.id, isNot('book1.$otherMap.endgame_hold_ground'));

      final projected = projection.projectCampaignForResume(rawQaCampaign)!;
      final resolution = adapter.resolve(projected)!;
      expect(resolution.phase, entry.key);
      expect(resolution.authoredRuntimeSeed, isNotNull);
      expect(resolution.campaign.activeCheckpointId, definition.savepointId);
      expect(resolution.campaign.currentStoryNodeId, entry.value);
      expect(resolution.campaign.currentChapterId, 'chapter_16');

      final qaProfile = registry.resolve(
        mapId: definition.mapId,
        campaign: resolution.campaign,
      );
      final resumeProfile = registry.resolve(
        mapId: definition.mapId,
        campaign: projection.projectCampaignForResume(resolution.campaign),
      );
      expect(qaProfile.id, expectedProfile.id);
      expect(qaProfile.accessibleHexes, expectedProfile.accessibleHexes);
      expect(qaProfile.forcedRevealHexes, expectedProfile.forcedRevealHexes);
      expect(qaProfile.requiredStoryFlags, expectedProfile.requiredStoryFlags);
      expect(resumeProfile.id, qaProfile.id);
      expect(resumeProfile.accessibleHexes, qaProfile.accessibleHexes);
      for (var hex = 0; hex < 30; hex++) {
        expect(
          qaProfile.canEnter(hex, resolution.campaign.storyFlags),
          isTrue,
          reason: 'Authored court hex $hex must pass the story access gate.',
        );
      }
      expect(qaProfile.canEnter(-1, projected.storyFlags), isFalse);
      expect(qaProfile.canEnter(30, projected.storyFlags), isFalse);
      expect(rawQaCampaign.currentStoryNodeId, 'qa_canonical_phase');
    });
  }

  test('unsupported canonical phases cannot borrow legacy authored access', () {
    for (final phase in SuroyBook1EndgamePhase.values) {
      if (authoredNodes.containsKey(phase)) continue;
      final definition = catalog.definitionFor(phase);
      for (final mapId in const <String>['davao', 'biringan']) {
        final isDavao = mapId == 'davao';
        final campaign = SuroyCampaignState(
          campaignId: 'suroy_story',
          currentChapterId: isDavao
              ? SuroyBook1EndgameDavaoProfile.chapterId
              : SuroyBook1EndgameBiringanProfile.chapterId,
          currentStoryNodeId: isDavao
              ? SuroyBook1EndgameDavaoProfile.storyNodeId
              : SuroyBook1EndgameBiringanProfile.storyNodeId,
          activeCheckpointId: definition.savepointId,
        );
        expect(
          registry.resolve(mapId: mapId, campaign: campaign).id,
          isNot('book1.$mapId.endgame_hold_ground'),
          reason: '${phase.name} has no authored Davao/Biringan seed.',
        );
      }
    }
  });

  test('projection preserves checkpoint, progress and consumed story state', () {
    final definition = catalog.definitionFor(
      SuroyBook1EndgamePhase.ch16DavaoArrival,
    );
    final campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: definition.chapterId,
      currentStoryNodeId: 'qa_canonical_phase',
      activeCheckpointId: definition.savepointId,
      completedStoryNodeIds: const <String>{'completed_node'},
      storyFlags: const <String>{'consumed_one_shot'},
      inventoryItemIds: const <String>{'retained_item'},
      consumedCoinIds: const <String>{'retained_consumed_coin'},
      unlockedCourtIds: const <String>{'siquijor', 'davao'},
    );
    final projected = projection.projectCampaignForResume(campaign)!;
    expect(projected.campaignId, campaign.campaignId);
    expect(projected.activeCheckpointId, campaign.activeCheckpointId);
    expect(projected.completedStoryNodeIds, campaign.completedStoryNodeIds);
    expect(projected.storyFlags, campaign.storyFlags);
    expect(projected.inventoryItemIds, campaign.inventoryItemIds);
    expect(projected.consumedCoinIds, campaign.consumedCoinIds);
    expect(projected.unlockedCourtIds, campaign.unlockedCourtIds);
  });

  test('a campaign without a canonical checkpoint keeps its base access', () {
    const campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_16',
      currentStoryNodeId: 'qa_canonical_phase',
    );
    final projected = projection.projectCampaignForResume(campaign);
    expect(projected, same(campaign));
    expect(projection.projectCampaignForResume(null), isNull);
    final before = registry.resolve(mapId: 'davao', campaign: campaign);
    final after = registry.resolve(mapId: 'davao', campaign: projected);
    expect(after.id, before.id);
    expect(after.accessibleHexes, before.accessibleHexes);
    expect(after.id, isNot('book1.davao.endgame_hold_ground'));
    final unknown = campaign.copyWith(activeCheckpointId: 'unknown.checkpoint');
    expect(
      registry.resolve(mapId: 'davao', campaign: unknown).id,
      before.id,
    );
    final nodeOnly = campaign.copyWith(
      currentStoryNodeId: SuroyBook1EndgameDavaoProfile.storyNodeId,
    );
    expect(
      registry.resolve(mapId: 'davao', campaign: nodeOnly).id,
      isNot('book1.davao.endgame_hold_ground'),
    );
  });

  test('KAPTAN access still requires its existing explicit story flag', () {
    final gated = SuroyBook1HexAccessRegistry.kaptanEndgameProfile(
      mapId: 'siquijor',
      accessibleHexes: const <int>{18},
    );
    expect(gated.canEnter(18, const <String>{}), isFalse);
    expect(
      gated.canEnter(18, const <String>{SuroyBook1StoryGates.kaptanEndgame}),
      isTrue,
    );
    final definition = catalog.definitionFor(
      SuroyBook1EndgamePhase.ch19KaptanTributeCinematic,
    );
    final projected = projection.projectCampaignForResume(SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: definition.chapterId,
      currentStoryNodeId: 'qa_canonical_phase',
      activeCheckpointId: definition.savepointId,
    ))!;
    expect(projected.storyFlags, isEmpty);
    expect(gated.canEnter(18, projected.storyFlags), isFalse);
  });

  test('QA projects before resolution and authored reconstruction', () {
    final screen = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();
    final start = screen.indexOf('void _loadCanonicalPhaseQaPreset()');
    final end = screen.indexOf('void _loadChapter16SiquijorQaPreset()', start);
    expect(start, greaterThanOrEqualTo(0));
    expect(end, greaterThan(start));
    final loader = screen.substring(start, end);
    final seed = loader.indexOf('_campaign = SuroyCampaignState(');
    final project = RegExp(
      r'_campaign\s*=\s*const\s+SuroyBook1EndgameResumeProjection\(\)'
      r'\s*\.projectCampaignForResume\(_campaign\)\s*;',
    ).allMatches(loader).toList();
    expect(project, hasLength(1));
    final resolve = loader.indexOf('SuroyBook1EndgameRuntimeReconstructionAdapter');
    final reconstruct = loader.indexOf('_reconstructAuthoredEndgameRuntime(');
    expect(seed, greaterThanOrEqualTo(0));
    expect(project.single.start, greaterThan(seed));
    expect(resolve, greaterThan(project.single.end));
    expect(reconstruct, greaterThan(resolve));
    expect(loader, contains('canonicalCampaign: _campaign'));
    expect(loader, contains('_applyCanonicalDavaoRuntime('));
    expect(loader, isNot(contains('_loadCanonicalDavaoRuntime(')));
    expect(loader, isNot(contains('_savePlayerParty(')));
    expect(loader, isNot(contains('_saveCanonicalDavaoRuntime(')));
    expect(loader, isNot(contains('_saveCanonicalDavaoPartyAndRuntime(')));
    expect(
      RegExp(r'projectCampaignForResume\(startup\.campaign\)').hasMatch(screen),
      isTrue,
    );
  });
}

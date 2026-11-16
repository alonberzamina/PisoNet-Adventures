import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_chapter16_story_start_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_kaptan_climax_handoff_service.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter16_prelude_progress.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_story_entry.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_story_mode_entry.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_chapter16_start_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const service = SuroyChapter16StoryStartService();
  setUp(() => SharedPreferences.setMockInitialValues(<String, Object>{}));

  test('production start saves the Chapter 16 party without future rewards', () async {
    final campaign = await service.start();
    expect(campaign.currentChapterId, 'chapter_16');
    expect(campaign.activeCheckpointId, 'ch16.siquijor.pre_teleport');
    expect(SuroyChapter16PreludeProgress.read(campaign).beat, 0);
    expect(campaign.freeSuroyUnlocked, isFalse);
    expect(campaign.consumedCoinIds, isEmpty);
    final tray = await const SuroyTrayRepository().load();
    expect(tray.coinQuantities.length, 3);
    expect(tray.quantityFor('being:kapre'), 0);
    expect(tray.quantityFor('story:gold_kaptan'), 0);
    final snapshot = (await const SuroyPlayerPartyRepository()
        .loadForMap('siquijor'))!;
    expect(snapshot.traySignature, tray.signature);
    expect(snapshot.party.activeBeings.length, 4);
    expect(snapshot.party.beings.map((id, b) => MapEntry(id, b.hex)),
      <String, int>{'chapter16_aswang': 5, 'chapter16_duwende': 2,
        'chapter16_tikbalang': 1, 'chapter16_kapre': 8});
  });

  test('starting archives and restores the entire previous Story checkpoint', () async {
    const codec = SuroyPersistenceCodec();
    final before = <String, String>{
      SuroyPersistenceKeys.campaign: codec.encodeCampaign(const SuroyCampaignState(
        campaignId: 'suroy_story', currentChapterId: 'chapter_19',
        currentStoryNodeId: 'chapter_19_kaptan_climax')),
      SuroyTrayRepository.storageKey: '{"prior":"tray"}',
      SuroyBook1KaptanClimaxHandoffService.storageKey: '{"prior":"battle"}',
      const SuroyPlayerPartyRepository().storageKeyForMap('davao'): '{"prior":"hp"}',
      SuroyBook1EndgameEncounterRepository.storageKeyForPhase('old'): '{"prior":"round"}',
    };
    SharedPreferences.setMockInitialValues(<String, Object>{...before,
      'pisonet.dula.sentinel': 'unchanged', 'unrelated.pref': 42});
    await service.start();
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.containsKey(SuroyBook1KaptanClimaxHandoffService.storageKey), isFalse);
    expect(await service.hasArchive, isTrue);
    await service.restorePrevious();
    for (final entry in before.entries) {
      expect(prefs.getString(entry.key), entry.value);
    }
    expect(prefs.getString('pisonet.dula.sentinel'), 'unchanged');
    expect(prefs.getInt('unrelated.pref'), 42);
    // Restore also archives the run it replaces, so the new Story is recoverable.
    expect(await service.hasArchive, isTrue);
    await service.restorePrevious();
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
      ?.activeCheckpointId, 'ch16.siquijor.pre_teleport');
  });

  test('interrupted start restores all prior owners before Continue', () async {
    final campaign = await service.start();
    final prefs = await SharedPreferences.getInstance();
    final before = <String, String>{for (final key in prefs.getKeys()
      .where(SuroyChapter16StoryStartService.ownsKey)) key: prefs.getString(key)!};
    final after = <String, String>{...before,
      SuroyPersistenceKeys.campaign: 'new campaign not committed'};
    await prefs.setString(SuroyChapter16StoryStartService.journalKey,
      jsonEncode(<String, Object>{'version': 1, 'before': before, 'after': after}));
    await prefs.remove(SuroyTrayRepository.storageKey);
    await service.recover();
    for (final entry in before.entries) {
      expect(prefs.getString(entry.key), entry.value);
    }
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
      ?.activeCheckpointId, campaign.activeCheckpointId);
    expect(prefs.containsKey(SuroyChapter16StoryStartService.journalKey), isFalse);
  });

  test('committed start survives interruption before journal cleanup', () async {
    await service.start();
    final prefs = await SharedPreferences.getInstance();
    final after = <String, String>{for (final key in prefs.getKeys()
      .where(SuroyChapter16StoryStartService.ownsKey)) key: prefs.getString(key)!};
    await prefs.setString(SuroyChapter16StoryStartService.journalKey,
      jsonEncode(<String, Object>{'version': 1,
        'before': <String, String>{}, 'after': after}));
    await service.recover();
    for (final entry in after.entries) {
      expect(prefs.getString(entry.key), entry.value);
    }
  });

  test('corrupt start journal blocks without deleting the current save', () async {
    await service.start();
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(SuroyPersistenceKeys.campaign);
    await prefs.setString(SuroyChapter16StoryStartService.journalKey,
        jsonEncode(<String, Object>{'version': 99}));
    await expectLater(service.recover(), throwsStateError);
    expect(prefs.getString(SuroyPersistenceKeys.campaign), raw);
    expect(prefs.containsKey(SuroyChapter16StoryStartService.journalKey), isTrue);
  });

  test('all canonical Chapter 16–19 savepoints Continue through the live Story map', () {
    const phases = SuroyBook1EndgamePhaseCatalog();
    for (final phase in SuroyBook1EndgamePhase.values) {
      final campaign = phases.stampSavepoint(campaign: const SuroyCampaignState(
        campaignId: 'suroy_story', currentChapterId: 'chapter_16',
        currentStoryNodeId: 'reached_story'), phase: phase);
      final decision = const SuroyStoryEntryResolver().resolve(
        SuroyStartupRestore(campaign: campaign, endgameCheckpoint: null,
          checkpointDiscardReason: 'legacy_checkpoint_missing'));
      expect(decision.kind, SuroyStoryEntryKind.currentJourney, reason: phase.name);
      expect(const SuroyChapterRouteRegistry().resolve(campaign).destinationId,
        phases.definitionFor(phase).mapId);
    }
  });

  test('unknown checkpoint still requires recovery', () {
    const campaign = SuroyCampaignState(campaignId: 'suroy_story',
      currentChapterId: 'chapter_16', currentStoryNodeId: 'unknown',
      activeCheckpointId: 'unsupported_checkpoint');
    expect(const SuroyStoryEntryResolver().resolve(const SuroyStartupRestore(
      campaign: campaign, endgameCheckpoint: null)).kind,
      SuroyStoryEntryKind.recovery);
  });

  testWidgets('empty Story slot starts Chapter 16 explicitly and then Continues',
      (tester) async {
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) =>
      FilledButton(onPressed: () => openSuroyStoryMode(context,
        journeyBuilder: (_, map) => Scaffold(body: Text('LIVE STORY $map'))),
        child: const Text('BOOK 1')))));
    await tester.tap(find.text('BOOK 1'));
    await tester.pumpAndSettle();
    expect(find.text('CHAPTERS 16–20'), findsOneWidget);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value, isNull);
    await tester.tap(find.byKey(const Key('ch16_start_story')));
    await tester.pumpAndSettle();
    expect(find.text('LIVE STORY siquijor'), findsOneWidget);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
      ?.currentChapterId, 'chapter_16');
  });

  testWidgets('normal Continue opens and resumes the real Chapter 16 scene',
      (tester) async {
    tester.view.physicalSize = const Size(1280, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await service.start();
    Future<void> open() async {
      await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) =>
        FilledButton(onPressed: () => openSuroyStoryMode(context,
          journeyBuilder: (_, map) => SuroyAdventureHexMapScreen(
            mapId: map, storyFacing: true)), child: const Text('CONTINUE')))));
      await tester.tap(find.text('CONTINUE'));
    }
    Future<void> waitFor(int beat) async {
      for (var i = 0; i < 160; i++) {
        await tester.pump(const Duration(milliseconds: 50));
        if (find.byKey(Key('m77_15_continue_$beat')).evaluate().isNotEmpty) return;
      }
      fail('Normal Story did not reach Chapter 16 beat $beat.');
    }
    await open();
    await waitFor(1);
    final screen = tester.widget<SuroyAdventureHexMapScreen>(
        find.byType(SuroyAdventureHexMapScreen));
    expect(screen.isEphemeralQa, isFalse);
    await tester.tap(find.byKey(const Key('m77_15_continue_1')));
    await waitFor(2);
    final reached = (await const SuroyPersistenceRepository().loadCampaign()).value!;
    expect(SuroyChapter16PreludeProgress.read(reached).beat, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    await open();
    await waitFor(2);
    expect(SuroyChapter16PreludeProgress.read(
      (await const SuroyPersistenceRepository().loadCampaign()).value!).beat, 2);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });

  testWidgets('opening start screen does not replace an existing save', (tester) async {
    final campaign = await service.start();
    final prefs = await SharedPreferences.getInstance();
    final original = prefs.getString(SuroyPersistenceKeys.campaign);
    await tester.pumpWidget(MaterialApp(home: SuroyChapter16StartScreen(
      journeyBuilder: (_, map) => const SizedBox.shrink())));
    await tester.pumpAndSettle();
    expect(prefs.getString(SuroyPersistenceKeys.campaign), original);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value
      ?.activeCheckpointId, campaign.activeCheckpointId);
  });
}

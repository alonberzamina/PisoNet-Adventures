import 'dart:convert';
import 'dart:io';
import 'package:pisonet_adventures/app/pisonet_ui_architecture.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_story_retry_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_chapter16_story_start_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_davao_arrival_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_story_defeat.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_davao_arrival.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter16_story_opening.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';

import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';

const _opening = SuroyChapter16StoryOpening();
const _service = SuroyStoryRetryService();
const _policy = SuroyStoryDefeat();

SuroyPlayerPartyState _lose(SuroyPlayerPartyState party, SuroyPlayerBeingKind kind,
    {bool markStatus = true}) => SuroyPlayerPartyState(
  nextOrdinal: party.nextOrdinal,
  beings: {for (final entry in party.beings.entries)
    entry.key: entry.value.kind == kind ? entry.value.copyWith(hp: 0,
      status: markStatus ? SuroyPlayerBeingStatus.defeated : SuroyPlayerBeingStatus.active)
      : entry.value},
);

Future<SuroyCampaignState> _seed({String run = 'retry_test'}) async {
  final prefs = await SharedPreferences.getInstance();
  await prefs.setString(SuroyTrayRepository.storageKey, jsonEncode(_opening.tray.toJson()));
  final arrival = const SuroyBook1DavaoArrivalFactory().prepare(
    campaign: _opening.campaign(run), party: _opening.party,
    exploration: _opening.exploration, traySignature: _opening.tray.signature,
    objective: SuroyBook1EndgameDavaoProfile.objective,
    consumedOneShotIds: const {},
  );
  await const SuroyBook1DavaoArrivalService().commit(arrival);
  return arrival.campaign;
}

Future<void> _saveLoss(SuroyPlayerBeingKind kind) async {
  final before = (await const SuroyPlayerPartyRepository().loadForMap('davao'))!;
  await const SuroyPlayerPartyRepository().saveForMap(mapId: 'davao',
    traySignature: before.traySignature, party: _lose(before.party, kind));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() => SharedPreferences.setMockInitialValues({}));

  for (final kind in SuroyStoryDefeat.companions) {
    test('${kind.name} alone loses every trio combat phase', () {
      for (final phase in SuroyStoryDefeat.combatPhases) {
        expect(_policy.defeatedCompanion(storyMode: true, phase: phase,
          party: _lose(_opening.party, kind)), kind);
        expect(_policy.defeatedCompanion(storyMode: true, phase: phase,
          party: _lose(_opening.party, kind, markStatus: false)), kind);
        expect(_policy.defeatedCompanion(storyMode: false, phase: phase,
          party: _lose(_opening.party, kind)), isNull);
      }
    });
  }

  test('legacy retry initialization is guarded and separate from normal commits', () {
    final source = File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync();
    final start = source.indexOf('Future<bool> _ensureStoryRetryCheckpoint(');
    final end = source.indexOf('Future<void> _retryStoryEncounter()', start);
    final helper = source.substring(start, end);
    expect(helper, contains('!widget.storyFacing || widget.isEphemeralQa'));
    expect(helper, contains('allowRuntimeInitialization && !_storyDefeated'));
    expect(helper, contains('!_canonicalBiringanRestoreUnavailable'));
    expect(helper, contains('!_canonicalDavaoBossRestoreUnavailable'));
    expect(helper, contains('hasLivingTrio(_playerParty)'));
    expect(helper, contains('_canSaveCanonicalDavaoRuntime && await _saveCanonicalDavaoRuntime()'));
    expect(RegExp('allowRuntimeInitialization: true').allMatches(source), hasLength(1));
    final commitStart = source.indexOf('// M77.36K.10.15: party-authoritative');
    final commitEnd = source.indexOf('// M77.36K.10.15 END:', commitStart);
    expect(source.substring(commitStart, commitEnd), isNot(contains('Navigator')));
  });

  test('Kapre defeat and intentional cinematic removals are exempt', () {
    expect(_policy.defeatedCompanion(storyMode: true,
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      party: _lose(_opening.party, SuroyPlayerBeingKind.kapre)), isNull);
    for (final phase in SuroyBook1EndgamePhase.values.where(
        (p) => !SuroyStoryDefeat.combatPhases.contains(p))) {
      expect(_policy.defeatedCompanion(storyMode: true, phase: phase,
        party: _lose(_opening.party, SuroyPlayerBeingKind.aswang)), isNull);
    }
    expect(_policy.defeatedCompanion(storyMode: true,
      phase: SuroyBook1EndgamePhase.ch19KaptanTributeCinematic,
      party: const SuroyPlayerPartyState()), isNull);
  });

  test('retry restores all encounter owners and preserves the manual archive', () async {
    final campaign = await _seed();
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(SuroyChapter16StoryStartService.latestArchiveKey, 'archive-sentinel');
    await prefs.setInt('unrelated.preference', 42);
    await prefs.setString('pisonet.dula.sentinel', 'untouched');
    final before = <String, String>{for (final key in prefs.getKeys()
      .where(SuroyChapter16StoryStartService.ownsKey)) key: prefs.getString(key)!};
    expect(await _service.ensureCheckpoint(campaign, _opening.tray.signature), isTrue);
    final checkpoint = prefs.getString(_service.storageKey(campaign, _opening.tray.signature));
    await _saveLoss(SuroyPlayerBeingKind.duwende);
    // Reopening a failed encounter must never overwrite the healthy checkpoint.
    expect(await _service.ensureCheckpoint(campaign, _opening.tray.signature), isTrue);
    expect(prefs.getString(_service.storageKey(campaign, _opening.tray.signature)), checkpoint);
    final runtimeKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(
      SuroyBook1EndgamePhase.ch16DavaoArrival.name);
    await prefs.setString(runtimeKey, '{"changed":"enemies, rounds and skills"}');
    await prefs.setString(SuroyTrayRepository.storageKey, '{"changed":"tray"}');
    final obsoleteKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase('obsolete');
    await prefs.setString(obsoleteKey, '{}');
    await _service.retry(campaign, _opening.tray.signature);
    for (final entry in before.entries) {
      expect(prefs.getString(entry.key), entry.value, reason: entry.key);
    }
    expect(prefs.containsKey(obsoleteKey), isFalse);
    expect(prefs.getString(SuroyChapter16StoryStartService.latestArchiveKey), 'archive-sentinel');
    expect(prefs.getInt('unrelated.preference'), 42);
    expect(prefs.getString('pisonet.dula.sentinel'), 'untouched');
    expect(prefs.containsKey(SuroyChapter16StoryStartService.journalKey), isFalse);
    await _saveLoss(SuroyPlayerBeingKind.tikbalang);
    await _service.retry(campaign, _opening.tray.signature);
    expect(_policy.hasLivingTrio((await const SuroyPlayerPartyRepository()
      .loadForMap('davao'))!.party), isTrue);
  });

  test('missing, invalid and other-playthrough checkpoints never reset a save', () async {
    final campaign = await _seed();
    await _saveLoss(SuroyPlayerBeingKind.aswang);
    expect(await _service.ensureCheckpoint(campaign, _opening.tray.signature), isFalse);
    await expectLater(_service.retry(campaign, _opening.tray.signature), throwsStateError);
    final prefs = await SharedPreferences.getInstance();
    final damaged = prefs.getString(const SuroyPlayerPartyRepository().storageKeyForMap('davao'));
    await prefs.setString(_service.storageKey(campaign, _opening.tray.signature),
      jsonEncode({'unrelated.preference': 'must not be restored'}));
    await expectLater(_service.retry(campaign, _opening.tray.signature), throwsStateError);
    expect(prefs.getString(const SuroyPlayerPartyRepository().storageKeyForMap('davao')), damaged);
    final anotherRun = await _seed(run: 'different_run');
    expect(_service.storageKey(anotherRun, _opening.tray.signature),
      isNot(_service.storageKey(campaign, _opening.tray.signature)));
    await expectLater(_service.retry(anotherRun, _opening.tray.signature), throwsStateError);
  });

  testWidgets('lethal enemy turn saves defeat without spending a hold step', (tester) async {
    tester.view.physicalSize = const Size(1280, 720);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final campaign = await _seed();
    final snapshot = (await const SuroyPlayerPartyRepository().loadForMap('davao'))!;
    final party = SuroyPlayerPartyState(nextOrdinal: snapshot.party.nextOrdinal,
      beings: {for (final e in snapshot.party.beings.entries)
        e.key: e.value.kind == SuroyPlayerBeingKind.aswang ? e.value.copyWith(hp: 1) : e.value});
    await const SuroyPlayerPartyRepository().saveForMap(mapId: 'davao',
      traySignature: snapshot.traySignature, party: party);
    const repository = SuroyBook1EndgameRuntimeStateRepository();
    final r = (await repository.loadForPhase(SuroyBook1EndgamePhase.ch16DavaoArrival.name))!;
    const enemy = SuroyPveEnemy(runtimeId: 'retry_enemy', waveId: 'retry_wave',
      being: SuroyGabaBeingKind.aswang, modifiers: {}, hex: 13, hp: 1000, maxHp: 1000);
    expect(await repository.saveRuntime(canonicalPhaseId: r.canonicalPhaseId,
      mapId: r.mapId, traySignature: r.traySignature,
      objective: r.objective, pressure: r.pressure,
      pveRuntime: const SuroyPveRuntimeState(enemies: {'retry_enemy': enemy},
        waves: {'retry_wave': SuroyPveWaveState(waveId: 'retry_wave', sequence: 1,
          enemyIds: {'retry_enemy'})}),
      combatTurn: r.combatTurn, pveStatus: r.pveStatus,
      book1BossSkill: r.book1BossSkill, aswangSkill: r.aswangSkill,
      tikbalangSkill: r.tikbalangSkill, kapreSkill: r.kapreSkill,
      playerManananggalSkill: r.playerManananggalSkill, sirenaSkill: r.sirenaSkill,
      duwendeSkill: r.duwendeSkill, endgameActionsRemaining: r.endgameActionsRemaining,
      consumedOneShotIds: r.consumedOneShotIds), isTrue);
    await tester.pumpWidget(const MaterialApp(home: SuroyAdventureHexMapScreen(
      mapId: 'davao', storyFacing: true)));
    for (var i = 0; i < 120 && find.byType(SuroyPixelCombatHud).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    final hud = tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
    expect(hud.onPass, isNotNull);
    hud.onPass!();
    for (var i = 0; i < 120; i++) {
      await tester.pump(const Duration(milliseconds: 50));
      final button = find.byKey(const Key('suroy_story_retry'));
      if (button.evaluate().isNotEmpty && tester.widget<PisonetOrnateButton>(button).onPressed != null) break;
    }
    expect(find.byKey(const Key('suroy_story_defeat')), findsOneWidget);
    expect(_policy.defeatedCompanion(storyMode: true,
      phase: SuroyBook1EndgamePhase.ch16DavaoArrival,
      party: (await const SuroyPlayerPartyRepository().loadForMap('davao'))!.party),
      SuroyPlayerBeingKind.aswang);
    final failed = (await repository.loadForPhase(r.canonicalPhaseId))!;
    expect(failed.objective!.heldRounds, r.objective!.heldRounds);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value?.activeCheckpointId,
      campaign.activeCheckpointId);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
    await _service.retry(campaign, snapshot.traySignature);
    expect((await const SuroyPlayerPartyRepository().loadForMap('davao'))!.party.beings.values
      .singleWhere((b) => b.kind == SuroyPlayerBeingKind.aswang).hp, 1);
  });

  testWidgets('normal Story reopen shows defeat and Retry restores the party', (tester) async {
    tester.view.physicalSize = const Size(1200, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    final campaign = await _seed();
    await _service.ensureCheckpoint(campaign, _opening.tray.signature);
    await _saveLoss(SuroyPlayerBeingKind.aswang);
    await tester.pumpWidget(const MaterialApp(home: SuroyAdventureHexMapScreen(
      mapId: 'davao', storyFacing: true)));
    for (var i = 0; i < 100 && find.byKey(const Key('suroy_story_defeat')).evaluate().isEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('suroy_story_defeat')), findsOneWidget);
    expect(find.textContaining('Aswang was defeated.'), findsOneWidget);
    expect(find.byType(SuroyPixelCourt), findsOneWidget);
    final blocker = find.byKey(const Key('suroy_defeat_battlefield_blocker'));
    expect(tester.widget<AbsorbPointer>(blocker).absorbing, isTrue);
    expect(tester.widget<TickerMode>(find.byKey(
      const Key('suroy_defeat_paused'))).enabled, isFalse);
    final barrier = tester.widget<ModalBarrier>(find.byKey(
      const Key('suroy_story_defeat_scrim')));
    expect(barrier.dismissible, isFalse);
    final hud = tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
    expect(hud.onPass, isNull);
    final court = tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    final survivor = court.beings.firstWhere((b) => b.ownerId == 'player_a');
    expect(court.controls.canMoveBeing!(survivor.instanceId), isFalse);
    await tester.pump(const Duration(seconds: 2));
    expect(find.byKey(const Key('suroy_story_defeat')), findsOneWidget);

    expect((await const SuroyPersistenceRepository().loadCampaign()).value?.activeCheckpointId,
      campaign.activeCheckpointId);
    await tester.tap(find.byKey(const Key('suroy_story_retry')));
    for (var i = 0; i < 100 && find.byKey(const Key('suroy_story_defeat')).evaluate().isNotEmpty; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(find.byKey(const Key('suroy_story_defeat')), findsNothing);
    expect(_policy.hasLivingTrio((await const SuroyPlayerPartyRepository().loadForMap('davao'))!.party), isTrue);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value?.activeCheckpointId,
      campaign.activeCheckpointId);
    await tester.pumpWidget(const SizedBox.shrink());
    await tester.pump(const Duration(seconds: 3));
    expect(tester.takeException(), isNull);
  });
}

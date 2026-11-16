import 'dart:convert';
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_davao_arrival.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter16_prelude_progress.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

const _phase = SuroyBook1EndgamePhase.ch16DavaoArrival;
const _tray = SuroyTraySnapshot(coinQuantities: <String,int>{
  'being:aswang': 1, 'being:duwende': 1, 'being:tikbalang': 1, 'being:kapre': 1,
});
class _CheckpointWrites extends SuroyPersistenceRepository {
  bool failArrival = false;
  int attempts = 0;
  int commits = 0;
  final prerequisites = <bool>[];
  @override
  Future<void> saveCampaign(SuroyCampaignState campaign) async {
    if (campaign.activeCheckpointId == 'ch16.davao.arrival') {
      attempts++;
      final party = await const SuroyPlayerPartyRepository().loadForMap('davao');
      final runtime = await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name);
      prerequisites.add(party != null && runtime != null &&
        runtime.consumedOneShotIds.contains(SuroyBook1DavaoArrivalFactory.oneShotId));
      if (failArrival) throw StateError('Injected checkpoint failure');
      await super.saveCampaign(campaign);
      commits++;
      return;
    }
    await super.saveCampaign(campaign);
  }
}
class _NoQaPartyStorage extends SuroyPlayerPartyRepository {
  @override
  Future<SuroyPlayerPartySnapshot?> loadForMap(String mapId) async => throw StateError('QA read player party storage.');
  @override
  Future<bool> saveForMap({required String mapId, required String traySignature,
    required SuroyPlayerPartyState party}) async => throw StateError('QA wrote player party storage.');
}
Future<SuroyPlayerPartyState> _seed({bool corrupt = false, bool missingParty = false}) async {
  final fresh = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(const SuroyPlayerPartyState());
  final party = SuroyPlayerPartyState(nextOrdinal: fresh.nextOrdinal, beings: <String,SuroyPlayerBeing>{
    for (final entry in fresh.beings.entries)
      entry.key: entry.value.copyWith(hp: entry.value.hp - 5),
  });
  var campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(campaignId: 'suroy_story', currentChapterId: 'chapter_16',
      currentStoryNodeId: 'stale.compatibility.node', storyFlags: <String>{'earlier.cinematic'}),
    phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport);
  campaign = const SuroyChapter16PreludeProgress(beat: 16).stamp(campaign);
  if (corrupt) campaign = campaign.copyWith(storyFlags: <String>{'ch16.siquijor.prelude.v1.99.0'});
  SharedPreferences.setMockInitialValues(<String,Object>{
    SuroyPersistenceKeys.campaign: const SuroyPersistenceCodec().encodeCampaign(campaign),
    SuroyTrayRepository.storageKey: jsonEncode(_tray.toJson()),
    if (!missingParty) '${SuroyPlayerPartyRepository.storagePrefix}siquijor': jsonEncode(
      SuroyPlayerPartySnapshot(mapId: 'siquijor', traySignature: _tray.signature, party: party).toJson()),
  });
  return party;
}
void _size(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280,720);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}
Future<void> _open(WidgetTester tester, _CheckpointWrites writes) async {
  final campaign = (await const SuroyPersistenceRepository().loadCampaign()).value!;
  final route = const SuroyChapterRouteRegistry().resolve(campaign);
  await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
    mapId: route.destinationId, storyFacing: true, campaignRepository: writes)));
}
Future<void> _wait(WidgetTester tester, bool Function() ready) async {
  for (var i = 0; i < 120; i++) {
    await tester.pump(const Duration(milliseconds: 50));
    if (ready()) { expect(tester.takeException(), isNull); return; }
  }
  fail('Timed out waiting for the existing Court or departure retry.');
}
Future<void> _close(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
  expect(tester.takeException(), isNull);
}
SuroyPixelCourt _court(WidgetTester tester) => tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
SuroyPixelCombatHud _hud(WidgetTester tester) => tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
void main() {
  testWidgets('ephemeral Siquijor handoff uses the existing Davao Court and cannot save the player', (tester) async {
    _size(tester);
    SharedPreferences.setMockInitialValues(<String,Object>{'sentinel': 'unchanged'});
    final party = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(const SuroyPlayerPartyState());
    final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: const SuroyCampaignState(campaignId: 'suroy_story', currentChapterId: 'chapter_16',
        currentStoryNodeId: 'chapter16_siquijor_leviathan'),
      phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport);
    final arrival = const SuroyBook1DavaoArrivalFactory().prepare(
      campaign: campaign, party: party, exploration: const SuroyBook1ExplorationState(),
      traySignature: 'qa.chapter16.ephemeral', objective: SuroyBook1EndgameDavaoProfile.objective,
      consumedOneShotIds: const <String>{});
    await tester.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
      mapId: 'davao', storyFacing: true, qaPreset: SuroyEndgameQaPreset.canonicalPhase,
      qaCanonicalPhase: _phase, davaoArrival: arrival, partyRepository: _NoQaPartyStorage())));
    await _wait(tester, () => find.byType(SuroyPixelCombatHud).evaluate().isNotEmpty);
    final actor = party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.tikbalang);
    expect(await _court(tester).controls.onMoveRequested!(actor.runtimeId, 18), isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    _hud(tester).onPass!();
    await _wait(tester, () => _hud(tester).round == 2);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getKeys(), <String>{'sentinel'});
    expect(prefs.getString('sentinel'), 'unchanged');
    await _close(tester);
  });

  testWidgets('completed Siquijor scene enters Davao, moves, resumes without replay or rewriting', (tester) async {
    _size(tester);
    final source = await _seed();
    final prefs = await SharedPreferences.getInstance();
    final sourceKey = '${SuroyPlayerPartyRepository.storagePrefix}siquijor';
    final sourceBytes = prefs.getString(sourceKey);
    final writes = _CheckpointWrites();
    await _open(tester, writes);
    await _wait(tester, () => find.byType(SuroyPixelCombatHud).evaluate().isNotEmpty);
    await tester.pump(const Duration(seconds: 1));
    expect(writes.commits, 1);
    expect(writes.prerequisites, <bool>[true]);
    expect(_hud(tester).objectiveTitle, 'Hold the Ground');
    expect(_hud(tester).trayCoins.any((coin) => coin.coinKey == 'being:kapre'),
        isFalse);
    // The legacy tray and saved party remain authoritative for Continue.
    expect((await const SuroyTrayRepository().load()).quantityFor('being:kapre'), 1);
    final arrived = (await const SuroyPlayerPartyRepository().loadForMap('davao'))!.party;
    for (final entry in source.beings.entries) {
      final actual = arrived.beings[entry.key]!;
      expect(actual.runtimeId, entry.value.runtimeId);
      expect(actual.hp, entry.value.hp);
      expect(actual.status, entry.value.status);
    }
    expect(prefs.getString(sourceKey), sourceBytes);
    final actor = arrived.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.tikbalang);
    expect(await _court(tester).controls.onMoveRequested!(actor.runtimeId, 18), isTrue);
    await tester.pump(const Duration(milliseconds: 200));
    expect((await const SuroyPlayerPartyRepository().loadForMap('davao'))!.party.beings[actor.runtimeId]!.hex, 18);
    final encounterKey = SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_phase.name);
    final partyKey = '${SuroyPlayerPartyRepository.storagePrefix}davao';
    final encounterBytes = prefs.getString(encounterKey);
    final partyBytes = prefs.getString(partyKey);
    await _close(tester);
    await _open(tester, writes);
    await _wait(tester, () => find.byType(SuroyPixelCombatHud).evaluate().isNotEmpty);
    await tester.pump(const Duration(milliseconds: 200));
    expect(prefs.getString(encounterKey), encounterBytes);
    expect(prefs.getString(partyKey), partyBytes);
    expect(writes.commits, 1);
    expect(find.byKey(const Key('m77_17_cinematic_continue')), findsNothing);
    expect(_hud(tester).feedbackMessage ?? '', isNot(contains('far from Siquijor')));
    final runtime = (await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name))!;
    expect(runtime.consumedOneShotIds, contains(SuroyBook1DavaoArrivalFactory.oneShotId));
    final evidenceDir = Platform.environment['SUROY_K1029_EVIDENCE_DIR'];
    if (evidenceDir != null && evidenceDir.isNotEmpty) {
      File('$evidenceDir${Platform.pathSeparator}K29_SIQUIJOR_DAVAO_CONNECTION.json').writeAsStringSync(
        const JsonEncoder.withIndent('  ').convert(<String,Object?>{
          'checkpoint': (await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,
          'destinationCommits': writes.commits, 'partyPreserved': true,
          'liveMovePassed': true, 'screenReconstructionPassed': true,
          'reopenDidNotRewrite': true, 'physicalProcessDeathTested': false,
          'consumedOneShotIds': runtime.consumedOneShotIds.toList(),
        }));
    }
    await _close(tester);
  }, timeout: const Timeout(Duration(minutes: 2)));

  testWidgets('failed destination checkpoint retries from completed scene without replay', (tester) async {
    _size(tester); await _seed();
    final writes = _CheckpointWrites()..failArrival = true;
    await _open(tester, writes);
    await _wait(tester, () => find.byKey(const Key('k29_departure_retry')).evaluate().isNotEmpty);
    final checkpoint = (await const SuroyPersistenceRepository().loadCampaign()).value!;
    expect(checkpoint.activeCheckpointId, 'ch16.siquijor.pre_teleport');
    expect(SuroyChapter16PreludeProgress.read(checkpoint).beat, 16);
    expect(writes.commits, 0); expect(writes.attempts, 1);
    writes.failArrival = false;
    await tester.tap(find.byKey(const Key('k29_departure_retry')));
    await _wait(tester, () => find.byType(SuroyPixelCombatHud).evaluate().isNotEmpty);
    expect(writes.commits, 1); expect(writes.attempts, 2);
    expect(writes.prerequisites, <bool>[true,true]);
    await _close(tester);
  });

  for (final corrupt in <bool>[false,true]) {
    testWidgets('unavailable prelude blocks without rewriting saves: corrupt=$corrupt', (tester) async {
      _size(tester); await _seed(corrupt: corrupt, missingParty: !corrupt);
      final prefs = await SharedPreferences.getInstance();
      final before = <String,Object?>{for (final key in prefs.getKeys()) key: prefs.get(key)};
      final writes = _CheckpointWrites();
      await _open(tester, writes);
      await _wait(tester, () => find.text('The saved Chapter 16 scene is unavailable. Progress was not reset.').evaluate().isNotEmpty);
      expect(writes.attempts, 0);
      expect(<String,Object?>{for (final key in prefs.getKeys()) key: prefs.get(key)}, before);
      expect(find.byType(SuroyPixelCombatHud), findsNothing);
      await _close(tester);
    });
  }
}

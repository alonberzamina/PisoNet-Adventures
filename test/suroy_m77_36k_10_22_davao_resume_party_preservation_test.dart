import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_exploration_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_story_objective_runtime_controller.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_kapre_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_manananggal_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_turn_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_sirena_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

const _tray = SuroyTraySnapshot(coinQuantities: <String, int>{
  'being:aswang': 1,
  'being:duwende': 1,
  'being:kapre': 1,
  'being:tikbalang': 1,
});
const _savedParty = SuroyPlayerPartyState(
  beings: <String, SuroyPlayerBeing>{
    'saved_aswang': SuroyPlayerBeing(
      runtimeId: 'saved_aswang', kind: SuroyPlayerBeingKind.aswang,
      hex: 13, maxHp: 50, hp: 23, attackDamage: 36, attackRange: 1,
    ),
    'saved_tikbalang': SuroyPlayerBeing(
      runtimeId: 'saved_tikbalang', kind: SuroyPlayerBeingKind.tikbalang,
      hex: 18, maxHp: 60, hp: 42, attackDamage: 28, attackRange: 1,
    ),
    'saved_kapre': SuroyPlayerBeing(
      runtimeId: 'saved_kapre', kind: SuroyPlayerBeingKind.kapre,
      hex: 15, maxHp: 80, hp: 70, attackDamage: 32, attackRange: 1,
    ),
    'saved_duwende': SuroyPlayerBeing(
      runtimeId: 'saved_duwende', kind: SuroyPlayerBeingKind.duwende,
      hex: 17, maxHp: 30, hp: 0, attackDamage: 10, attackRange: 1,
      status: SuroyPlayerBeingStatus.defeated,
    ),
  },
  nextOrdinal: 9,
);

class _TrackedPartyRepository extends SuroyPlayerPartyRepository {
  int loads = 0;
  int saves = 0;

  @override
  Future<SuroyPlayerPartySnapshot?> loadForMap(String mapId) {
    loads++;
    return super.loadForMap(mapId);
  }

  @override
  Future<bool> saveForMap({
    required String mapId,
    required String traySignature,
    required SuroyPlayerPartyState party,
  }) {
    saves++;
    return super.saveForMap(
      mapId: mapId, traySignature: traySignature, party: party,
    );
  }
}

Future<void> _seed({
  SuroyBook1EndgamePhase phase = SuroyBook1EndgamePhase.ch16DavaoArrival,
  String runtimeCase = 'missing',
  SuroyPlayerPartyState party = _savedParty,
  String partyCase = 'valid',
}) async {
  final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
    campaign: const SuroyCampaignState(
      campaignId: 'suroy_story', currentChapterId: 'chapter_16',
      currentStoryNodeId: 'stale_projection_input',
    ),
    phase: phase,
  );
  final values = <String, Object>{
    SuroyPersistenceKeys.campaign:
        const SuroyPersistenceCodec().encodeCampaign(campaign),
    SuroyTrayRepository.storageKey: jsonEncode(_tray.toJson()),
    SuroyBook1ExplorationState.persistenceNamespace:
        const SuroyExplorationCodec().encode(SuroyBook1ExplorationState(
      maps: <String, SuroyMapExplorationState>{
        'davao': SuroyMapExplorationState(
          mapId: 'davao', currentHex: 15,
          discoveredHexes: Set<int>.from(List<int>.generate(30, (i) => i)),
        ),
      },
    )),
    if (partyCase != 'missing')
      '${SuroyPlayerPartyRepository.storagePrefix}davao':
          jsonEncode(SuroyPlayerPartySnapshot(
        mapId: partyCase == 'wrong_map' ? 'biringan' : 'davao',
        traySignature: partyCase == 'wrong_tray' ? 'another-tray' : _tray.signature,
        party: party,
      ).toJson()),
    if (runtimeCase == 'corrupt')
      SuroyBook1EndgameEncounterRepository.storageKeyForPhase(phase.name):
          'malformed-runtime-json',
  };
  SharedPreferences.setMockInitialValues(values);
  if (runtimeCase != 'valid') return;
  final saved = await const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
    canonicalPhaseId: phase.name, mapId: 'davao', traySignature: _tray.signature,
    objective: const SuroyStoryObjectiveRuntimeController()
        .begin(SuroyBook1EndgameDavaoProfile.objective)
        .copyWith(heldRounds: 1, round: 2),
    pressure: const SuroyObjectivePressureState(
      emittedWaveIds: <String>{'book1.endgame.davao.wave.1'},
    ),
    pveRuntime: const SuroyPveRuntimeState(),
    combatTurn: const SuroyPveTurnState(round: 4),
    pveStatus: const SuroyPveStatusState(),
    book1BossSkill: const SuroyBook1BossSkillState(),
    aswangSkill: const SuroyAswangSkillState(),
    tikbalangSkill: const SuroyTikbalangSkillState(),
    kapreSkill: const SuroyKapreSkillState(),
    playerManananggalSkill: const SuroyManananggalSkillState(),
    sirenaSkill: const SuroySirenaSkillState(),
    endgameActionsRemaining: 2,
    consumedOneShotIds: <String>{'ch16.teleport.siquijor_to_davao'},
  );
  expect(saved, isTrue);
}

void _sizeCourt(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280, 720);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

Future<void> _openCourt(WidgetTester tester, _TrackedPartyRepository repository,
    {bool qa = false, bool expectDefeat = false}) async {
  await tester.pumpWidget(MaterialApp(
    home: SuroyAdventureHexMapScreen(
      mapId: 'davao', storyFacing: true, partyRepository: repository,
      qaPreset: qa ? SuroyEndgameQaPreset.canonicalPhase : null,
      qaCanonicalPhase: qa ? SuroyBook1EndgamePhase.ch16DavaoArrival : null,
    ),
  ));
  for (var attempt = 0;
      attempt < 30 && (expectDefeat
          ? find.byKey(const Key('suroy_story_defeat')).evaluate().isEmpty
          : find.byType(SuroyPixelCourt).evaluate().isEmpty);
      attempt++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
  if (expectDefeat) {
    expect(find.byKey(const Key('suroy_story_defeat')), findsOneWidget);
    expect(find.byType(SuroyPixelCourt), findsOneWidget);
    expect(tester.widget<AbsorbPointer>(find.byKey(
      const Key('suroy_defeat_battlefield_blocker'))).absorbing, isTrue);
    expect(_hud(tester).onPass, isNull);
  } else {
    expect(find.byType(SuroyPixelCourt), findsOneWidget);
  }
  await tester.pump(const Duration(milliseconds: 200));
  expect(tester.takeException(), isNull);
}

SuroyPixelCourt _court(WidgetTester tester) =>
    tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
SuroyPixelCombatHud _hud(WidgetTester tester) =>
    tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));

Future<void> _closeCourt(WidgetTester tester) async {
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final phase in <SuroyBook1EndgamePhase>[
    SuroyBook1EndgamePhase.ch16DavaoArrival,
    SuroyBook1EndgamePhase.ch16DavaoHoldGround,
  ]) {
    for (final runtimeCase in <String>['missing', 'corrupt', 'valid']) {
      testWidgets('K22 ${phase.name} preserves reached party with $runtimeCase encounter',
          (tester) async {
        _sizeCourt(tester);
        await _seed(phase: phase, runtimeCase: runtimeCase);
        final preferences = await SharedPreferences.getInstance();
        final key = '${SuroyPlayerPartyRepository.storagePrefix}davao';
        final before = preferences.getString(key);
        final repository = _TrackedPartyRepository();
        await _openCourt(tester, repository, expectDefeat: true);
        expect(find.textContaining('Duwende was defeated.'), findsOneWidget);
        expect(find.byKey(const Key('suroy_story_retry')), findsOneWidget);
        final saved = (await repository.loadForMap('davao'))!;
        expect(saved.party.beings['saved_aswang']!.hex, 13);
        expect(saved.party.beings['saved_aswang']!.hp, 23);
        expect(saved.party.beings['saved_tikbalang']!.hex, 18);
        expect(saved.party.beings['saved_tikbalang']!.hp, 42);
        expect(saved.party.beings['saved_duwende']!.hp, 0);
        expect(saved.party.beings['saved_duwende']!.isActive, isFalse);
        expect(repository.loads, 2);
        expect(repository.saves, 0);
        expect(preferences.getString(key), before);
        await _closeCourt(tester);
      });
    }
  }

  for (final partyCase in <String>['missing', 'wrong_map', 'wrong_tray']) {
    testWidgets('K22 $partyCase party retains the existing fresh Davao formation',
        (tester) async {
      _sizeCourt(tester);
      await _seed(partyCase: partyCase);
      final repository = _TrackedPartyRepository();
      await _openCourt(tester, repository);
      final allies = _court(tester).beings.where((b) => b.ownerId == 'player_a');
      expect(allies, hasLength(4));
      expect(allies.singleWhere((b) => b.beingId == 'aswang').hex, 14);
      expect(allies.singleWhere((b) => b.beingId == 'tikbalang').hex, 20);
      expect(allies.singleWhere((b) => b.beingId == 'kapre').hex, 15);
      expect(allies.singleWhere((b) => b.beingId == 'duwende').hex, 17);
      expect(allies.any((b) => b.instanceId.startsWith('saved_')), isFalse);
      expect(repository.saves, greaterThan(0));
      await _closeCourt(tester);
    });
  }

  testWidgets('K22 a valid empty saved party is not remanifested on Continue',
      (tester) async {
    _sizeCourt(tester);
    await _seed(party: const SuroyPlayerPartyState(nextOrdinal: 12));
    final repository = _TrackedPartyRepository();
    await _openCourt(tester, repository);
    expect(_court(tester).beings, isEmpty);
    expect(repository.saves, 0);
    final saved = await const SuroyPlayerPartyRepository().loadForMap('davao');
    expect(saved!.party.nextOrdinal, 12);
    expect(saved.party.beings, isEmpty);
    await _closeCourt(tester);
  });

  testWidgets('K22 completed normal Story movement survives screen disposal and reload',
      (tester) async {
    _sizeCourt(tester);
    final living = SuroyPlayerPartyState(nextOrdinal: _savedParty.nextOrdinal,
      beings: {..._savedParty.beings, 'saved_duwende':
        _savedParty.beings['saved_duwende']!.copyWith(hp: 30,
          status: SuroyPlayerBeingStatus.active)});
    await _seed(runtimeCase: 'valid', party: living);
    await _openCourt(tester, _TrackedPartyRepository());
    final occupied = _court(tester).beings.map((b) => b.hex).toSet();
    final destination = SuroyCourt3x10Foundation.adjacentHexes(13)
        .firstWhere((hex) => !occupied.contains(hex));
    expect(await _court(tester).controls.onMoveRequested!(
      'saved_aswang', destination,
    ), isTrue);
    await tester.pump();
    expect(_hud(tester).actionsRemaining, 1);
    final persisted = await const SuroyPlayerPartyRepository().loadForMap('davao');
    expect(persisted!.party.beings['saved_aswang']!.hex, destination);
    expect(persisted.party.nextOrdinal, 9);
    final captured = await const SuroyBook1EndgameRuntimeStateRepository()
        .loadForPhase(SuroyBook1EndgamePhase.ch16DavaoArrival.name);
    expect(captured!.endgameActionsRemaining, 1);
    expect(captured.consumedOneShotIds, contains('ch16.teleport.siquijor_to_davao'));
    await _closeCourt(tester);
    final repository = _TrackedPartyRepository();
    await _openCourt(tester, repository);
    final restored = _court(tester).beings.singleWhere((b) => b.instanceId == 'saved_aswang');
    expect(restored.hex, destination);
    expect(restored.hp, 23);
    expect(_hud(tester).round, 4);
    expect(_hud(tester).actionsRemaining, 1);
    expect(_court(tester).defeatedAlliedInstanceIds, isNot(contains('saved_duwende')));
    expect(_court(tester).beings.singleWhere((b) => b.instanceId == 'saved_duwende').hp, 30);
    expect(repository.saves, 0);
    await _closeCourt(tester);
  });

  testWidgets('K22 canonical QA keeps its fresh party and does not access player party saves',
      (tester) async {
    _sizeCourt(tester);
    await _seed(runtimeCase: 'valid');
    final preferences = await SharedPreferences.getInstance();
    final key = '${SuroyPlayerPartyRepository.storagePrefix}davao';
    final before = preferences.getString(key);
    final repository = _TrackedPartyRepository();
    await _openCourt(tester, repository, qa: true);
    final allies = _court(tester).beings.where((b) => b.ownerId == 'player_a');
    expect(allies, hasLength(4));
    expect(allies.singleWhere((b) => b.beingId == 'aswang').hex, 14);
    expect(allies.singleWhere((b) => b.beingId == 'duwende').hp, 105);
    expect(repository.loads, 0);
    expect(repository.saves, 0);
    expect(preferences.getString(key), before);
    expect(_hud(tester).actionsRemaining, 5);
    await _closeCourt(tester);
  });
}

import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_encounter_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_repository.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_siquijor_return_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_siquijor_return.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter_route.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_exploration_state.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/data/suroy_tray_repository.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';

const _phase = SuroyBook1EndgamePhase.ch17SiquijorHoldGround;
const _tray = SuroyTraySnapshot(coinQuantities: {'being:aswang':1,'being:tikbalang':1,'being:duwende':1,'being:kapre':1});
SuroyPixelCourt _court(WidgetTester t) => t.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
SuroyPixelCombatHud _hud(WidgetTester t) => t.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
Future<void> _tick(WidgetTester t, [int frames = 20]) async {
  for (var i=0;i<frames;i++) { await t.pump(const Duration(milliseconds:50)); }
}
void _size(WidgetTester t) {
  t.view.devicePixelRatio=1; t.view.physicalSize=const Size(1280,720);
  addTearDown(t.view.resetDevicePixelRatio);addTearDown(t.view.resetPhysicalSize);
}
Future<void> _close(WidgetTester t) async {
  await t.pumpWidget(const SizedBox.shrink());await _tick(t);
  expect(t.takeException(),isNull);
}
Future<SuroyBook1EndgameDecodedRuntimeState> _saved() async =>
    (await const SuroyBook1EndgameRuntimeStateRepository().loadForPhase(_phase.name))!;
Future<SuroyBook1SiquijorReturn> _seed() async {
  SharedPreferences.setMockInitialValues({SuroyTrayRepository.storageKey: jsonEncode(_tray.toJson())});
  final fresh=const SuroyBook1EndgameAuthoredParty().ensureBiringanOpening(const SuroyPlayerPartyState());
  final party=SuroyPlayerPartyState(nextOrdinal:45, beings:{
    for(final e in fresh.beings.entries) e.key:e.value.copyWith(hp:e.value.hp-5),
  });
  final source=const SuroyBook1SiquijorReturnFactory().buildReturn(
    campaign:const SuroyCampaignState(campaignId:'suroy_story',currentChapterId:'chapter_16',
      currentStoryNodeId:'book1_endgame_biringan_hold'),
    party:party,exploration:const SuroyBook1ExplorationState(),traySignature:_tray.signature,
    consumedOneShotIds:{'ch16.teleport.davao_to_biringan'});
  await const SuroyBook1SiquijorReturnService().commit(source);
  return source;
}
Future<void> _open(WidgetTester t,{SuroyPersistenceRepository? repository}) async {
  final campaign=(await const SuroyPersistenceRepository().loadCampaign()).value;
  final route=const SuroyChapterRouteRegistry().resolve(campaign);
  expect(route.destinationId,'siquijor');
  await t.pumpWidget(MaterialApp(home:SuroyAdventureHexMapScreen(mapId:route.destinationId,
    storyFacing:true,objectiveSeed:3,campaignRepository:repository??const SuroyPersistenceRepository())));
  await _tick(t,50);expect(find.byType(SuroyPixelCourt),findsOneWidget);expect(t.takeException(),isNull);
}
class _FailDestination extends SuroyPersistenceRepository {
  bool fail=true;
  @override Future<void> saveCampaign(SuroyCampaignState campaign) async {
    if(fail && campaign.activeCheckpointId=='ch17.siquijor.hold_ground') throw StateError('disk');
    await super.saveCampaign(campaign);
  }
}
void main() {
  testWidgets('K48 automatic normal entry preserves reached party, move and Pass survive reopen', (t) async {
    _size(t);final source=await _seed();await _open(t);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,'ch17.siquijor.hold_ground');
    expect(_hud(t).objectiveTitle,'Hold the Ground');expect(find.text('HOLD POSITION'),findsNothing);
    final party=(await const SuroyPlayerPartyRepository().loadForMap('siquijor'))!.party;
    expect(party.nextOrdinal,45);
    for(final b in source.party.beings.values) {
      expect(party.beings[b.runtimeId]!.hp,b.hp);expect(party.beings[b.runtimeId]!.hex,b.hex);
    }
    final aswang=party.activeBeings.singleWhere((b)=>b.kind==SuroyPlayerBeingKind.aswang);
    final occupied=party.activeBeings.expand((b)=>b.occupiedHexes).toSet()..add(3);
    final destination=List<int>.generate(30,(i)=>i).firstWhere((h)=>!occupied.contains(h) &&
      const SuroyDulaPveCombatRules().hexDistance3x10(aswang.hex,h)==1);
    expect(await _court(t).controls.onMoveRequested!(aswang.runtimeId,destination),isTrue);
    await _tick(t);expect((await _saved()).endgameActionsRemaining,4);
    await _close(t);await _open(t);
    expect((await const SuroyPlayerPartyRepository().loadForMap('siquijor'))!.party.beings[aswang.runtimeId]!.hex,destination);
    final prefs=await SharedPreferences.getInstance();
    final key=SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_phase.name);
    final bytes=prefs.getString(key);
    await _close(t);await _open(t);expect(prefs.getString(key),bytes);
    _hud(t).onPass!();await _tick(t);
    final progressed=await _saved();expect(progressed.objective!.heldRounds,1);
    expect(progressed.pressure!.emittedWaveIds,{'book1.endgame.siquijor.wave.1'});
    expect(progressed.pveRuntime!.activeEnemies,hasLength(2));
    final current=(await const SuroyPlayerPartyRepository().loadForMap('siquijor'))!.party;
    final bodies=current.activeBeings.expand((b)=>b.occupiedHexes).toSet()..add(3);
    expect(progressed.pveRuntime!.activeEnemies.any((e)=>bodies.contains(e.hex)),isFalse);
    final target=progressed.pveRuntime!.activeEnemies.singleWhere((e)=>e.hex==0);
    expect(const SuroyDulaPveCombatRules().hexDistance3x10(destination,target.hex),lessThanOrEqualTo(2));
    expect(await _court(t).controls.onAttackRequested!(aswang.runtimeId,'aswang_pounce',target.runtimeId,target.hex),isTrue);
    await _tick(t);
    expect((await _saved()).pveRuntime!.enemies[target.runtimeId]!.isDefeated,isTrue);
    final attackBudget=(await _saved()).endgameActionsRemaining;
    await _close(t);await _open(t);
    expect((await _saved()).pveRuntime!.enemies[target.runtimeId]!.isDefeated,isTrue);
    expect((await _saved()).endgameActionsRemaining,attackBudget);
    expect((await _saved()).pressure!.emittedWaveIds,progressed.pressure!.emittedWaveIds);
    expect((await _saved()).combatTurn!.round,progressed.combatTurn!.round);
    expect(find.byKey(const Key('k37_defeat')),findsNothing);
    await _close(t);
  });
  testWidgets('K48 failed destination checkpoint retries with Pass without another round', (t) async {
    _size(t);final source=await _seed();final writes=_FailDestination();await _open(t,repository:writes);
    expect((await const SuroyPersistenceRepository().loadCampaign()).value!.activeCheckpointId,source.campaign.activeCheckpointId);
    expect(_hud(t).objectiveTitle,'Return to Siquijor');final round=_hud(t).round;
    writes.fail=false;_hud(t).onPass!();await _tick(t);
    expect(_hud(t).objectiveTitle,'Hold the Ground');expect(_hud(t).round,round);
    expect((await _saved()).objective!.heldRounds,0);expect((await _saved()).pveRuntime!.enemies,isEmpty);
    await _close(t);
  });
  for(final corrupt in [false,true]) {
    testWidgets('K48 unavailable reached siege blocks without reseeding: $corrupt', (t) async {
      _size(t);await _seed();await _open(t);await _close(t);
      final prefs=await SharedPreferences.getInstance();
      final key=SuroyBook1EndgameEncounterRepository.storageKeyForPhase(_phase.name);
      if(corrupt) {await prefs.setString(key,'broken');} else {await prefs.remove(key);}
      await _open(t);expect(_hud(t).objectiveState,'RESUME UNAVAILABLE');
      final b=_court(t).beings.firstWhere((b)=>b.ownerId=='player_a' && b.beingId=='aswang');
      expect(_court(t).controls.canMoveBeing!(b.instanceId),isFalse);
      _hud(t).onPass!();await _tick(t);expect(prefs.getString(key),corrupt?'broken':null);
      await _close(t);
    });
  }
  testWidgets('K48 existing return and Hold Ground QA use the same fresh siege without storage', (t) async {
    _size(t);
    for(final phase in [SuroyBook1EndgamePhase.ch16SiquijorReturn,_phase]) {
      SharedPreferences.setMockInitialValues({'sentinel':'keep'});
      final prefs=await SharedPreferences.getInstance();
      await t.pumpWidget(MaterialApp(home:SuroyAdventureHexMapScreen(mapId:'siquijor',storyFacing:true,
        qaPreset:SuroyEndgameQaPreset.canonicalPhase,qaCanonicalPhase:phase)));
      await _tick(t,50);expect(_hud(t).objectiveTitle,'Hold the Ground');
      expect(find.text('HOLD POSITION'),findsNothing);
      _hud(t).onPass!();await _tick(t);
      expect(_hud(t).round,2);
      for(var step=0;step<4 && !_hud(t).rightStatus.contains('WAVE 3/3');step++) {
        _hud(t).onPass!();await _tick(t);
      }
      expect(_hud(t).rightStatus,contains('WAVE 3/3'));
      _hud(t).onPass!();await _tick(t);
      expect(_hud(t).rightStatus,contains('WAVE 3/3'));
      expect(prefs.getKeys(),{'sentinel'});
      await _close(t);
    }
  });
}

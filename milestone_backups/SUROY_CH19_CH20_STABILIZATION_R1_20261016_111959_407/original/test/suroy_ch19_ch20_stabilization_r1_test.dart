import 'package:flutter_test/flutter_test.dart';
import 'package:flutter/material.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_story_mode_entry.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_bakunawa_final_battle_runtime.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_chapter20_completion_service.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_repository.dart';

class _Repository extends SuroyPersistenceRepository {
  _Repository(this.campaign);
  SuroyCampaignState campaign;
  bool failSave = false;
  bool failCleanup = false;
  int writes = 0;
  int cleanups = 0;
  @override
  Future<SuroyPersistenceLoad<SuroyCampaignState>> loadCampaign() async =>
      SuroyPersistenceLoad(value: campaign);
  @override
  Future<void> saveCampaign(SuroyCampaignState value) async {
    if (failSave) throw StateError('injected save failure');
    writes++;
    campaign = value;
  }
  @override
  Future<void> clearEndgameCheckpoint() async {
    cleanups++;
    if (failCleanup) throw StateError('injected cleanup failure');
  }
}

void main() {
  const runtime = SuroyBakunawaFinalBattleRuntime();
  SuroyBakunawaRuntimeState exposed() {
    var state = runtime.begin(runtime.create());
    state = runtime.fullWaterBlast(runtime.castHolyRain(state));
    return runtime.fullWaterBlast(runtime.castHolyRain(state));
  }

  test('reinforcements continue beyond wave three with unique safe positions', () {
    var state = exposed();
    for (var wave = 3; wave <= 8; wave++) {
      state = runtime.castHolyRain(state);
      expect(state.battle.activeWave, wave);
      expect(state.activeUnits, isNotEmpty);
      expect(state.activeUnits.map((u) => u.hex).toSet().length,
          state.activeUnits.length);
      for (final unit in state.activeUnits) {
        expect(unit.hex, isNot(state.kaptanHex));
        expect(unit.hex, isNot(26));
        expect(SuroyCourt3x10Foundation.adjacentHexes(state.kaptanHex)
            .contains(unit.hex), isFalse);
      }
      state = runtime.castHolyRain(state);
      expect(state.activeUnits, isEmpty);
    }
    expect(state.units.map((u) => u.id).toSet().length, state.units.length);
  });

  test('rear movement changes safe reinforcement positions', () {
    var state = runtime.moveKaptan(exposed(), 27);
    expect(state.kaptanHex, 27);
    state = runtime.castHolyRain(state);
    for (final unit in state.activeUnits) {
      expect(unit.hex, isNot(27));
      expect(SuroyCourt3x10Foundation.adjacentHexes(27)
          .contains(unit.hex), isFalse);
    }
  });

  test('ordinary Kidlat interrupts rains but rejected targets and moves do not', () {
    var state = runtime.begin(runtime.create());
    state = runtime.fullWaterBlast(runtime.castHolyRain(state));
    expect(runtime.kidlatSuntok(state, unitId: 'missing',
        visibleHexes: const <int>{}), same(state));
    state = runtime.moveKaptan(state, 3);
    expect(state.battle.holyRainCasts, 1);
    final target = state.activeUnits.first;
    final strikes = state.kidlatStrikeCount;
    state = runtime.kidlatSuntok(state, unitId: target.id,
        visibleHexes: <int>{target.hex});
    expect(state.battle.holyRainCasts, 0);
    expect(state.kidlatStrikeCount, strikes + 1);
    state = runtime.fullWaterBlast(runtime.castHolyRain(state));
    state = runtime.kidlatSuntok(state, unitId: 'gaba_bakunawa',
        visibleHexes: const <int>{26});
    expect(state.battle.phase, isNot(SuroyBakunawaBattlePhase.victory));
  });

  test('ordinary Kidlat after two rains requires rebuilding the sequence', () {
    var state = runtime.castHolyRain(exposed());
    final unit = state.activeUnits.first;
    state = runtime.kidlatSuntok(state, unitId: unit.id,
        visibleHexes: <int>{unit.hex});
    expect(state.battle.holyRainCasts, 0);
    expect(state.bakunawaFullyManifested, isFalse);
  });

  const expected = SuroyCampaignState(campaignId: 'suroy_story',
      currentChapterId: 'chapter_20', currentStoryNodeId: 'chapter_20_aftermath',
      storyFlags: <String>{'ch20.ending.v1.13'},
      endgameResult: 'leviathan_defeated');
  final completed = expected.copyWith(currentChapterId: 'epilogue',
      currentStoryNodeId: 'epilogue_ready', campaignCompleted: true,
      freeSuroyUnlocked: true, epilogueReady: true);

  test('cleanup failure retries completed transaction without another save', () async {
    final repo = _Repository(expected)..failCleanup = true;
    final service = SuroyChapter20CompletionService(repository: repo);
    await expectLater(service.commit(expected: expected, completed: completed),
        throwsStateError);
    expect(repo.campaign.campaignCompleted, isTrue);
    expect(repo.writes, 1);
    repo.failCleanup = false;
    await service.commit(expected: expected, completed: completed);
    expect(repo.writes, 1);
    expect(repo.cleanups, 2);
  });

  test('failed save preserves campaign and does not attempt cleanup', () async {
    final repo = _Repository(expected)..failSave = true;
    final service = SuroyChapter20CompletionService(repository: repo);
    await expectLater(service.commit(expected: expected, completed: completed),
        throwsStateError);
    expect(repo.campaign.campaignCompleted, isFalse);
    expect(repo.cleanups, 0);
    repo.failSave = false;
    await service.commit(expected: expected, completed: completed);
    expect(repo.campaign.campaignCompleted, isTrue);
  });

  testWidgets('production credits retry after durable completion and cleanup failure',
      (tester) async {
    final start = expected.copyWith(storyFlags: const <String>{
      'chapter_20_ready', 'ch20.ending.v1.8'});
    final repo = _Repository(start)..failCleanup = true;
    await tester.pumpWidget(MaterialApp(home: Builder(builder: (context) =>
      FilledButton(onPressed: () => openSuroyChapter20FromCourt(context,
        campaign: start, repository: repo), child: const Text('START')))));
    await tester.tap(find.text('START'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await tester.tap(find.byKey(const Key('ch20_credits_continue')));
      await tester.pumpAndSettle();
    }
    expect(find.text('Chapter 20 could not be saved.'), findsOneWidget);
    expect(repo.campaign.campaignCompleted, isTrue);
    final writesBeforeRetry = repo.writes;
    repo.failCleanup = false;
    await tester.tap(find.byKey(const Key('ch20_credits_continue')));
    await tester.pumpAndSettle();
    expect(find.text('THE END — BOOK 1'), findsOneWidget);
    expect(find.byKey(const Key('m69_enter_free_suroy')), findsOneWidget);
    expect(repo.writes, writesBeforeRetry);
  });

  test('retry refuses unrelated changed campaign without writing', () async {
    final repo = _Repository(expected.copyWith(
        storyFlags: const <String>{'different_scene'}));
    await expectLater(SuroyChapter20CompletionService(repository: repo)
        .commit(expected: expected, completed: completed), throwsStateError);
    expect(repo.writes, 0);
    expect(repo.cleanups, 0);
  });
}

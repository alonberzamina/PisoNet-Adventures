import 'dart:io';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_davao_arrival.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_biringan_arrival.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_enemy.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_free_battle.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter16_story_opening.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_free_mode_entry.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_free_battle_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';

import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_davao_tiyanak_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_engine.dart';

Map<String, Object> _values = {};
Future<void> _wait(WidgetTester t, bool Function() ready) async {
  for (var i = 0; i < 120; i++) {
    await t.pump(const Duration(milliseconds: 50));
    if (ready()) return;
  }
  fail('Timed out waiting for the shared Free Suroy Court.');
}
SuroyPixelCourt _court(WidgetTester t) => t.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
SuroyPixelCombatHud _hud(WidgetTester t) => t.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUp(() {
    // Invalid Story payloads prove Free does not load/recover these owners.
    _values = {'pisonet.suroy.campaign.v1': 'story-sentinel',
      'pisonet.suroy.tray.v1': 'tray-sentinel',
      'pisonet.suroy.story_start.journal.v1': 'journal-sentinel',
      'pisonet.dula.sentinel': 'unchanged'};
    SharedPreferences.setMockInitialValues(_values);
  });

  test('Free victory requires boss and all GABA defeated; wipe wins priority', () {
    final party = const SuroyChapter16StoryOpening().party;
    for (final battle in SuroyFreeBattle.values) {
      final bossKind = SuroyBook1EndgameBoss.values.singleWhere(
        (b) => b.name == battle.bossName.toLowerCase());
      final live = const SuroyPveRuntime().spawnBook1Boss(
        state: const SuroyPveRuntimeState(), boss: bossKind, hex: 10, maxHp: 100);
      expect(battle.outcome(pve: live, party: party), SuroyFreeBattleOutcome.active);
      final defeated = const SuroyPveRuntime().damageBook1Boss(
        state: live, runtimeId: battle.bossId, damage: 100, round: 1);
      expect(battle.outcome(pve: defeated, party: party), SuroyFreeBattleOutcome.victory);
      final remaining = SuroyPveRuntimeState(book1Bosses: defeated.book1Bosses,
        enemies: const {'remaining': SuroyPveEnemy(runtimeId: 'remaining',
          waveId: 'wave', being: SuroyGabaBeingKind.aswang, modifiers: {},
          hex: 2, maxHp: 100, hp: 100)});
      expect(battle.outcome(pve: remaining, party: party), SuroyFreeBattleOutcome.active);
      expect(battle.outcome(pve: defeated, party: const SuroyPlayerPartyState()),
        SuroyFreeBattleOutcome.defeat);
      expect(battle.outcome(pve: const SuroyPveRuntimeState(), party: party),
        SuroyFreeBattleOutcome.active);
    }
  });

  test('survivors can enter Free bosses while default Story admission stays strict', () {
    var party = const SuroyChapter16StoryOpening().party;
    final duwende = party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.duwende);
    party = const SuroyPlayerPartyRuntime().applyDamage(state: party,
      runtimeId: duwende.runtimeId, damage: duwende.hp);
    for (final battle in SuroyFreeBattle.values) {
      final reachedParty = switch (battle) {
        SuroyFreeBattle.davao => const SuroyBook1DavaoArrivalFactory().relocate(party),
        SuroyFreeBattle.biringan => const SuroyBook1BiringanArrivalFactory().relocate(party),
        SuroyFreeBattle.siquijor => party,
      };
      final definition = switch (battle) {
        SuroyFreeBattle.davao => SuroyBook1EndgameDavaoProfile.objective,
        SuroyFreeBattle.biringan => SuroyBook1EndgameBiringanProfile.objective,
        SuroyFreeBattle.siquijor => SuroyBook1EndgameSiquijorProfile.objective,
      };
      final profile = switch (battle) {
        SuroyFreeBattle.davao => SuroyBook1EndgameDavaoProfile.pressure,
        SuroyFreeBattle.biringan => SuroyBook1EndgameBiringanProfile.pressure,
        SuroyFreeBattle.siquijor => SuroyBook1EndgameSiquijorProfile.pressure,
      };
      final ids = profile.waves.map((w) => w.id).toSet();
      final objective = const SuroyObjectiveEngine().begin(definition)
        .copyWith(status: SuroyObjectiveStatus.completed, heldRounds: 3);
      final pressure = SuroyObjectivePressureState(emittedWaveIds: ids);
      final pve = SuroyPveRuntimeState(completedWaveIds: ids, waves: {
        for (final wave in profile.waves) wave.id: SuroyPveWaveState(
          waveId: wave.id, sequence: wave.sequence, enemyIds: const {})});
      bool mayEnter(bool allow) => switch (battle) {
        SuroyFreeBattle.davao => const SuroyBook1DavaoTiyanakProgression().canEnter(
          phase: battle.openingPhase, objective: objective, pressure: pressure,
          pve: pve, party: reachedParty, allowCasualties: allow),
        SuroyFreeBattle.biringan => const SuroyBook1BiringanManananggalProgression().canEnter(
          phase: battle.openingPhase, objective: objective, pressure: pressure,
          pve: pve, party: reachedParty, allowCasualties: allow,
          accessibleHexes: Set<int>.from(List.generate(30, (i) => i))),
        SuroyFreeBattle.siquijor => const SuroyBook1SiquijorSirenaProgression().canEnter(
          phase: battle.openingPhase, objective: objective, pressure: pressure,
          pve: pve, party: reachedParty, allowCasualties: allow,
          accessibleHexes: Set<int>.from(List.generate(30, (i) => i))),
      };
      expect(mayEnter(false), isFalse);
      expect(mayEnter(true), isTrue, reason: battle.name);
      expect(party.beings[duwende.runtimeId]!.hp, 0);
      expect(battle.outcome(pve: pve, party: party), SuroyFreeBattleOutcome.active);
    }
  });

  test('Free uses production seeds, not QA launcher or legacy replay gameplay', () {
    final entry = File('lib/features/suroy/presentation/suroy_free_mode_entry.dart').readAsStringSync();
    expect(entry, contains('SuroyFreeBattleScreen()'));
    expect(entry, isNot(contains('SuroyReplayScreen()')));
    final source = File('lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart').readAsStringSync();
    final start = source.indexOf('void _loadFreeBattle()');
    final end = source.indexOf('void _pauseFreeBattle()', start);
    final load = source.substring(start, end);
    expect(load, contains('_reconstructAuthoredEndgameRuntime('));
    expect(load, contains('SuroyBook1SiquijorSiegeFactory().prepare('));
    expect(load, isNot(contains('_loadEndgameQaPreset(')));
    expect(load, isNot(contains('_loadCanonicalPhaseQaPreset(')));
    expect(load, isNot(contains('saveCampaign(')));
    for (final method in ['_tryDepartDavaoForBiringan', '_tryReturnFromBiringan',
      '_tryCompleteSiquijorSirenaDefeat']) {
      expect(source, contains('Future<bool> $method() async {\n'
        '    if (widget.freeBattle != null) return true;'));
    }
  });

  for (final battle in SuroyFreeBattle.values) {
    testWidgets('${battle.name} shares Court, five actions, pause and fresh retry without Story writes', (t) async {
      t.view.physicalSize = const Size(1280, 800);
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.resetPhysicalSize);
      addTearDown(t.view.resetDevicePixelRatio);
      await t.pumpWidget(MaterialApp(home: SuroyAdventureHexMapScreen(
        mapId: battle.mapId, storyFacing: true, freeBattle: battle,
        encounterDifficulty: SuroyEncounterDifficulty.normal, objectiveSeed: 7)));
      await _wait(t, () => find.byType(SuroyPixelCombatHud).evaluate().isNotEmpty);
      expect(find.byKey(const Key('free_battle_panel')), findsNothing);
      expect(_hud(t).actionsRemaining, 5);
      expect(_hud(t).trayCoins.any((c) => c.coinKey == 'being:kapre'), isTrue);
      final allies = _court(t).beings.where((b) => b.ownerId == 'player_a').toList();
      expect(allies.length, 4);
      expect(allies.map((b) => b.hex).toSet().length, 4);
      final mover = allies.firstWhere((b) => b.beingId == 'aswang');
      final occupied = _court(t).beings.map((b) => b.hex).toSet();
      var moved = false;
      for (final hex in SuroyCourt3x10Foundation.adjacentHexes(mover.hex)) {
        if (!occupied.contains(hex) &&
            await _court(t).controls.onMoveRequested!(mover.instanceId, hex)) {
          moved = true;
          break;
        }
      }
      expect(moved, isTrue);
      await t.pump();
      expect(_hud(t).actionsRemaining, 4);
      final before = _court(t).beings.map((b) => '${b.instanceId}:${b.hex}:${b.hp}').toList();
      _hud(t).onExit();
      await t.pump();
      expect(find.text('BATTLE PAUSED'), findsOneWidget);
      expect(_court(t).controls.canMoveBeing!(mover.instanceId), isFalse);
      expect(_hud(t).onPass, isNull);
      await t.tap(find.byKey(const Key('free_battle_resume')));
      await t.pump();
      expect(_hud(t).actionsRemaining, 4);
      expect(_court(t).beings.map((b) => '${b.instanceId}:${b.hex}:${b.hp}').toList(), before);
      final oldRound = _hud(t).round;
      expect(_hud(t).onPass, isNotNull);
      _hud(t).onPass!();
      await _wait(t, () => _hud(t).round > oldRound && _hud(t).onPass != null);
      expect(_hud(t).actionsRemaining, 5);
      _hud(t).onExit();
      await t.pump();
      await t.tap(find.byKey(const Key('free_battle_retry')));
      await t.pump(const Duration(milliseconds: 500));
      await _wait(t, () => find.byType(SuroyPixelCombatHud).evaluate().length == 1 &&
        _hud(t).actionsRemaining == 5);
      expect(_hud(t).round, 1);
      expect(_court(t).beings.singleWhere((b) => b.instanceId == mover.instanceId).hex, mover.hex);
      final prefs = await SharedPreferences.getInstance();
      expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, _values);
      await t.pumpWidget(const SizedBox.shrink());
      await t.pump(const Duration(seconds: 3));
      expect(t.takeException(), isNull);
    });
  }

  testWidgets('canonical completion gate opens encounter selection without changing Story', (t) async {
    await t.pumpWidget(MaterialApp(home: Builder(builder: (context) => FilledButton(
      onPressed: () => openFreeSuroy(context, campaign: const SuroyCampaignState(
        campaignId: 'story', currentChapterId: 'chapter_20', currentStoryNodeId: 'ending',
        campaignCompleted: true, freeSuroyUnlocked: true)), child: const Text('FREE')))));
    await t.tap(find.text('FREE'));
    await t.pumpAndSettle();
    expect(find.byType(SuroyFreeBattleScreen), findsOneWidget);
    for (final battle in SuroyFreeBattle.values) {
      expect(find.byKey(Key('free_battle_start_${battle.name}')), findsOneWidget);
    }
    final prefs = await SharedPreferences.getInstance();
    expect({for (final key in prefs.getKeys()) key: prefs.get(key)}, _values);
  });
}

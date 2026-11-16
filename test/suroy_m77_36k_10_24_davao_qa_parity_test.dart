import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_3x10_foundation.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_phase.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_aswang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_combat_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_tikbalang_skill_state.dart';

typedef _Json = Map<String, dynamic>;
const _rules = SuroyDulaPveCombatRules();
final _evidence = <String, Object?>{};

void _record(String name, Object value) {
  _evidence[name] = value;
  final directory = Platform.environment['SUROY_K1024_EVIDENCE_DIR'];
  if (directory == null || directory.isEmpty) return;
  File('$directory${Platform.pathSeparator}K24_LIVE_QA_COMPARISON.json')
      .writeAsStringSync(const JsonEncoder.withIndent('  ').convert(_evidence));
}

class _NoPlayerPartyStorage extends SuroyPlayerPartyRepository {
  @override
  Future<SuroyPlayerPartySnapshot?> loadForMap(String mapId) async =>
      throw StateError('Ephemeral QA attempted to read the player party.');

  @override
  Future<bool> saveForMap({
    required String mapId,
    required String traySignature,
    required SuroyPlayerPartyState party,
  }) async =>
      throw StateError('Ephemeral QA attempted to write the player party.');
}

void _size(WidgetTester tester) {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = const Size(1280, 720);
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
}

SuroyPixelCourt _court(WidgetTester tester) =>
    tester.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));

Future<List<_Json>> _open(
  WidgetTester tester, {
  required bool canonical,
  required bool wave3,
}) async {
  SharedPreferences.setMockInitialValues(<String, Object>{
    'k24.player-save-sentinel': 'unchanged',
  });
  final traces = <_Json>[];
  await tester.pumpWidget(MaterialApp(
    home: SuroyAdventureHexMapScreen(
      mapId: 'davao',
      storyFacing: true,
      partyRepository: _NoPlayerPartyStorage(),
      qaPreset: canonical
          ? SuroyEndgameQaPreset.canonicalPhase
          : wave3
              ? SuroyEndgameQaPreset.davaoWave3
              : SuroyEndgameQaPreset.davaoOpening,
      qaCanonicalPhase: canonical
          ? wave3
              ? SuroyBook1EndgamePhase.ch16DavaoHoldGround
              : SuroyBook1EndgamePhase.ch16DavaoArrival
          : null,
      qaTraceSink: (encoded) => traces.add(jsonDecode(encoded) as _Json),
    ),
  ));
  await tester.pump(const Duration(milliseconds: 200));
  expect(find.byType(SuroyPixelCourt), findsOneWidget);
  expect(traces.single['event'], 'loaded');
  expect(tester.takeException(), isNull);
  return traces;
}

Future<void> _close(WidgetTester tester) async {
  final prefs = await SharedPreferences.getInstance();
  expect(prefs.getKeys(), <String>{'k24.player-save-sentinel'});
  expect(prefs.getString('k24.player-save-sentinel'), 'unchanged');
  await tester.pumpWidget(const SizedBox.shrink());
  await tester.pump(const Duration(seconds: 3));
  expect(tester.takeException(), isNull);
}

_Json _comparable(_Json trace) {
  final copy = jsonDecode(jsonEncode(trace)) as _Json;
  // These route identities are deliberately different. Gameplay owner data,
  // access, fog, target selection and attack facts are compared unchanged.
  for (final key in <String>[
    'preset', 'phase', 'campaignChapter', 'campaignNode', 'activeCheckpointId',
  ]) {
    copy.remove(key);
  }
  (copy['runtime'] as _Json).remove('canonicalPhaseId');
  return copy;
}

List<_Json> _skillMatrix(_Json loaded) {
  final party = SuroyPlayerPartySnapshot.fromJson(loaded['party'])!.party;
  final pve = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
    (loaded['runtime'] as _Json)['pveRuntime'],
  );
  final targets = pve.activeEnemies
      .where((enemy) => enemy.being == SuroyGabaBeingKind.aswang)
      .toList();
  expect(targets, hasLength(2));
  expect(targets.where((e) => e.modifiers.contains(SuroyGabaModifier.veiled)),
      isEmpty);
  final rows = <_Json>[];
  for (final kind in <SuroyPlayerBeingKind>[
    SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
  ]) {
    final original = party.activeBeings.singleWhere((b) => b.kind == kind);
    final maximum = kind == SuroyPlayerBeingKind.aswang ? 2 : 3;
    for (final target in targets) {
      for (final distance in <int>[1, maximum, maximum + 1]) {
        // Controlled, detached skill fixtures using the actual loaded enemy.
        // These do not reposition live QA actors or replace its encounter engine.
        final occupied = <int>{
          for (final enemy in pve.activeEnemies) enemy.hex,
          for (final being in party.activeBeings)
            if (being.runtimeId != original.runtimeId) ...being.occupiedHexes,
        };
        final hex = List<int>.generate(30, (i) => i).firstWhere((hex) =>
            !occupied.contains(hex) &&
            _rules.hexDistance3x10(hex, target.hex) == distance);
        final attacker = original.copyWith(hex: hex);
        final fixtureParty = SuroyPlayerPartyState(
          beings: <String, SuroyPlayerBeing>{
            ...party.beings, attacker.runtimeId: attacker,
          },
          nextOrdinal: party.nextOrdinal,
        );
        final expected = distance <= maximum;
        late final bool applied;
        late final int damage;
        late final String message;
        if (kind == SuroyPlayerBeingKind.aswang) {
          final result = const SuroyAswangSkillRuntime(
            combat: SuroyPveCombatRuntime(rules: _rules),
          ).useTikTik(
            attacker: attacker, partyState: fixtureParty,
            pveState: pve, targetId: target.runtimeId,
          );
          applied = result.applied;
          damage = result.damageApplied;
          message = result.message;
          if (!applied) {
            expect(result.pveState, same(pve));
            expect(result.partyState, same(fixtureParty));
            expect(result.healingApplied, 0);
          }
        } else {
          final result = const SuroyTikbalangSkillRuntime(
            combat: SuroyPveCombatRuntime(rules: _rules), rules: _rules,
          ).useHagisSanga(
            attacker: attacker, pveState: pve,
            skillState: const SuroyTikbalangSkillState(),
            targetId: target.runtimeId,
          );
          applied = result.applied;
          damage = result.damageApplied;
          message = result.message;
          if (!applied) expect(result.pveState, same(pve));
        }
        expect(applied, expected,
            reason: '${kind.name} vs ${target.runtimeId}, distance $distance');
        expect(damage, applied ? greaterThan(0) : 0);
        rows.add(<String, dynamic>{
          'attacker': kind.name, 'attackerHex': hex,
          'target': target.runtimeId, 'targetHex': target.hex,
          'modifiers': target.modifiers.map((m) => m.name).toList()..sort(),
          'distance': distance, 'range': maximum,
          'applied': applied, 'damage': damage, 'message': message,
        });
      }
    }
  }
  return rows;
}

void main() {
  test('all Court distances agree across UI, runtime and adjacency', () {
    final adjacency = <int, Set<int>>{
      for (var h = 0; h < 30; h++) h: SuroyCourt3x10Foundation.adjacentHexes(h),
    };
    for (var from = 0; from < 30; from++) {
      for (var to = 0; to < 30; to++) {
        final distance = _rules.hexDistance3x10(from, to);
        expect(HexEngagementRules.distance(from, to), distance);
        expect(SuroyDulaGameplayParity.distance(
          attackerHex: from, targetHex: to, adjacency: adjacency,
        ), distance);
      }
    }
    _record('geometry', <String, Object>{'pairsCompared': 900, 'matched': true});
  });

  for (final wave3 in <bool>[false, true]) {
    testWidgets('live authored/canonical ${wave3 ? "Wave 3" : "Opening"} seeds agree',
        (tester) async {
      _size(tester);
      final legacy = (await _open(tester, canonical: false, wave3: wave3)).single;
      await _close(tester);
      final canonical = (await _open(tester, canonical: true, wave3: wave3)).single;
      _record(wave3 ? 'wave3Loaded' : 'openingLoaded',
          <String, Object>{'legacy': legacy, 'canonical': canonical});
      expect(_comparable(canonical), _comparable(legacy));
      expect(canonical['rules'], 'SuroyDulaPveCombatRules');
      await _close(tester);
    });
  }

  testWidgets('the same live move and three Pass events preserve QA parity',
      (tester) async {
    _size(tester);
    final runs = <List<_Json>>[];
    for (final canonical in <bool>[false, true]) {
      final traces = await _open(tester, canonical: canonical, wave3: false);
      final aswang = _court(tester).beings.singleWhere((b) => b.beingId == 'aswang');
      final occupied = _court(tester).beings.map((being) => being.hex).toSet();
      final destinations = SuroyCourt3x10Foundation.adjacentHexes(aswang.hex)
          .where((hex) => !occupied.contains(hex)).toList()..sort();
      expect(destinations, isNotEmpty);
      expect(await _court(tester).controls.onMoveRequested!(
          aswang.instanceId, destinations.first), isTrue);
      await tester.pump(const Duration(milliseconds: 200));
      for (var pass = 0; pass < 3; pass++) {
        final hud = tester.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
        expect(hud.onPass, isNotNull);
        hud.onPass!();
        await tester.pump(const Duration(seconds: 2));
      }
      expect(traces.where((t) => t['event'] == 'movementComplete'), hasLength(1));
      expect(traces.where((t) => t['event'] == 'roundComplete'), hasLength(3));
      runs.add(traces);
      await _close(tester);
    }
    _record('liveMoveAndPass', runs);
    expect(runs[1].map(_comparable).toList(), runs[0].map(_comparable).toList());
  });

  testWidgets('both live Court attack callbacks preserve target identity and outcomes',
      (tester) async {
    _size(tester);
    final runs = <Object>[];
    for (final canonical in <bool>[false, true]) {
      final traces = await _open(tester, canonical: canonical, wave3: true);
      final loaded = traces.single;
      final party = SuroyPlayerPartySnapshot.fromJson(loaded['party'])!.party;
      final pve = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
          (loaded['runtime'] as _Json)['pveRuntime']);
      final outcomes = <Object>[];
      for (final kind in <SuroyPlayerBeingKind>[
        SuroyPlayerBeingKind.aswang, SuroyPlayerBeingKind.tikbalang,
      ]) {
        final attacker = party.activeBeings.singleWhere((b) => b.kind == kind);
        final targets = pve.activeEnemies
            .where((e) => e.being == SuroyGabaBeingKind.aswang).toList()
          ..sort((a, b) {
            final d = _rules.hexDistance3x10(attacker.hex, a.hex)
                .compareTo(_rules.hexDistance3x10(attacker.hex, b.hex));
            return d != 0 ? d : a.runtimeId.compareTo(b.runtimeId);
          });
        final target = targets.first;
        final attack = kind == SuroyPlayerBeingKind.aswang
            ? 'aswang_pounce' : 'tikbalang_branch_throw';
        final beforeActions = tester.widget<SuroyPixelCombatHud>(
            find.byType(SuroyPixelCombatHud)).actionsRemaining;
        final accepted = await _court(tester).controls.onAttackRequested!(
            attacker.runtimeId, attack, target.runtimeId, null);
        await tester.pump(const Duration(seconds: 2));
        final request = traces.lastWhere((t) => t['event'] == 'attackRequest');
        expect((request['attack'] as _Json)['targetId'], target.runtimeId);
        expect((request['attack'] as _Json)['targetHex'], target.hex);
        final afterActions = tester.widget<SuroyPixelCombatHud>(
            find.byType(SuroyPixelCombatHud)).actionsRemaining;
        expect(beforeActions - afterActions, accepted ? 1 : 0);
        outcomes.add(<String, Object>{
          'accepted': accepted, 'actionsSpent': beforeActions - afterActions,
        });
      }
      runs.add(<String, Object>{
        'traces': traces.map(_comparable).toList(), 'outcomes': outcomes,
      });
      await _close(tester);
    }
    _record('liveAttackCallbacks', runs);
    expect(runs[1], runs[0]);
  });

  testWidgets('loaded Wave 2 and Wave 3 Aswang obey normal skill ranges in both QA paths',
      (tester) async {
    _size(tester);
    final runs = <List<_Json>>[];
    for (final canonical in <bool>[false, true]) {
      final loaded = (await _open(tester, canonical: canonical, wave3: true)).single;
      runs.add(_skillMatrix(loaded));
      await _close(tester);
    }
    _record('detachedSkillFixtures', runs);
    expect(runs[1], runs[0]);
  });
}

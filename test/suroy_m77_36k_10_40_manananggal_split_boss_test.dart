import 'dart:math';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manananggal_lower_spawn_locations.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_party_sight.dart';
import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_siege_contract.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';

const _progression = SuroyBook1BiringanManananggalProgression();
const _runtime = SuroyPveRuntime();
const _upper = SuroyBook1BiringanManananggalProgression.runtimeId;
const _lower = SuroyBook1BiringanManananggalProgression.lowerRuntimeId;
final _allHexes = List<int>.generate(30, (i) => i).toSet();
SuroyPlayerPartyState _party() => const SuroyBook1EndgameAuthoredParty()
    .ensureBiringanOpening(const SuroyPlayerPartyState());
SuroyPveRuntimeState _spawn() => _progression.spawn(
    pve: const SuroyPveRuntimeState(), party: _party(), random: _FixedSpawnRandom());
SuroyPveRuntimeState _round(SuroyPveRuntimeState state, int round,
    {SuroyPlayerPartyState? party, Set<int>? accessible}) => _progression.beginRound(
      pve: state, party: party ?? _party(), round: round,
      accessibleHexes: accessible ?? _allHexes);
Map<String, dynamic> _json(SuroyPveRuntimeState state) =>
    jsonDecode(jsonEncode(SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(state))) as Map<String, dynamic>;
SuroyPveRuntimeState _reload(SuroyPveRuntimeState state) =>
    SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(_json(state));
SuroyPlayerPartyState _occupy(Iterable<int> hexes) {
  var party = const SuroyPlayerPartyState();
  for (final hex in hexes) {
    party = const SuroyPlayerPartyRuntime().manifest(
      state: party, kind: SuroyPlayerBeingKind.duwende, hex: hex);
  }
  return party;
}


class _FixedSpawnRandom implements Random {
  @override
  int nextInt(int max) => 2 % max;
  @override
  bool nextBool() => throw UnsupportedError('Only nextInt is used.');
  @override
  double nextDouble() => throw UnsupportedError('Only nextInt is used.');
}

void main() {
  test('K40 authored boss has two independently targetable bodies and approved concealed lower', () {
    final state = _spawn();
    final upper = state.book1Bosses[_upper]!;
    final lower = state.book1Bosses[_lower]!;
    final baseHp = 45;
    expect(upper.isUpperBody, isTrue); expect(lower.isLowerBody, isTrue);
    expect(upper.hp, baseHp * 2); expect(upper.maxHp, baseHp * 2);
    expect(lower.hp, baseHp); expect(lower.maxHp, baseHp);
    expect(upper.hex, 28); expect(lower.hex, 2);
    expect(SuroyManananggalLowerSpawnLocations.internalHexes, contains(lower.hex));
    expect(HexEngagementRules.adjacentHexes(14), isNot(contains(lower.hex)));
    expect(const SuroyEndgamePartySight().visibleNow(party: _party(), fallbackHex: 15), isNot(contains(lower.hex)));
    expect(state.activeBook1Bosses.length, 2); expect(state.enemies, isEmpty);
    for (final ally in _party().activeBeings) {
      expect(ally.occupiedHexes, isNot(contains(lower.hex)));
      expect(ally.occupiedHexes, isNot(contains(upper.hex)));
    }
  });

  test('K40 occupied approved hexes select another free candidate or defer intact', () {
    final villages = SuroyManananggalLowerSpawnLocations.internalHexes.toSet();
    final shifted = _progression.spawn(pve: const SuroyPveRuntimeState(), party: _occupy({16}));
    expect(shifted.book1Bosses[_lower]!.hex, isNot(16));
    expect(villages, contains(shifted.book1Bosses[_lower]!.hex));
    const before = SuroyPveRuntimeState(nextRuntimeOrdinal: 42);
    final full = _occupy(villages);
    expect(_progression.canSpawn(pve: before, party: full), isFalse);
    expect(_progression.spawn(pve: before, party: full), same(before));
  });

  test('K40 upper defeat survives JSON and returns full HP only on next round', () {
    var state = _spawn();
    for (var round = 4; round <= 6; round++) {
      state = _runtime.damageBook1Boss(state: state, runtimeId: _upper, damage: 90, round: round);
      expect(state.book1Bosses[_upper]!.hp, 0);
      expect(state.book1Bosses[_upper]!.respawnRound, round + 1);
      expect(state.book1Bosses[_lower]!.hp, 45);
      expect(state.activeBook1Bosses.single.runtimeId, _lower);
      state = _reload(state);
      expect(_round(state, round), same(state));
      state = _round(state, round + 1);
      expect(state.book1Bosses[_upper]!.hp, 90);
      expect(state.book1Bosses[_upper]!.respawnRound, isNull);
      expect(state.book1Bosses[_lower]!.hp, 45);
      expect(_round(state, round + 1), same(state));
    }
  });

  for (final upperPending in [false, true]) {
    test('K40 lower destruction defeats both permanently; pending=$upperPending', () {
      var state = _spawn();
      if (upperPending) state = _runtime.damageBook1Boss(
        state: state, runtimeId: _upper, damage: 90, round: 4);
      state = _runtime.damageBook1Boss(state: state, runtimeId: _lower, damage: 27, round: 4);
      expect(state.book1Bosses[_lower]!.hp, 18);
      expect(state.book1Bosses[_upper]!.hp, upperPending ? 0 : 90);
      state = _runtime.damageBook1Boss(state: state, runtimeId: _lower, damage: 27, round: 4);
      state = _reload(state);
      expect(state.activeBook1Bosses, isEmpty);
      expect(state.book1Bosses[_upper]!.respawnRound, isNull);
      expect(_round(state, 100), same(state));
      expect(_progression.spawn(pve: state, party: _party()), same(state));
      expect(_runtime.damageBook1Boss(state: state, runtimeId: _lower, damage: 10), same(state));
    });
  }

  test('K40 pending upper waits when full and never returns on an allied body', () {
    final pending = _runtime.damageBook1Boss(state: _spawn(), runtimeId: _upper, damage: 90, round: 4);
    expect(_round(pending, 5, accessible: {28}, party: _occupy({28})), same(pending));
    final alternate = _round(pending, 5, accessible: {27, 28}, party: _occupy({28}));
    expect(alternate.book1Bosses[_upper]!.hex, 27);
    expect(alternate.book1Bosses[_upper]!.hp, 90);
    final lower = pending.book1Bosses[_lower]!;
    expect(_round(pending, 5, accessible: {lower.hex}), same(pending));
  });

  test('K40 split allies reserve their lower hex for boss spawn and return', () {
    final party = SuroyPlayerPartyState(beings: const {
      'split_ally': SuroyPlayerBeing(runtimeId: 'split_ally', kind: SuroyPlayerBeingKind.manananggal,
        hex: 17, secondaryHex: 16, maxHp: 45, hp: 45, attackDamage: 10, attackRange: 1),
    });
    final spawned = _progression.spawn(pve: const SuroyPveRuntimeState(), party: party);
    expect(spawned.book1Bosses[_lower]!.hex, isNot(16));
    final pending = _runtime.damageBook1Boss(state: spawned, runtimeId: _upper, damage: 90, round: 4);
    expect(_round(pending, 5, party: party, accessible: {16, 17}), same(pending));
    expect(party.beings['split_ally']!.hp, 45);
  });

  test('K40 serializer rejects missing lower, wrong identity, unapproved nonlegacy position and impossible revival', () {
    final invalid = <Map<String, dynamic>>[];
    var data = _json(_spawn());
    (data['book1Bosses'] as Map).remove(_lower); invalid.add(data);
    data = _json(_spawn()); data['book1Bosses'][_lower]['hex'] = 28; invalid.add(data);
    data = _json(_spawn()); data['book1Bosses'][_upper]['boss'] = 'tiyanak'; invalid.add(data);
    data = _json(_spawn()); data['book1Bosses'][_upper]['respawnRound'] = 5; invalid.add(data);
    data = _json(_spawn()); data['book1Bosses'][_upper]['maxHp'] = 45; invalid.add(data);
    data = _json(_spawn()); data['book1Bosses'][_lower]['hp'] = -1; invalid.add(data);
    for (final payload in invalid) {
      expect(() => SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(payload), throwsFormatException);
    }
  });

  test('K40 historical whole bosses and Tiyanak preserve original health and death semantics', () {
    for (final kind in SuroyBook1EndgameBoss.values) {
      final id = 'book1_boss_${kind.name}';
      final state = _runtime.spawnBook1Boss(state: const SuroyPveRuntimeState(), boss: kind, hex: 28, maxHp: 45);
      final data = _json(state);
      expect((data['book1Bosses'][id] as Map).containsKey('bodyPart'), isFalse);
      expect(_reload(state).book1Bosses[id]!.bodyPart, SuroyBook1BossBodyPart.whole);
      final dead = _runtime.damageBook1Boss(state: state, runtimeId: id, damage: 45, round: 4);
      expect(dead.activeBook1Bosses, isEmpty);
      expect(dead.book1Bosses[id]!.respawnRound, isNull);
      expect(_round(dead, 5), same(dead));
    }
  });
}

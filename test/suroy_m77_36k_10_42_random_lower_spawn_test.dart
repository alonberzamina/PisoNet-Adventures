import 'dart:convert';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manananggal_lower_spawn_locations.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_party_sight.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';

class _Choice implements Random {
  _Choice(this.index);
  final int index;
  int calls = 0;
  final bounds = <int>[];
  @override
  int nextInt(int max) { calls++; bounds.add(max); return index % max; }
  @override
  double nextDouble() => throw UnsupportedError('Unexpected random API.');
  @override
  bool nextBool() => throw UnsupportedError('Unexpected random API.');
}
const _factory = SuroyBook1BiringanManananggalProgression();
const _lower = SuroyBook1BiringanManananggalProgression.lowerRuntimeId;
const _upper = SuroyBook1BiringanManananggalProgression.runtimeId;
SuroyPlayerPartyState _party() => const SuroyBook1EndgameAuthoredParty()
    .ensureBiringanOpening(const SuroyPlayerPartyState());
final _all = List<int>.generate(30, (i) => i).toSet();

void main() {
  test('K42 approved displayed labels convert to the exact six internal IDs', () {
    expect(SuroyManananggalLowerSpawnLocations.displayed, [1, 10, 11, 20, 21, 30]);
    expect(SuroyManananggalLowerSpawnLocations.internalHexes, [4, 29, 2, 27, 0, 25]);
    expect(_factory.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), _party()), [4, 29, 2, 27, 0, 25]);
  });

  for (var index = 0; index < 6; index++) {
    test('K42 random slot $index saves once and survives damage, reopen and upper respawn', () {
      final random = _Choice(index);
      final party = _party();
      final candidates = _factory.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party);
      for (var check = 0; check < 5; check++) {
        expect(_factory.canSpawn(pve: const SuroyPveRuntimeState(), party: party), isTrue);
        expect(_factory.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party), candidates);
      }
      expect(random.calls, 0);
      var state = _factory.spawn(pve: const SuroyPveRuntimeState(), party: party, random: random);
      final selected = state.book1Bosses[_lower]!.hex;
      expect(selected, [4, 29, 2, 27, 0, 25][index]);
      expect(random.calls, 1); expect(random.bounds, [6]);
      expect(const SuroyEndgamePartySight().visibleNow(party: party, fallbackHex: 15), isNot(contains(selected)));
      state = const SuroyPveRuntime().damageBook1Boss(state: state, runtimeId: _lower, damage: 9, round: 4);
      state = const SuroyPveRuntime().damageBook1Boss(state: state, runtimeId: _upper, damage: 90, round: 4);
      final json = jsonDecode(jsonEncode(SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(state)));
      final restored = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(json);
      expect(_factory.spawn(pve: restored, party: party, random: random), same(restored));
      expect(random.calls, 1);
      final returned = _factory.beginRound(pve: restored, party: party, round: 5, accessibleHexes: _all);
      expect(returned.book1Bosses[_upper]!.hp, 90);
      expect(returned.book1Bosses[_lower]!.hex, selected);
      expect(returned.book1Bosses[_lower]!.hp, 36);
      expect(random.calls, 1);
      final defeated = const SuroyPveRuntime().damageBook1Boss(
        state: returned, runtimeId: _lower, damage: 36, round: 5);
      expect(defeated.activeBook1Bosses, isEmpty);
      expect(_factory.spawn(pve: defeated, party: party, random: random), same(defeated));
      expect(random.calls, 1);
    });
  }

  test('K42 filtering is applied before random choice, with no draw if no legal candidate', () {
    final party = _party();
    final only = _all.difference({25});
    final random = _Choice(0);
    final spawned = _factory.spawn(pve: const SuroyPveRuntimeState(), party: party,
      visibleHexes: only, random: random);
    expect(spawned.book1Bosses[_lower]!.hex, 25);
    expect(random.bounds, [1]);
    const before = SuroyPveRuntimeState(nextRuntimeOrdinal: 55);
    expect(_factory.spawn(pve: before, party: party, visibleHexes: _all, random: random), same(before));
    expect(_factory.spawn(pve: before, party: party, accessibleHexes: {14, 15, 17, 20, 28}, random: random), same(before));
    expect(random.calls, 1);
    // A free candidate disconnected from all controllable allies is also rejected.
    expect(_factory.spawn(pve: before, party: party, accessibleHexes: {4, 14, 15, 17, 20, 28},
      visibleHexes: {}, random: random), same(before));
    expect(random.calls, 1);
  });

  test('K42 physical split body and boy anchor exclude otherwise approved locations', () {
    final party = SuroyPlayerPartyState(beings: const {
      'split': SuroyPlayerBeing(runtimeId: 'split', kind: SuroyPlayerBeingKind.manananggal,
        hex: 14, secondaryHex: 4, maxHp: 45, hp: 45, attackDamage: 10, attackRange: 1),
    });
    final candidates = _factory.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party,
      visibleHexes: {}, fallbackHex: 29);
    expect(candidates, isNot(contains(4)));
    expect(candidates, isNot(contains(29)));
    expect(candidates, isNot(contains(28)));
    expect(candidates, isNotEmpty);
  });
}

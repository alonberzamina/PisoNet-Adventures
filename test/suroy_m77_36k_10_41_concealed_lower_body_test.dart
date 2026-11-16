import 'package:pisonet_adventures/features/suroy/domain/suroy_manananggal_lower_spawn_locations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_endgame_party_sight.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_fog_of_war.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/domain/hex_engagement_rules.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_dula_gameplay_parity.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_combatant.dart';

const _progression = SuroyBook1BiringanManananggalProgression();
const _lower = SuroyBook1BiringanManananggalProgression.lowerRuntimeId;
const _upper = SuroyBook1BiringanManananggalProgression.runtimeId;
SuroyPlayerPartyState _party() => const SuroyBook1EndgameAuthoredParty()
    .ensureBiringanOpening(const SuroyPlayerPartyState());
Set<int> _sight(SuroyPlayerPartyState party) => const SuroyEndgamePartySight()
    .visibleNow(party: party, fallbackHex: 15);

void main() {
  test('K41 opening hides lower on one approved outskirts hex, not beside the party', () {
    final party = _party();
    final state = _progression.spawn(pve: const SuroyPveRuntimeState(), party: party);
    final lower = state.book1Bosses[_lower]!;
    expect(SuroyManananggalLowerSpawnLocations.displayed, contains(HexEngagementRules.displayNumber(lower.hex)));
    expect(_sight(party), isNot(contains(lower.hex)));
    for (final ally in party.activeBeings) {
      for (final hex in ally.occupiedHexes) {
        expect(const SuroyDulaPveCombatRules().hexDistance3x10(hex, lower.hex), greaterThanOrEqualTo(3));
      }
    }
    expect(_progression.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party), contains(lower.hex));
    // A newly forced-visible candidate must be excluded, even if it ranked first.
    final forced = {..._sight(party), lower.hex};
    final alternative = _progression.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party, visibleHexes: forced);
    expect(alternative, hasLength(5));
    expect(alternative.any(forced.contains), isFalse);
  });

  test('K41 shared sight is identical to the established Court rule for all origins', () {
    final party = _party();
    final adjacency = SuroyEndgamePartySight.adjacency;
    for (var origin = 0; origin < 30; origin++) {
      final expected = <int>{
        ...const SuroyHexVisibilityService().visibleWithin(originHex: origin, radius: 1, adjacency: adjacency),
        for (final being in party.activeBeings)
          if (being.kind != SuroyPlayerBeingKind.kapre)
            ...const SuroyHexVisibilityService().visibleWithin(originHex: being.hex,
              radius: SuroyDulaGameplayParity.moveAllowance(being), adjacency: adjacency),
      };
      expect(const SuroyEndgamePartySight().visibleNow(party: party, fallbackHex: origin), expected);
    }
  });

  test('K42 explicit locations replace the old Village filter', () {
    final party = _party();
    final all = List<int>.generate(30, (i) => i).toSet();
    expect(_progression.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party,
      visibleHexes: all.difference({4})), [4], reason: 'Displayed 1 is explicitly allowed despite Forest affinity.');
    expect(_progression.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), party,
      visibleHexes: all.difference({1})), isEmpty, reason: 'Old displayed 22 is no longer a new-spawn candidate.');
  });

  test('K41 no hidden or reachable candidate means no spawn and no visible fallback', () {
    const state = SuroyPveRuntimeState(nextRuntimeOrdinal: 42);
    final party = _party();
    final all = List<int>.generate(30, (i) => i).toSet();
    expect(_progression.spawn(pve: state, party: party, visibleHexes: all), same(state));
    // Approved edge hexes are deliberately excluded from accessible ground.
    final isolated = {1, 6, 14, 15, 17, 20, 28};
    expect(_progression.spawn(pve: state, party: party,
      accessibleHexes: isolated, visibleHexes: _sight(party)), same(state));
    expect(_progression.spawn(pve: state, party: party, accessibleHexes: {}), same(state));
  });

  test('K41 choice adapts to reached party and never relocates an existing lower', () {
    final party = _party();
    final initial = _progression.spawn(pve: const SuroyPveRuntimeState(), party: party);
    final aswang = party.activeBeings.singleWhere((b) => b.kind == SuroyPlayerBeingKind.aswang);
    final moved = const SuroyPlayerPartyRuntime().move(state: party,
      runtimeId: aswang.runtimeId, destinationHex: 1);
    final candidates = _progression.eligibleLowerSpawnHexes(const SuroyPveRuntimeState(), moved);
    for (final candidate in candidates) {
      expect(_sight(moved), isNot(contains(candidate)));
      expect(moved.activeBeings.expand((b) => b.occupiedHexes), isNot(contains(candidate)));
    }
    final damaged = const SuroyPveRuntime().damageBook1Boss(
      state: initial, runtimeId: _lower, damage: 27, round: 4);
    final restored = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
      SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(damaged));
    expect(_progression.spawn(pve: restored, party: moved), same(restored));
    expect(restored.book1Bosses[_lower]!.hex, initial.book1Bosses[_lower]!.hex);
    expect(restored.book1Bosses[_lower]!.hp, 18);
  });

  test('K41 codec keeps historical K40 primary positions and accepts new mixed positions', () {
    final initial = _progression.spawn(pve: const SuroyPveRuntimeState(), party: _party());
    for (final hex in [9, 16, 21]) {
      final state = SuroyPveRuntimeState(book1Bosses: <String, SuroyBook1BossCombatant>{
        _upper: initial.book1Bosses[_upper]!,
        _lower: initial.book1Bosses[_lower]!.copyWith(hex: hex, hp: 18),
      });
      final restored = SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
        SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(state));
      expect(restored.book1Bosses[_lower]!.hex, hex);
      expect(restored.book1Bosses[_lower]!.hp, 18);
    }
  });
}

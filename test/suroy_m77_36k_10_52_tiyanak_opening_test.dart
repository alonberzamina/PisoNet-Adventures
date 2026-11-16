import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'dart:math';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_endgame_authored_party.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_tiyanak_opening_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_tiyanak_bakho_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_boss_skill_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_runtime.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_pve_status_state.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_encounter_difficulty.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';

class CountRandom implements Random {
  int draws = 0;
  @override int nextInt(int max) {draws++; return 0;}
  @override bool nextBool() => false;
  @override double nextDouble() => 0;
}
const id = 'book1_boss_tiyanak';
final party = const SuroyBook1EndgameAuthoredParty().ensureDavaoOpening(const SuroyPlayerPartyState());
final accessible = {for (var i=0;i<30;i++) i};
SuroyPveRuntimeState prepare(SuroyPveRuntimeState source, Random random, {Set<int> reserved = const {15}, Set<int>? access}) =>
  const SuroyBook1TiyanakOpeningRuntime().prepare(pve: source, party: party,
    difficulty: SuroyEncounterDifficulty.normal, accessibleHexes: access ?? accessible,
    reservedHexes: reserved, random: random);
void main() {
  test('K52 fresh boss has exactly three independently drawn opening companions', () {
    final random = CountRandom(); final state = prepare(const SuroyPveRuntimeState(), random);
    expect(state.book1Bosses[id]!.hp, 35);
    expect(state.activeEnemies, hasLength(3)); expect(random.draws, 3);
    expect(state.activeEnemies.map((e)=>e.being).toSet(), {SuroyGabaBeingKind.aswang});
    expect(state.activeEnemies.map((e)=>e.hex).toSet(), hasLength(3));
    for(final enemy in state.activeEnemies) {
      expect(enemy.waveId, SuroyBook1TiyanakBakhoRuntime.openingWaveId(id));
      expect(enemy.hp, 10); expect(enemy.maxHp,10);
      expect(party.activeBeings.any((b)=>b.occupiedHexes.contains(enemy.hex)),isFalse);
      expect({15,1},isNot(contains(enemy.hex)));
    }
  });
  test('K52 capacity failure is atomic and consumes no randomness', () {
    const source = SuroyPveRuntimeState(); final random=CountRandom();
    expect(identical(prepare(source, random, access: {1}), source),isTrue);
    expect(identical(prepare(source, random, reserved: {1}), source),isTrue);
    expect(random.draws,0);
  });
  test('K52 opening does not consume Bakho and later Bakho adds a separate trio', () {
    final opening=prepare(const SuroyPveRuntimeState(),CountRandom());
    // Kill the actual starting companions to free their physical slots.
    var cleared=opening;
    for(final enemy in opening.activeEnemies) {
      cleared=const SuroyPveRuntime().defeatEnemy(cleared,enemy.runtimeId);
    }
    const skills=SuroyBook1BossSkillState();
    final cast=const SuroyBook1TiyanakBakhoRuntime().resolve(boss:cleared.book1Bosses[id]!,
      state:cleared,party:party,skills:skills,statuses:const SuroyPveStatusState(),
      difficulty:SuroyEncounterDifficulty.normal,accessibleHexes:accessible,
      reservedHexes:{15},random:CountRandom());
    expect(cast.applied,isTrue); expect(cast.state.enemies,hasLength(6));
    expect(cast.state.activeEnemies,hasLength(3));
    expect(cast.skills.tiyanakBakhoUsedBossIds,{id});
    expect(cast.state.waves.keys,containsAll([
      SuroyBook1TiyanakBakhoRuntime.openingWaveId(id),SuroyBook1TiyanakBakhoRuntime.waveId(id)]));
  });
  test('K52 serialized opening remains authoritative without RNG or duplicate entry', () {
    final reached=prepare(const SuroyPveRuntimeState(),CountRandom());
    final decoded=SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(
      SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(reached));
    final random=CountRandom();expect(identical(prepare(decoded,random),decoded),isTrue);
    expect(random.draws,0);
    expect(SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(decoded),
      SuroyBook1EndgameRuntimeStateCodec.pveRuntimeToJson(reached));
  });
}

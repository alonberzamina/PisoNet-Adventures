import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_hex_rules.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';

/// Test driver only: moves and attacks through real Court callbacks. Uses trace
/// positions for route planning; never seeds, mutates, or bypasses gameplay state.
Future<void> clearK52CompanionsAndApproach(WidgetTester t, String attackerId,
    List<Map<String,dynamic>> traces) async {
  for(var step=0;step<160;step++) {
    for(var frame=0;frame<45;frame++) {await t.pump(const Duration(milliseconds:50));}
    final court=t.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
    final hud=t.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
    final trace=traces.last; final runtime=trace['runtime'] as Map;
    final state=SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(runtime['pveRuntime']);
    final skills=SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson(runtime['book1BossSkill']);
    final attacker=court.beings.singleWhere((b)=>b.instanceId==attackerId);
    expect(attacker.hp,greaterThan(0));
    // K53: automatic turn resolution may have just started Bakho presentation.
    // Wait for the same live readiness gate used by the player controls.
    // A route being geometrically legal does not bypass that input lock.
    if (hud.actionsRemaining > 0 &&
        !(court.controls.canMoveBeing?.call(attackerId) ?? false)) continue;
    final enemies=state.activeEnemies.where((e)=>
      !court.defeatedGabaInstanceIds.contains(e.runtimeId)).toList()
      ..sort((a,b)=>SuroyHexRules.distance(attacker.hex,a.hex).compareTo(SuroyHexRules.distance(attacker.hex,b.hex)));
    final boss=state.book1Bosses['book1_boss_tiyanak']!;
    if(enemies.isEmpty && skills.tiyanakBakhoUsedBossIds.contains(boss.runtimeId) &&
        SuroyHexRules.distance(attacker.hex,boss.hex)<=2 && hud.actionsRemaining>=2) return;
    if(hud.actionsRemaining==0 || (enemies.isEmpty && !skills.tiyanakBakhoUsedBossIds.contains(boss.runtimeId))) {
      hud.onPass!();continue;
    }
    if(enemies.isNotEmpty) {
      final target=enemies.first;
      if(SuroyHexRules.distance(attacker.hex,target.hex)<=2 &&
          court.beings.any((b)=>b.instanceId==target.runtimeId)) {
        expect(await court.controls.onAttackRequested!(attackerId,'tikbalang_branch_throw',target.runtimeId,target.hex),isTrue);
        await t.pump(const Duration(milliseconds:100));
        expect(t.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt)).defeatedGabaInstanceIds,contains(target.runtimeId));
        continue;
      }
    } else if(SuroyHexRules.distance(attacker.hex,boss.hex)<=2) {
      hud.onPass!();continue;
    }
    final targetHex=enemies.isEmpty?boss.hex:enemies.first.hex;
    final party=SuroyPlayerPartySnapshot.fromJson(trace['party'])!.party;
    final blocked=<int>{
      if(trace['currentHex'] is int) trace['currentHex'] as int,
      for(final b in party.activeBeings) if(b.runtimeId!=attackerId) ...b.occupiedHexes,
      for(final e in enemies) e.hex,
      for(final b in state.activeBook1Bosses) b.hex,
    };
    final accessible=(trace['accessibleHexes'] as List).cast<int>().toSet();
    final queue=<List<int>>[[attacker.hex]];final seen=<int>{attacker.hex};
    List<int>? route;
    while(queue.isNotEmpty) {
      final path=queue.removeAt(0);
      if(path.length>1 && SuroyHexRules.distance(path.last,targetHex)<=1) {route=path;break;}
      for(final hex in SuroyHexRules.adjacentHexes(path.last)) {
        if(accessible.contains(hex) && !blocked.contains(hex) && seen.add(hex)) queue.add([...path,hex]);
      }
    }
    if(route==null) {hud.onPass!();continue;}
    expect(await court.controls.onMoveRequested!(attackerId,route[1]),isTrue,
      reason:'Legal approach ${attacker.hex} -> ${route[1]}: ${hud.feedbackMessage}');
  }
  fail('Could not clear the opening and Bakho groups and approach the boss through live play.');
}

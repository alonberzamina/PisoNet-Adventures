import 'dart:convert';
import 'dart:math';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_book1_endgame_runtime_state_codec.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_book1_tiyanak_bakho_runtime.dart';
import 'support/suroy_k32_introduction_driver.dart';

const bossId='book1_boss_tiyanak';
SuroyPixelCombatHud hud(WidgetTester t)=>t.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
SuroyPixelCourt court(WidgetTester t)=>t.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
Future<void> tick(WidgetTester t,[int frames=45]) async {
  for(var i=0;i<frames;i++) {await t.pump(const Duration(milliseconds:50));}
}
void main() {
  for(final reduced in [false,true]) {
    testWidgets('K50 live Bakho delays summons until cry, remains ephemeral: reduce motion $reduced',(t) async {
      t.view.devicePixelRatio=1;t.view.physicalSize=const Size(1280,720);
      addTearDown(t.view.resetDevicePixelRatio);addTearDown(t.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({'sentinel':'keep'});
      final traces=<Map<String,dynamic>>[];
      await t.pumpWidget(MaterialApp(home:MediaQuery(data:MediaQueryData(disableAnimations:reduced),
        child:SuroyAdventureHexMapScreen(mapId:'davao',storyFacing:true,
          qaPreset:SuroyEndgameQaPreset.davaoTiyanakReveal,bossSpawnRandom:Random(50),
          qaTraceSink:(s)=>traces.add(jsonDecode(s) as Map<String,dynamic>)))));
      await tick(t);await finishK32TiyanakIntroduction(t);
      final initialRuntime=traces.last['runtime'] as Map;
      final initial=SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(initialRuntime['pveRuntime']);
      expect(initial.activeEnemies,hasLength(3));
      expect(SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson(initialRuntime['book1BossSkill'])
        .tiyanakBakhoUsedBossIds,isEmpty);
      Map? entry;
      // Opening companions participate immediately and can block Bakho until
      // their normal movement frees three forward slots.
      for(var turn=0;turn<12;turn++) {
        hud(t).onPass!();await t.pump(const Duration(milliseconds:50));
        final candidate=traces.lastWhere((e)=>e['event']=='gabaPhaseComplete')['runtime'] as Map;
        if(SuroyBook1EndgameRuntimeStateCodec.book1BossSkillFromJson(candidate['book1BossSkill'])
            .tiyanakBakhoUsedBossIds.contains(bossId)) {entry=candidate;break;}
        await tick(t);
      }
      expect(entry,isNotNull,reason:'Bakho remains available after opening summons.');
      final round=hud(t).round;
      final reached=SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(entry!['pveRuntime']);
      final summoned=reached.enemies.values.where((e)=>e.waveId==SuroyBook1TiyanakBakhoRuntime.waveId(bossId)).map((e)=>e.runtimeId).toSet();
      expect(summoned,hasLength(3));
      expect(reached.enemies,hasLength(6));
      if(!reduced) {
        expect(court(t).beings.any((b)=>summoned.contains(b.instanceId)),isFalse);
        hud(t).onPass!();await t.pump(const Duration(milliseconds:50));
        expect(hud(t).round,round,reason:'Input remains gated while the cry presents.');
      }
      await tick(t);
      // World fog still governs which summons are visible. Any mounted summon
      // must have the actual reached HP and hex; presentation cannot reseed it.
      for(final b in court(t).beings.where((b)=>summoned.contains(b.instanceId))) {
        expect(b.hp,reached.enemies[b.instanceId]!.hp);expect(b.hex,reached.enemies[b.instanceId]!.hex);
      }
      hud(t).onPass!();await tick(t);
      expect(hud(t).round,round+1);
      final next=traces.lastWhere((e)=>e['event']=='gabaPhaseComplete')['runtime'] as Map;
      final nextPve=SuroyBook1EndgameRuntimeStateCodec.pveRuntimeFromJson(next['pveRuntime']);
      expect(nextPve.enemies.keys.toSet(),reached.enemies.keys.toSet());
      expect(nextPve.nextRuntimeOrdinal,reached.nextRuntimeOrdinal);
      expect((await SharedPreferences.getInstance()).getKeys(),{'sentinel'});
      await t.pumpWidget(const SizedBox.shrink());await tick(t);
      expect(t.takeException(),isNull);
    });
  }
}

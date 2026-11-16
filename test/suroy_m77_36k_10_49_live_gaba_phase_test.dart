import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';
import 'support/suroy_k32_introduction_driver.dart';

Future<void> tick(WidgetTester t,[int frames=60]) async {
  for(var i=0;i<frames;i++) {await t.pump(const Duration(milliseconds:50));}
}
SuroyPixelCombatHud hud(WidgetTester t)=>t.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
void main() {
  for(final preset in [SuroyEndgameQaPreset.davaoWave3,SuroyEndgameQaPreset.davaoTiyanakReveal,
      SuroyEndgameQaPreset.biringanManananggalReveal]) {
    testWidgets('K49 existing QA resolves one shared budget: ${preset.name}',(t) async {
      t.view.devicePixelRatio=1;t.view.physicalSize=const Size(1280,720);
      addTearDown(t.view.resetDevicePixelRatio);addTearDown(t.view.resetPhysicalSize);
      SharedPreferences.setMockInitialValues({'sentinel':'keep'});
      final traces=<Map<String,dynamic>>[];
      final biringan=preset==SuroyEndgameQaPreset.biringanManananggalReveal;
      await t.pumpWidget(MaterialApp(home:SuroyAdventureHexMapScreen(
        mapId:biringan?'biringan':'davao',storyFacing:true,qaPreset:preset,
        qaTraceSink:(s)=>traces.add(jsonDecode(s) as Map<String,dynamic>))));
      await tick(t);
      if(preset==SuroyEndgameQaPreset.davaoTiyanakReveal) await finishK32TiyanakIntroduction(t);
      if(biringan) {
        expect(find.byKey(const Key('k37_intro')),findsOneWidget);
        for(var panel=0;panel<4;panel++) {
          await t.tap(find.byKey(const Key('k37_scene_continue')));await tick(t,15);
        }
      }
      final before=hud(t).round;
      hud(t).onPass!();await tick(t);
      final phases=traces.where((x)=>x['event']=='gabaPhaseComplete').toList();
      if (biringan) {
        // Pagaspas consumes the boss's only attack/skill for this phase.
        expect(hud(t).feedbackMessage,contains('1/5 ACTIONS'));
      } else {
        expect(phases,hasLength(1));
        expect(
          (phases.single['attack'] as Map)['message'],
          '5/5 hostile actions',
        );
      }
      expect(hud(t).round,before+1);
      expect((await SharedPreferences.getInstance()).getKeys(),{'sentinel'});
      expect(t.takeException(),isNull);
      await t.pumpWidget(const SizedBox.shrink());await tick(t,25);
    });
  }
}

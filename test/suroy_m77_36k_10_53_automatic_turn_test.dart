import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_automatic_turn_handoff.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_action_presentation_scope.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_adventure_hex_map_screen.dart';
import 'package:pisonet_adventures/features/suroy/pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart';

SuroyPixelCombatHud hud(WidgetTester t) => t.widget<SuroyPixelCombatHud>(find.byType(SuroyPixelCombatHud));
SuroyPixelCourt court(WidgetTester t) => t.widget<SuroyPixelCourt>(find.byType(SuroyPixelCourt));
Future<void> tick(WidgetTester t, [int frames=100]) async {
  for(var i=0;i<frames;i++) {await t.pump(const Duration(milliseconds:50));}
}
Future<List<Map<String,dynamic>>> open(WidgetTester t) async {
  t.view.devicePixelRatio=1;t.view.physicalSize=const Size(1280,720);
  addTearDown(t.view.resetDevicePixelRatio);addTearDown(t.view.resetPhysicalSize);
  SharedPreferences.setMockInitialValues({'sentinel':'keep'});
  final traces=<Map<String,dynamic>>[];
  await t.pumpWidget(MaterialApp(home:SuroyAdventureHexMapScreen(
    mapId:'davao',storyFacing:true,qaPreset:SuroyEndgameQaPreset.davaoOpening,
    qaTraceSink:(s)=>traces.add(jsonDecode(s) as Map<String,dynamic>))));
  await tick(t);
  return traces;
}
Future<void> fiveMoves(WidgetTester t) async {
  final actor=court(t).beings.singleWhere((b)=>b.beingId=='tikbalang' && !b.gabaManifestation);
  expect(actor.hex,20);
  for(final hex in [18,20,18,20,18]) {
    expect(await court(t).controls.onMoveRequested!(actor.instanceId,hex),isTrue);
    await t.pump(const Duration(milliseconds:50));
  }
}
void main() {
  testWidgets('K53 coordinator waits for commit/presentation and dispatches exactly once',(t) async {
    final handoff=SuroyAutomaticTurnHandoff();var ready=false;var calls=0;
    handoff.request(isCurrent:()=>true,ready:()=>ready,handoff:()=>calls++);
    handoff.request(isCurrent:()=>true,ready:()=>true,handoff:()=>calls+=100);
    await t.pump(const Duration(milliseconds:160));expect(calls,0);
    ready=true;await t.pump(const Duration(milliseconds:64));expect(calls,1);
    await t.pump(const Duration(seconds:1));expect(calls,1);expect(handoff.pending,isFalse);
  });
  testWidgets('K53 cancellation and changed encounter suppress stale handoff',(t) async {
    final handoff=SuroyAutomaticTurnHandoff();var current=true;var calls=0;
    handoff.request(isCurrent:()=>current,ready:()=>true,handoff:()=>calls++);
    handoff.cancel();await t.pump(const Duration(milliseconds:64));expect(calls,0);
    handoff.request(isCurrent:()=>current,ready:()=>true,handoff:()=>calls++);
    current=false;await t.pump(const Duration(milliseconds:64));expect(calls,0);
    expect(handoff.pending,isFalse);
  });
  testWidgets('K53 activity tracks finite controller completion and disposal',(t) async {
    final activity=SuroyActionPresentationActivity();
    final controller=AnimationController(vsync:t,duration:const Duration(milliseconds:200));
    activity.addAll([controller]);expect(activity.busy,isFalse);
    controller.forward();expect(activity.busy,isTrue);
    await t.pump();await t.pump(const Duration(milliseconds:220));expect(activity.busy,isFalse);
    controller.repeat();expect(activity.busy,isTrue);
    activity.removeAll([controller]);controller.dispose();expect(activity.busy,isFalse);
  });
  testWidgets('K53 fifth live move automatically runs exactly one hostile phase',(t) async {
    final traces=await open(t);final round=hud(t).round;
    await fiveMoves(t);
    expect(hud(t).round,round,reason:'The final movement presentation has not finished.');
    expect(hud(t).actionsRemaining,0);
    await tick(t,160);
    expect(hud(t).round,round+1);expect(hud(t).actionsRemaining,5);
    expect(traces.where((e)=>e['event']=='roundComplete'),hasLength(1));
    await tick(t);expect(hud(t).round,round+1);
    expect((await SharedPreferences.getInstance()).getKeys(),{'sentinel'});
    await t.pumpWidget(const SizedBox.shrink());await tick(t,2);
  });
  testWidgets('K53 manual Pass races exhaustion without a duplicate phase',(t) async {
    await open(t);final round=hud(t).round;
    await fiveMoves(t);hud(t).onPass!();await tick(t,160);
    expect(hud(t).round,round+1);expect(hud(t).actionsRemaining,5);
    await t.pumpWidget(const SizedBox.shrink());await tick(t,2);
  });
  testWidgets('K53 rejected move consumes nothing and early Pass still works',(t) async {
    await open(t);final round=hud(t).round;
    final actor=court(t).beings.singleWhere((b)=>b.beingId=='tikbalang' && !b.gabaManifestation);
    expect(await court(t).controls.onMoveRequested!(actor.instanceId,1),isFalse);
    await tick(t);expect(hud(t).round,round);expect(hud(t).actionsRemaining,5);
    hud(t).onPass!();await tick(t);expect(hud(t).round,round+1);
    await t.pumpWidget(const SizedBox.shrink());await tick(t,2);
  });
  testWidgets('K53 fifth live skill action hands off after presentation',(t) async {
    await open(t);final round=hud(t).round;
    final tik=court(t).beings.singleWhere((b)=>b.beingId=='tikbalang' && !b.gabaManifestation);
    for(final hex in [18,20,18,20]) {
      expect(await court(t).controls.onMoveRequested!(tik.instanceId,hex),isTrue);
      await t.pump(const Duration(milliseconds:50));
    }
    expect(hud(t).actionsRemaining,1);
    final aswang=court(t).beings.singleWhere((b)=>b.beingId=='aswang' && !b.gabaManifestation);
    expect(await court(t).controls.onAttackRequested!(aswang.instanceId,'aswang_balat_kayo',null,null),isTrue);
    await t.pump(const Duration(milliseconds:50));
    expect(hud(t).actionsRemaining,0);
    await tick(t,160);expect(hud(t).round,round+1);expect(hud(t).actionsRemaining,5);
    await t.pumpWidget(const SizedBox.shrink());await tick(t,2);
  });
  testWidgets('K53 closing Court cancels exhausted-turn work',(t) async {
    await open(t);await fiveMoves(t);
    await t.pumpWidget(const SizedBox.shrink());await tick(t,160);
    expect(t.takeException(),isNull);
  });

}

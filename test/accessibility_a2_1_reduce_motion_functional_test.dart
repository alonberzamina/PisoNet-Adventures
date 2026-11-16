import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/app/accessibility_motion.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';

Widget _reducedMotionHost(Widget child)=>MaterialApp(
  builder:(context,appChild){
    final media=MediaQuery.of(context);
    return MediaQuery(
      data:media.copyWith(disableAnimations:true),
      child:appChild!,
    );
  },
  home:Scaffold(body:child),
);

void main(){
  testWidgets('shared policy removes non-essential elapsed duration',(tester)async{
    late Duration duration;
    await tester.pumpWidget(_reducedMotionHost(Builder(
      builder:(context){
        duration=AccessibilityMotion.duration(
          context,
          const Duration(seconds:3),
        );
        return const SizedBox();
      },
    )));
    expect(duration,Duration.zero);
  });

  testWidgets('reduced Kagat completes staged impact without travel',(tester)async{
    var pulse=0;
    var impacts=0;
    Widget figure()=>_reducedMotionHost(BeingBattleFigure(
      beingId:'tiyanak',
      ownerId:'player_a',
      hp:39,
      maxHp:39,
      attackPulse:pulse,
      attackId:'tiyanak_kagat',
      onAttackImpact:()=>impacts++,
      showHpGauge:false,
    ));

    await tester.pumpWidget(figure());
    pulse++;
    await tester.pumpWidget(figure());
    await tester.pump();
    expect(impacts,1);
    expect(tester.hasRunningAnimations,isFalse);
  });

  testWidgets('reduced Bakho suppresses animated tears and pressure',(tester)async{
    var pulse=0;
    Widget figure()=>_reducedMotionHost(BeingBattleFigure(
      beingId:'tiyanak',
      ownerId:'player_b',
      hp:39,
      maxHp:39,
      attackPulse:pulse,
      attackId:'tiyanak_cry',
      showHpGauge:false,
    ));

    await tester.pumpWidget(figure());
    pulse++;
    await tester.pumpWidget(figure());
    await tester.pump();
    expect(find.byKey(tiyanakBakhoEffectKey),findsNothing);
    expect(tester.hasRunningAnimations,isFalse);
  });

  test('Battle Tray and Court consume the shared policy',(){
    final tray=File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(tray,contains('AccessibilityMotion.duration('));
    expect(court,contains('summonCameraController.value=target.clone()'));
    expect(court,contains('AccessibilityMotion.progress('));
  });
}

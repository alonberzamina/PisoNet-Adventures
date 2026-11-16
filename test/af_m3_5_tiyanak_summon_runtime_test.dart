import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

Widget _host({
  required String ownerId,
  bool reduceMotion=false,
})=>MaterialApp(
  home:Builder(
    builder:(context){
      final media=MediaQuery.of(context);
      return MediaQuery(
        data:media.copyWith(disableAnimations:reduceMotion),
        child:Center(
          child:BeingBattleFigure(
            beingId:'tiyanak',
            ownerId:ownerId,
            hp:5,
            maxHp:5,
            summonOnMount:true,
          ),
        ),
      );
    },
  ),
);

void main(){
  test('AF-M3.5 summon contract is readable on a physical phone',(){
    final contract=tiyanakAnimationContracts[TiyanakAnimationState.summon]!;
    expect(contract.duration,const Duration(milliseconds:2000));
    expect(contract.frameCount,5);
    expect(contract.releaseProgress,.72);
  });

  testWidgets('Maya summon uses the constructed right-facing figure',(tester)async{
    await tester.pumpWidget(_host(ownerId:'player_a'));
    await tester.pump(const Duration(milliseconds:900));
    expect(find.byKey(tiyanakSummonEffectKey),findsOneWidget);
    final images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_right_')),isTrue);
  });

  testWidgets('Diego summon uses the constructed left-facing figure',(tester)async{
    await tester.pumpWidget(_host(ownerId:'player_b'));
    await tester.pump(const Duration(milliseconds:900));
    expect(find.byKey(tiyanakSummonEffectKey),findsOneWidget);
    final images=tester.widgetList<Image>(find.byType(Image));
    expect(images.any((image)=>image.image.toString().contains('tiyanak_left_')),isTrue);
  });

  testWidgets('Reduce Motion presents the final neutral pose immediately',(tester)async{
    await tester.pumpWidget(_host(ownerId:'player_a',reduceMotion:true));
    await tester.pump();
    expect(find.byKey(tiyanakSummonEffectKey),findsNothing);
    expect(tester.hasRunningAnimations,isFalse);
  });

  test('Court triggers summon only from the authoritative turn record',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source,contains(
      '_liveMatch!.summonedOnTurn[being.instanceId]==_liveMatch!.turnSequence',
    ));
    expect(source,contains(
      'summonOnMount:newlySummonedInstanceIds.contains(being.instanceId)',
    ));
  });
}

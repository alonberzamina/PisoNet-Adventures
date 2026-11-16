import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

Widget _figure({
  required String owner,
  required int pulse,
  required int damage,
  bool reduceMotion=false,
})=>MaterialApp(home:Builder(builder:(context){
  final media=MediaQuery.of(context);
  return MediaQuery(
    data:media.copyWith(disableAnimations:reduceMotion),
    child:BeingBattleFigure(
      beingId:'tiyanak',ownerId:owner,hp:30,maxHp:39,
      recoilPulse:pulse,receivedDamage:damage,
    ),
  );
}));

void main(){
  test('Court forwards the actual damage into Tiyanak hit selection',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('receivedDamage:floatingDamageByInstance[being.instanceId]??0'),
    );
  });

  test('AF-M3.6 locks light and heavy hit timing',(){
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.hitLight]!.duration,
      const Duration(milliseconds:400),
    );
    expect(
      tiyanakAnimationContracts[TiyanakAnimationState.hitHeavy]!.duration,
      const Duration(milliseconds:650),
    );
  });

  test('heavy recoil is stronger than light recoil in both directions',(){
    for(final facesRight in [true,false]){
      final light=sampleTiyanakMotion(
        TiyanakAnimationState.hitLight,.18,facesRight:facesRight,
      );
      final heavy=sampleTiyanakMotion(
        TiyanakAnimationState.hitHeavy,.18,facesRight:facesRight,
      );
      expect(heavy.x.abs(),greaterThan(light.x.abs()));
      expect(heavy.scaleY,lessThan(light.scaleY));
      expect(heavy.x.sign,light.x.sign);
    }
  });

  testWidgets('right-facing light hit is synchronized to recoil pulse',(tester)async{
    await tester.pumpWidget(_figure(owner:'player_a',pulse:1,damage:10));
    await tester.pumpWidget(_figure(owner:'player_a',pulse:2,damage:10));
    await tester.pump(const Duration(milliseconds:80));
    expect(find.byKey(tiyanakHitReactionEffectKey),findsOneWidget);
  });

  testWidgets('left-facing heavy hit uses the readable heavy reaction',(tester)async{
    await tester.pumpWidget(_figure(owner:'player_b',pulse:1,damage:20));
    await tester.pumpWidget(_figure(owner:'player_b',pulse:2,damage:20));
    await tester.pump(const Duration(milliseconds:100));
    expect(find.byKey(tiyanakHitReactionEffectKey),findsOneWidget);
  });

  testWidgets('Reduce Motion keeps damage feedback stable',(tester)async{
    await tester.pumpWidget(
      _figure(owner:'player_a',pulse:1,damage:20,reduceMotion:true),
    );
    await tester.pumpWidget(
      _figure(owner:'player_a',pulse:2,damage:20,reduceMotion:true),
    );
    await tester.pump();
    expect(find.byKey(tiyanakHitReactionEffectKey),findsNothing);
    expect(tester.hasRunningAnimations,isFalse);
  });
}

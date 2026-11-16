import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/tiyanak_animation_runtime.dart';

Widget _figure({
  required String owner,
  required bool victorious,
  bool defeated=false,
  bool reduceMotion=false,
})=>MaterialApp(
  builder:(context,child){
    final media=MediaQuery.of(context);
    return MediaQuery(
      data:media.copyWith(disableAnimations:reduceMotion),
      child:child!,
    );
  },
  home:Scaffold(
    body:BeingBattleFigure(
      key:ValueKey('$owner-$reduceMotion'),
      beingId:'tiyanak',
      ownerId:owner,
      hp:defeated?0:39,
      maxHp:39,
      defeated:defeated,
      victorious:victorious,
      showHpGauge:false,
      size:150,
    ),
  ),
);

void main(){
  test('AF-M3.9 locks the restrained victory contract',(){
    final contract=tiyanakAnimationContracts[TiyanakAnimationState.victory]!;
    expect(contract.duration,const Duration(milliseconds:1800));
    expect(contract.frameCount,5);

    final still=sampleTiyanakMotion(
      TiyanakAnimationState.victory,.20,facesRight:true,
    );
    expect(still.x,0);
    expect(still.y,0);
    final acknowledgement=sampleTiyanakMotion(
      TiyanakAnimationState.victory,.62,facesRight:true,
    );
    expect(acknowledgement.y,lessThan(0));
    expect(acknowledgement.rotation,isNot(0));
  });

  test('Court uses the authoritative winner and excludes defeated Beings',(){
    final court=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(court,contains('winnerPlayerId:_liveMatch?.winnerPlayerId'));
    expect(
      court,
      contains(
        'victorious:winnerPlayerId==being.ownerId &&\n'
        '                                  !being.isDefeated',
      ),
    );
  });

  testWidgets('both directional winners enter victory stillness',(tester)async{
    for(final owner in ['player_a','player_b']){
      await tester.pumpWidget(_figure(owner:owner,victorious:false));
      await tester.pumpWidget(_figure(owner:owner,victorious:true));
      await tester.pump(const Duration(milliseconds:720));
      expect(find.byKey(tiyanakVictoryEffectKey),findsOneWidget);
      await tester.pumpWidget(const SizedBox());
    }
  });

  testWidgets('defeat overrides victory and Reduce Motion removes travel',(
    tester,
  )async{
    await tester.pumpWidget(
      _figure(owner:'player_a',victorious:true,defeated:true),
    );
    expect(find.byKey(tiyanakVictoryEffectKey),findsNothing);

    await tester.pumpWidget(
      _figure(owner:'player_a',victorious:false,reduceMotion:true),
    );
    await tester.pumpWidget(
      _figure(owner:'player_a',victorious:true,reduceMotion:true),
    );
    await tester.pump();
    expect(find.byKey(tiyanakVictoryEffectKey),findsNothing);
    expect(tester.hasRunningAnimations,isFalse);
  });
}

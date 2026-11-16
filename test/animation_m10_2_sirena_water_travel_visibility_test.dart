import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/being_battle_art.dart';
import 'package:pisonet_adventures/features/dula/presentation/sirena_animation_runtime.dart';

void main() {
  testWidgets('Water Travel pose remains visible beyond Court translation',(
    tester,
  ) async {
    Widget figure({required int pulse,required bool waterTravel})=>MaterialApp(
      home:Scaffold(
        body:BeingBattleFigure(
          beingId:'sirena',
          ownerId:'player_a',
          hp:100,
          maxHp:100,
          movePulse:pulse,
          waterTravelActive:waterTravel,
        ),
      ),
    );

    await tester.pumpWidget(figure(pulse:0,waterTravel:false));
    await tester.pumpWidget(figure(pulse:1,waterTravel:true));
    await tester.pump(const Duration(milliseconds:720));

    expect(find.byKey(sirenaWaterTravelPoseKey),findsOneWidget);
    expect(
      sirenaAnimationContracts[SirenaAnimationState.waterTravel]!.duration,
      const Duration(milliseconds:1040),
    );
  });

  test('Court routes Water Travel for local, AI, and Local/Wi-Fi movement',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source,contains('networkUsesWaterTravel'));
    expect(source,contains('aiUsesWaterTravel'));
    expect(source,contains('usesWaterTravel=originHex!=null'));
    expect(source,contains('sirenaWaterTravelInstanceIds'));
    expect(source,contains('waterTravel:networkUsesWaterTravel'));
    expect(source,contains('waterTravel:aiUsesWaterTravel'));
    expect(source,contains('waterTravel:usesWaterTravel'));
  });
}

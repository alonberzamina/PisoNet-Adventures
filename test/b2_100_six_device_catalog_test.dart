import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/summoning_device_assignment.dart';

void main(){
  test('B2.100 catalog contains three gauntlets and three Angkol bags',(){
    expect(SummoningDeviceStyle.values.length,6);
    expect(SummoningDeviceStyle.values.where((style)=>style.isGauntlet).length,3);
    expect(SummoningDeviceStyle.values.where((style)=>!style.isGauntlet).length,3);
  });

  test('B2.100 every approved device is reachable by automatic assignment',(){
    final reached=<SummoningDeviceStyle>{};
    for(var court=0;court<128;court++){
      for(final player in const ['player_a','player_b']){
        reached.add(SummoningDeviceAssignment.forPlayer(
          courtId:'court_$court',
          playerId:player,
        ));
      }
    }
    expect(reached,containsAll(SummoningDeviceStyle.values));
  });

  test('B2.100 explicit player selection overrides automatic assignment',(){
    for(final style in SummoningDeviceStyle.values){
      expect(
        SummoningDeviceAssignment.forPlayer(
          courtId:'court_siquijor',
          playerId:'player_a',
          selectedStyle:style,
        ),
        style,
      );
    }
  });

  test('B2.100 screen maps the three gauntlets to distinct assets',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source,contains('tribal_woven.png'));
    expect(source,contains('tribal_gilded.png'));
    expect(source,contains('tribal_steel.png'));
    expect(source,contains('mayaSummoningDevice'));
    expect(source,contains('diegoSummoningDevice'));
  });
}

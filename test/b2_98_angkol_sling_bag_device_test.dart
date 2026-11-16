import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/summoning_device_assignment.dart';

void main(){
  test('B2.98 device assignment is deterministic for match resume',(){
    final first=SummoningDeviceAssignment.forPlayer(
      courtId:'court_biringan',
      playerId:'player_a',
    );
    final resumed=SummoningDeviceAssignment.forPlayer(
      courtId:'court_biringan',
      playerId:'player_a',
    );
    expect(resumed,first);
  });

  test('B2.98 all three Angkol styles are reachable',(){
    final styles=<SummoningDeviceStyle>{};
    for(var court=0;court<64;court++){
      for(final player in const ['player_a','player_b']){
        styles.add(SummoningDeviceAssignment.forPlayer(
          courtId:'court_$court',
          playerId:player,
        ));
      }
    }
    expect(styles.contains(SummoningDeviceStyle.angkolHeirloom),isTrue);
    expect(styles.contains(SummoningDeviceStyle.angkolNightHunter),isTrue);
    expect(styles.contains(SummoningDeviceStyle.angkolBaleteGuardian),isTrue);
  });

  test('B2.98 receiver uses production assets and persistent integrity pieces',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains('angkol_heirloom.png'),isTrue);
    expect(source.contains('angkol_night_hunter.png'),isTrue);
    expect(source.contains('angkol_balete_guardian.png'),isTrue);
    expect(source.contains('if(!deviceStyle.isGauntlet)'),isTrue);
    expect(source.contains('final mounts=<Offset>['),isTrue);
    expect(source.contains('final metalA=switch(deviceStyle)'),isTrue);
    expect(source.contains('final metalB=switch(deviceStyle)'),isTrue);
  });
}

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  test('B2.61 Court 01 contains five ordered biomes and 30-hex addressing',(){
    final court=CourtRegistry.siquijorCourt01;
    expect(court.id,'siquijor_01');
    expect(court.zones.map((zone)=>zone.position).toList(), equals(const [
      CourtZonePosition.homeA,CourtZonePosition.nearA,CourtZonePosition.center,
      CourtZonePosition.nearB,CourtZonePosition.homeB,
    ]));
    expect(court.zones.map((zone)=>zone.biome).toList(), equals(const [
      CourtBiome.village,CourtBiome.forest,CourtBiome.clearing,CourtBiome.coast,CourtBiome.water,
    ]));
    expect(court.playableHexCount,30);

    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains('class _SeamlessSiquijorCourt'),isTrue);
    expect(source.contains('index*6+local'),isTrue);
    expect(source.contains('const overlap=118.0'),isTrue);
  });
}

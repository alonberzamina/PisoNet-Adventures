import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  test('B2.65 uses the approved Davao Court sequence',(){
    final zones=CourtRegistry.davaoCourt02.zones;
    expect(zones.map((z)=>z.position),[
      CourtZonePosition.homeA,CourtZonePosition.nearA,CourtZonePosition.center,CourtZonePosition.nearB,CourtZonePosition.homeB,
    ]);
    expect(zones.map((z)=>z.environmentLabel),[
      'TROPICAL RAINFOREST','MOUNTAIN SETTLEMENT','MOUNTAIN LAKE','VOLCANIC CLEARING','HIGH FOREST',
    ]);
    expect(zones.map((z)=>z.biome),[
      CourtBiome.forest,CourtBiome.village,CourtBiome.water,CourtBiome.clearing,CourtBiome.forest,
    ]);
  });

  test('B2.65 keeps freshwater and settlement terrain behavior',(){
    final zones=CourtRegistry.davaoCourt02.zones;
    expect(zones[1].terrainTags,{CourtTerrainTag.village});
    expect(zones[2].terrainTags.contains(CourtTerrainTag.water),isTrue);
    expect(zones[2].terrainTags.contains(CourtTerrainTag.aquatic),isTrue);
    expect(zones[2].terrainTags.contains(CourtTerrainTag.ocean),isFalse);
    expect(zones[3].terrainTags,{CourtTerrainTag.clearing});
  });
}

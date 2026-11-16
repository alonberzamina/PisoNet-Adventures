import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  test('B2.61 registers Siquijor Court 01 as five six-hex zones',(){
    final court=CourtRegistry.byId(CourtRegistry.defaultCourtId);
    expect(court.id,'siquijor_01');
    expect(court.zones.length,5);
    expect(court.playableHexCount,30);
    expect(court.zones.map((z)=>z.position),[
      CourtZonePosition.homeA,CourtZonePosition.nearA,CourtZonePosition.center,CourtZonePosition.nearB,CourtZonePosition.homeB,
    ]);
    expect(court.zones.map((z)=>z.biome),[
      CourtBiome.village,CourtBiome.forest,CourtBiome.clearing,CourtBiome.coast,CourtBiome.water,
    ]);
  });

  test('B2.61 aquatic terrain tags are data-driven',(){
    final court=CourtRegistry.siquijorCourt01;
    expect(court.zones[3].terrainTags.contains(CourtTerrainTag.aquatic),isTrue);
    expect(court.zones[4].terrainTags.contains(CourtTerrainTag.ocean),isTrue);
  });
}

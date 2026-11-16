import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  test('B2.62 registers Davao Court 02 as five six-hex zones',(){
    final court=CourtRegistry.byId('davao_02');
    expect(court.id,'davao_02');
    expect(court.location,'Davao');
    expect(court.name,'Court 02');
    expect(court.zones.length,5);
    expect(court.playableHexCount,30);
    expect(court.zones.map((z)=>z.position),[
      CourtZonePosition.homeA,CourtZonePosition.nearA,CourtZonePosition.center,CourtZonePosition.nearB,CourtZonePosition.homeB,
    ]);
    expect(court.zones.map((z)=>z.biome),[
      CourtBiome.forest,CourtBiome.village,CourtBiome.water,CourtBiome.clearing,CourtBiome.forest,
    ]);
  });

  test('B2.62 exposes approved Davao environment labels and affinity tags',(){
    final zones=CourtRegistry.davaoCourt02.zones;
    expect(zones.map((z)=>z.environmentLabel),[
      'TROPICAL RAINFOREST','MOUNTAIN SETTLEMENT','MOUNTAIN LAKE','VOLCANIC CLEARING','HIGH FOREST',
    ]);
    expect(zones[0].terrainTags,{CourtTerrainTag.forest});
    expect(zones[1].terrainTags,{CourtTerrainTag.village});
    expect(zones[2].terrainTags.contains(CourtTerrainTag.aquatic),isTrue);
    expect(zones[2].terrainTags.contains(CourtTerrainTag.ocean),isFalse);
    expect(zones[3].terrainTags,{CourtTerrainTag.clearing});
    expect(zones[4].terrainTags,{CourtTerrainTag.forest});
  });

  test('B2.62 keeps Siquijor default and unknown-id fallback protected',(){
    expect(CourtRegistry.defaultCourtId,'siquijor_01');
    expect(CourtRegistry.courts.map((court)=>court.id),containsAllInOrder(['siquijor_01','davao_02']));
    expect(CourtRegistry.byId('unknown').id,'siquijor_01');
  });

  test('B2.62 wires location-specific Davao presentation without coral',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('LaikaAmbientDirector.profileFor(courtDefinition)'),isTrue);
    expect(source.contains('class _DavaoIdentityLayer'),isTrue);
    expect(source.contains('MOUNTAIN LAKE'),isFalse); // label remains registry data, not hard-coded presentation.
    expect(source.contains('isDavao ? ['),isTrue);
  });
}

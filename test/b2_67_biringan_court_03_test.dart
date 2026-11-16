import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';

void main(){
  test('B2.67 registers the approved Biringan Court 03 sequence',(){
    final court=CourtRegistry.byId('biringan_03');
    expect(court.location,'Biringan');
    expect(court.name,'Court 03');
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'ANCIENT BALETE FOREST',
      'VANISHING ROAD',
      'HIDDEN CITY',
      'MIRROR RIVER',
      'VANISHING CEMETERY',
    ]);
    expect(court.zones.map((zone)=>zone.biome),[
      CourtBiome.forest,
      CourtBiome.village,
      CourtBiome.clearing,
      CourtBiome.water,
      CourtBiome.cemetery,
    ]);
  });

  test('B2.67 Biringan has one Forest and no Coast',(){
    final biomes=CourtRegistry.biringanCourt03.zones.map((zone)=>zone.biome);
    expect(biomes.where((biome)=>biome==CourtBiome.forest).length,1);
    expect(biomes.contains(CourtBiome.coast),isFalse);
  });

  test('B2.67 wires distinct code-painted Biringan presentation',(){
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isBiringan=visualProfile.family==CourtVisualFamily.biringan'),isTrue);
    expect(source.contains('class _BiringanIdentityLayer'),isTrue);
    expect(source.contains('class _BiringanIdentityPainter'),isTrue);
    expect(source.contains('class _BiringanFrontAccentPainter'),isTrue);
    expect(source.contains('Duration(seconds:12)'),isTrue);
  });

  test('B2.67 preserves earlier Court identities and default',(){
    expect(CourtRegistry.defaultCourtId,'siquijor_01');
    expect(CourtRegistry.courts.map((court)=>court.id),[
      'siquijor_01','davao_02','biringan_03','mount_banahaw_04','balete_drive_05','intramuros_06','mount_makiling_07','panay_08','camiguin_09','baguio_cordillera_10','palawan_11','agusan_marsh_12','mayon_albay_13','cebu_14',
    ]);
  });
}

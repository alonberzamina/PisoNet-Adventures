import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Mount Banahaw is production Court 04 in canonical zone order',(){
    final court=BibayCourtManifest.mountBanahawCourt04;
    expect(court.id,'mount_banahaw_04');
    expect(court.name,'Court 04');
    expect(court.location,'Mount Banahaw');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'PILGRIM FOOTHILL SETTLEMENT',
      'BANAHAW RAINFOREST',
      'ECHOING MOUNTAIN CAVERN',
      'HIDDEN MOUNTAIN SPRING',
      'CLOUD-FOREST SUMMIT',
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Banahaw exercises exact approved multi-affinity contracts',(){
    final zones=BibayCourtManifest.mountBanahawCourt04.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.village},
      {AffinityType.forest,AffinityType.mountain},
      {AffinityType.cavern,AffinityType.mountain},
      {AffinityType.water,AffinityType.enchanted},
      {AffinityType.forest,AffinityType.mountain,AffinityType.enchanted},
    ]);
    expect(zones.map((zone)=>zone.affinity),[
      CourtAffinity.village,CourtAffinity.forest,CourtAffinity.cavern,
      CourtAffinity.water,CourtAffinity.forest,
    ]);
    expect(zones.expand((zone)=>zone.terrainTags).contains(CourtTerrainTag.coast),isFalse);
  });

  test('Banahaw has a dedicated visual family and all five ambient accents',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.mountBanahawCourt04);
    expect(profile,CourtVisualRegistry.banahaw);
    expect(profile.family,CourtVisualFamily.banahaw);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isBanahaw=visualProfile.family==CourtVisualFamily.banahaw'),isTrue);
    expect(source.contains('class _BanahawIdentityPainter'),isTrue);
    expect(source.contains('class _BanahawFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='mount_banahaw_04'"),isFalse);
  });

  test('Court 04 is promoted once while the fourteen-Court roadmap remains complete',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('mount_banahaw_04'),isNull);
    expect(BibayCourtManifest.dulaCourts.map((court)=>court.id),[
      'siquijor_01','davao_02','biringan_03','mount_banahaw_04','balete_drive_05','intramuros_06','mount_makiling_07','panay_08','camiguin_09','baguio_cordillera_10','palawan_11','agusan_marsh_12','mayon_albay_13','cebu_14',
    ]);
  });

  test('Banahaw lore keeps invented Enchanted spaces culturally bounded',(){
    final lore=BibayCourtManifest.mountBanahawCourt04.shortLore.toLowerCase();
    expect(lore,contains('project canon'));
    expect(lore,contains('not claims'));
    expect(lore,contains('living sacred practices'));
  });
}

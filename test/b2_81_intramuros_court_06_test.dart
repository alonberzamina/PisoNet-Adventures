import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Intramuros is production Court 06 in canonical zone order',(){
    final court=BibayCourtManifest.intramurosCourt06;
    expect(court.id,'intramuros_06');
    expect(court.name,'Court 06');
    expect(court.location,'Intramuros');
    expect(court.region,'City of Manila, NCR');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'PLAZA SAN LUIS QUARTER','BALUARTE GARDEN','PLAZA ROMA',
      'FORT SANTIAGO VAULTS','PASIG RIVER RAMPART',
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Intramuros uses exact approved Urban combinations',(){
    final zones=BibayCourtManifest.intramurosCourt06.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.urban,AffinityType.village},
      {AffinityType.urban,AffinityType.forest},
      {AffinityType.urban,AffinityType.clearing},
      {AffinityType.urban,AffinityType.cavern},
      {AffinityType.urban,AffinityType.water},
    ]);
    expect(zones.every((zone)=>zone.terrainTags.contains(CourtTerrainTag.urban)),isTrue);
    expect(zones.expand((zone)=>zone.terrainTags).contains(CourtTerrainTag.enchanted),isFalse);
  });

  test('Intramuros has dedicated profile-driven reduced-motion visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.intramurosCourt06);
    expect(profile,CourtVisualRegistry.intramuros);
    expect(profile.family,CourtVisualFamily.intramuros);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isIntramuros=visualProfile.family==CourtVisualFamily.intramuros'),isTrue);
    expect(source.contains('class _IntramurosIdentityPainter'),isTrue);
    expect(source.contains('class _IntramurosFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='intramuros_06'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 06 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('intramuros_06'),isNull);
    expect(BibayCourtManifest.dulaCourts.map((court)=>court.id),[
      'siquijor_01','davao_02','biringan_03','mount_banahaw_04',
      'balete_drive_05','intramuros_06','mount_makiling_07','panay_08','camiguin_09','baguio_cordillera_10','palawan_11','agusan_marsh_12','mayon_albay_13','cebu_14',
    ]);
  });

  test('Intramuros lore protects memorial and living heritage boundaries',(){
    final lore=BibayCourtManifest.intramurosCourt06.shortLore.toLowerCase();
    expect(lore,contains('maynila'));
    expect(lore,contains('memorials'));
    expect(lore,contains('shrines'));
    expect(lore,contains('living religious heritage'));
    expect(lore,contains('never supernatural objects'));
  });
}

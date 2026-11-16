import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Cebu is production Court 14 in exact approved order',(){
    final court=BibayCourtManifest.cebuCourt14;
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'BOJO MANGROVE RIVER','KAWASAN RIVER CANYON','CEBU URBAN DISTRICT',
      'MANTALONGON HIGHLAND RIDGE','CENTRAL CEBU PROTECTED FOREST',
    ]);
    expect(court.zones.map((zone)=>zone.biome),[
      CourtBiome.water,CourtBiome.water,CourtBiome.village,CourtBiome.clearing,CourtBiome.forest,
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });
  test('Cebu affinities align with visuals and contain no Coast',(){
    final zones=BibayCourtManifest.cebuCourt14.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.water,AffinityType.wetland,AffinityType.forest},
      {AffinityType.water,AffinityType.mountain},
      {AffinityType.urban,AffinityType.village},
      {AffinityType.clearing,AffinityType.mountain},
      {AffinityType.forest,AffinityType.mountain},
    ]);
    expect(zones.any((zone)=>zone.effectiveAffinities.contains(AffinityType.coast)),isFalse);
  });
  test('Cebu has a profile-driven established visual route',(){
    expect(LaikaAmbientDirector.profileFor(BibayCourtManifest.cebuCourt14),CourtVisualRegistry.cebu);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isCebu=visualProfile.family==CourtVisualFamily.cebu'),isTrue);
    expect(source.contains("courtDefinition.id=='cebu_14'"),isFalse);
  });
  test('all fourteen Courts are production-ready',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts,isEmpty);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('cebu_14'),isNull);
    expect(BibayCourtManifest.dulaCourts.last.id,'cebu_14');
  });
}

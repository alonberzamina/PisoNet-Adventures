import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Palawan is production Court 11 in approved order',(){
    final court=BibayCourtManifest.palawanCourt11;
    expect(court.id,'palawan_11');
    expect(court.name,'Court 11');
    expect(court.location,'Palawan');
    expect(court.productionReady,isTrue);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'MONTANE FOREST','LOWLAND RAINFOREST','LIMESTONE KARST CLEARING',
      'SUBTERRANEAN RIVER CAVERN','MANGROVE ESTUARY',
    ]);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
  });

  test('Court 11 has no Coast or Village biome or affinity',(){
    final zones=BibayCourtManifest.palawanCourt11.zones;
    expect(zones.any((zone)=>zone.biome==CourtBiome.coast || zone.biome==CourtBiome.village),isFalse);
    expect(zones.any((zone)=>zone.effectiveAffinities.contains(AffinityType.coast)),isFalse);
    expect(zones.any((zone)=>zone.effectiveAffinities.contains(AffinityType.village)),isFalse);
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.mountain,AffinityType.forest},
      {AffinityType.forest},
      {AffinityType.clearing,AffinityType.mountain},
      {AffinityType.cavern,AffinityType.water},
      {AffinityType.water,AffinityType.forest},
    ]);
  });

  test('Palawan visual profile provides restrained motion for every zone',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.palawanCourt11);
    expect(profile,CourtVisualRegistry.palawan);
    expect(profile.family,CourtVisualFamily.palawan);
    expect(profile.effects.map((effect)=>effect.zone).toSet(),CourtZonePosition.values.toSet());
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isPalawan=visualProfile.family==CourtVisualFamily.palawan'),isTrue);
    expect(source.contains("courtDefinition.id=='palawan_11'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 11 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('palawan_11'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(10).id,'palawan_11');
  });

  test('Palawan lore protects natural, archaeological, and living heritage',(){
    final lore=BibayCourtManifest.palawanCourt11.shortLore.toLowerCase();
    expect(lore,contains('fictional geographic composite'));
    expect(lore,contains('not a literal travel route'));
    expect(lore,contains('protected wildlife'));
    expect(lore,contains('tabon cave'));
    expect(lore,contains('ancestral burials'));
    expect(lore,contains('indigenous sacred places'));
    expect(lore,contains('excluded from combat'));
  });
}

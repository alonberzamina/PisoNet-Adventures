import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/core/enums/being_role.dart';
import 'package:pisonet_adventures/core/enums/biome_type.dart';
import 'package:pisonet_adventures/core/models/being.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

Being wetlandWaterBeing()=>const Being(
  id:'wetland_water_test',name:'Wetland Water Test',originalLocation:'Test',
  role:BeingRole.control,primaryBiome:BiomeType.water,
  affinities:<AffinityType>{AffinityType.water,AffinityType.wetland},
  chargeCost:1,traits:<String>[],
);

void main(){
  test('Agusan Marsh is production Court 12 in approved order',(){
    final court=BibayCourtManifest.agusanMarshCourt12;
    expect(court.id,'agusan_marsh_12');
    expect(court.name,'Court 12');
    expect(court.location,'Agusan Marsh');
    expect(court.productionReady,isTrue);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'KALANIPAWAN FLOODED FOREST','CAIMPUGAN PEAT SWAMP',
      'HERBACEOUS FLOODPLAIN','BIDIRECTIONAL MARSH CREEK','CLEAR OXBOW LAKE',
    ]);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
  });

  test('Court 12 is water-dominant and contains no Coast',(){
    final zones=BibayCourtManifest.agusanMarshCourt12.zones;
    expect(zones.where((zone)=>zone.biome==CourtBiome.water).length,4);
    expect(zones.every((zone)=>zone.effectiveAffinities.contains(AffinityType.water)),isTrue);
    expect(zones.every((zone)=>zone.effectiveAffinities.contains(AffinityType.wetland)),isTrue);
    expect(zones.any((zone)=>zone.biome==CourtBiome.coast),isFalse);
    expect(zones.any((zone)=>zone.effectiveAffinities.contains(AffinityType.coast)),isFalse);
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.water,AffinityType.wetland,AffinityType.forest},
      {AffinityType.water,AffinityType.wetland},
      {AffinityType.clearing,AffinityType.wetland,AffinityType.water},
      {AffinityType.water,AffinityType.wetland},
      {AffinityType.water,AffinityType.wetland},
    ]);
  });

  test('Wetland is independent and affinity matching remains one boolean event',(){
    expect(AffinityType.wetland.legacyBiomeType,isNull);
    final zone=BibayCourtManifest.agusanMarshCourt12.zones.first;
    final result=DudayAffinityResolver.matchesAffinities(
      being:wetlandWaterBeing(),affinities:zone.effectiveAffinities,
    );
    expect(result,isTrue);
    expect(result,isA<bool>());
  });

  test('Agusan has profile-driven freshwater wetland visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.agusanMarshCourt12);
    expect(profile,CourtVisualRegistry.agusanMarsh);
    expect(profile.family,CourtVisualFamily.agusanMarsh);
    expect(profile.effects.map((effect)=>effect.zone).toSet(),CourtZonePosition.values.toSet());
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isAgusanMarsh=visualProfile.family==CourtVisualFamily.agusanMarsh'),isTrue);
    expect(source.contains('class _AgusanMarshIdentityPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='agusan_marsh_12'"),isFalse);
  });

  test('Court 12 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('agusan_marsh_12'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(11).id,'agusan_marsh_12');
  });

  test('Agusan lore protects ecosystems and living communities',(){
    final lore=BibayCourtManifest.agusanMarshCourt12.shortLore.toLowerCase();
    expect(lore,contains('fictional freshwater-wetland composite'));
    expect(lore,contains('not a literal route'));
    expect(lore,contains('protected wildlife'));
    expect(lore,contains('peat'));
    expect(lore,contains('manobo communities'));
    expect(lore,contains('ancestral domains'));
    expect(lore,contains('excluded from fantasy treatment'));
  });
}

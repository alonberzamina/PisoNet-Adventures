import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Camiguin is production Court 09 in canonical zone order',(){
    final court=BibayCourtManifest.camiguinCourt09;
    expect(court.id,'camiguin_09');
    expect(court.name,'Court 09');
    expect(court.location,'Camiguin');
    expect(court.region,'Northern Mindanao');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'MAMBAJAO FOOTHILL VILLAGE','SUNKEN CEMETERY',
      'KATIBAWASAN FALLS','HIBOK-HIBOK CRATER','TIMPOONG MOSSY FOREST',
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Camiguin uses every established visual biome exactly once',(){
    final zones=BibayCourtManifest.camiguinCourt09.zones;
    expect(zones.map((zone)=>zone.biome),[
      CourtBiome.village,CourtBiome.cemetery,CourtBiome.water,
      CourtBiome.clearing,CourtBiome.forest,
    ]);
  });

  test('Camiguin uses the approved island-volcano affinities',(){
    final zones=BibayCourtManifest.camiguinCourt09.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.village,AffinityType.mountain},
      {AffinityType.enchanted,AffinityType.water},
      {AffinityType.water,AffinityType.forest},
      {AffinityType.clearing,AffinityType.mountain,AffinityType.volcanic},
      {AffinityType.forest,AffinityType.mountain,AffinityType.enchanted},
    ]);
    expect(zones.where((zone)=>zone.effectiveAffinities.contains(AffinityType.enchanted)).length,2);
  });

  test('Camiguin has dedicated profile-driven reduced-motion visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.camiguinCourt09);
    expect(profile,CourtVisualRegistry.camiguin);
    expect(profile.family,CourtVisualFamily.camiguin);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    expect(profile.effects.every((effect)=>effect.reducedMotionSafe),isTrue);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isCamiguin=visualProfile.family==CourtVisualFamily.camiguin'),isTrue);
    expect(source.contains('class _CamiguinIdentityPainter'),isTrue);
    expect(source.contains('class _CamiguinFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='camiguin_09'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 09 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('camiguin_09'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(8).id,'camiguin_09');
  });

  test('Camiguin lore protects heritage, ecology, and disaster memory',(){
    final lore=BibayCourtManifest.camiguinCourt09.shortLore.toLowerCase();
    expect(lore,contains('project canon'));
    expect(lore,contains('sunken cemetery'));
    expect(lore,contains('memorials'));
    expect(lore,contains('endemic wildlife'));
    expect(lore,contains('excluded from supernatural effects'));
    expect(lore,contains('never reenacts deadly eruptions'));
  });
}

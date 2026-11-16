import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Panay is production Court 08 in canonical zone order',(){
    final court=BibayCourtManifest.panayCourt08;
    expect(court.id,'panay_08');
    expect(court.name,'Court 08');
    expect(court.location,'Panay');
    expect(court.region,'Western Visayas');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'ANTIQUE HIGHLAND RICE FIELDS','BUGANG RIVER HEADWATERS',
      'CENTRAL PANAY MOUNTAIN PASS','BULABOG PUTIAN FOREST CAVERNS',
      'MADJA-AS CLOUD RIDGE',
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Panay uses the approved tactical affinity sequence',(){
    final zones=BibayCourtManifest.panayCourt08.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.village,AffinityType.wetland,AffinityType.mountain},
      {AffinityType.water,AffinityType.forest},
      {AffinityType.clearing,AffinityType.mountain},
      {AffinityType.forest,AffinityType.cavern},
      {AffinityType.mountain,AffinityType.enchanted},
    ]);
    expect(zones.where((zone)=>zone.effectiveAffinities.contains(AffinityType.cavern)).single.position,CourtZonePosition.nearB);
    expect(zones.where((zone)=>zone.effectiveAffinities.contains(AffinityType.enchanted)).single.position,CourtZonePosition.homeB);
  });

  test('Panay has dedicated profile-driven reduced-motion visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.panayCourt08);
    expect(profile,CourtVisualRegistry.panay);
    expect(profile.family,CourtVisualFamily.panay);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    expect(profile.effects.every((effect)=>effect.reducedMotionSafe),isTrue);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isPanay=visualProfile.family==CourtVisualFamily.panay'),isTrue);
    expect(source.contains('class _PanayIdentityPainter'),isTrue);
    expect(source.contains('class _PanayFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='panay_08'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 08 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('panay_08'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(7).id,'panay_08');
  });

  test('Panay lore protects living culture and natural heritage',(){
    final lore=BibayCourtManifest.panayCourt08.shortLore.toLowerCase();
    expect(lore,contains('composite traversal'));
    expect(lore,contains('project canon'));
    expect(lore,contains('not a factual claim'));
    expect(lore,contains('hinilawod'));
    expect(lore,contains('never generic monsters'));
    expect(lore,contains('destructible scenery'));
  });
}

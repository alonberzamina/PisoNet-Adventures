import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Baguio and Cordillera is production Court 10 in reversed order',(){
    final court=BibayCourtManifest.baguioCordilleraCourt10;
    expect(court.id,'baguio_cordillera_10');
    expect(court.name,'Court 10');
    expect(court.location,'Baguio and the Cordillera');
    expect(court.region,'Cordillera Administrative Region');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'CORDILLERA RICE TERRACES','APAYAO LIMESTONE CAVERN',
      'CORDILLERA RIDGE PASS','BUSOL PINE WATERSHED',
      'BAGUIO HIGHLAND DISTRICT',
    ]);
    expect(court.zones.first.position,CourtZonePosition.homeA);
    expect(court.zones.last.position,CourtZonePosition.homeB);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Court 10 uses the exact approved affinities with no Enchanted zone',(){
    final zones=BibayCourtManifest.baguioCordilleraCourt10.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.village,AffinityType.wetland,AffinityType.mountain},
      {AffinityType.cavern,AffinityType.mountain},
      {AffinityType.clearing,AffinityType.mountain},
      {AffinityType.forest,AffinityType.mountain},
      {AffinityType.urban,AffinityType.village},
    ]);
    expect(zones.any((zone)=>zone.effectiveAffinities.contains(AffinityType.enchanted)),isFalse);
    expect(zones.expand((zone)=>zone.terrainTags).contains(CourtTerrainTag.enchanted),isFalse);
  });

  test('Court 10 has dedicated profile-driven reduced-motion visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.baguioCordilleraCourt10);
    expect(profile,CourtVisualRegistry.baguioCordillera);
    expect(profile.family,CourtVisualFamily.baguioCordillera);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    expect(profile.effects.every((effect)=>effect.reducedMotionSafe),isTrue);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isBaguioCordillera=visualProfile.family==CourtVisualFamily.baguioCordillera'),isTrue);
    expect(source.contains('class _BaguioCordilleraIdentityPainter'),isTrue);
    expect(source.contains('class _BaguioCordilleraFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='baguio_cordillera_10'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 10 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('baguio_cordillera_10'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(9).id,'baguio_cordillera_10');
  });

  test('Court 10 lore protects living culture and natural resources',(){
    final lore=BibayCourtManifest.baguioCordilleraCourt10.shortLore.toLowerCase();
    expect(lore,contains('fictional geographic composite'));
    expect(lore,contains('living indigenous beliefs'));
    expect(lore,contains('sacred landscapes'));
    expect(lore,contains('community-owned designs'));
    expect(lore,contains('never fantasy terrain'));
    expect(lore,contains('cave formations'));
    expect(lore,contains('protected scenery'));
  });
}

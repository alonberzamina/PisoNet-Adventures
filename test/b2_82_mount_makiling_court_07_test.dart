import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Mount Makiling is production Court 07 in canonical zone order',(){
    final court=BibayCourtManifest.mountMakilingCourt07;
    expect(court.id,'mount_makiling_07');
    expect(court.name,'Court 07');
    expect(court.location,'Mount Makiling');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'MAKILING BOTANIC GARDENS','FLATROCKS FOREST STREAM',
      'BOILING MUDSPRING','LOWER MONTANE RAINFOREST','MOSSY SUMMIT',
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Mount Makiling uses the approved ecological affinity gradient',(){
    final zones=BibayCourtManifest.mountMakilingCourt07.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.village,AffinityType.forest},
      {AffinityType.water,AffinityType.forest},
      {AffinityType.clearing,AffinityType.mountain},
      {AffinityType.forest,AffinityType.mountain},
      {AffinityType.mountain,AffinityType.enchanted},
    ]);
    expect(zones.where((zone)=>zone.effectiveAffinities.contains(AffinityType.enchanted)).single.position,CourtZonePosition.homeB);
  });

  test('Mount Makiling has dedicated reduced-motion-safe profile visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.mountMakilingCourt07);
    expect(profile,CourtVisualRegistry.mountMakiling);
    expect(profile.family,CourtVisualFamily.mountMakiling);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    expect(profile.effects.every((effect)=>effect.reducedMotionSafe),isTrue);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isMountMakiling=visualProfile.family==CourtVisualFamily.mountMakiling'),isTrue);
    expect(source.contains('class _MountMakilingIdentityPainter'),isTrue);
    expect(source.contains('class _MountMakilingFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='mount_makiling_07'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 07 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('mount_makiling_07'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(6).id,'mount_makiling_07');
  });

  test('Mount Makiling lore protects ecology and separates project fiction',(){
    final lore=BibayCourtManifest.mountMakilingCourt07.shortLore.toLowerCase();
    expect(lore,contains('protected forest reserve'));
    expect(lore,contains('project canon'));
    expect(lore,contains('not a factual claim'));
    expect(lore,contains('never loot'));
    expect(lore,contains('marked trails'));
  });
}

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Balete Drive is production Court 05 in canonical zone order',(){
    final court=BibayCourtManifest.baleteDriveCourt05;
    expect(court.id,'balete_drive_05');
    expect(court.name,'Court 05');
    expect(court.location,'Balete Drive');
    expect(court.region,'New Manila, Quezon City');
    expect(court.productionReady,isTrue);
    expect(court.playableHexCount,30);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'NEW MANILA RESIDENCES','OLD BALETE CORRIDOR','MIDNIGHT INTERSECTION',
      'REARVIEW BEND','VANISHING PASSENGER STOP',
    ]);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Balete Drive uses exact approved Urban combinations',(){
    final zones=BibayCourtManifest.baleteDriveCourt05.zones;
    expect(zones.map((zone)=>zone.effectiveAffinities),[
      {AffinityType.urban,AffinityType.village},
      {AffinityType.urban,AffinityType.forest},
      {AffinityType.urban,AffinityType.clearing},
      {AffinityType.urban,AffinityType.enchanted},
      {AffinityType.urban,AffinityType.village,AffinityType.enchanted},
    ]);
    expect(zones.every((zone)=>zone.terrainTags.contains(CourtTerrainTag.urban)),isTrue);
    expect(zones.expand((zone)=>zone.terrainTags).contains(CourtTerrainTag.coast),isFalse);
    expect(prototypeBeings.every((being)=>!being.effectiveAffinities.contains(AffinityType.urban)),isTrue);
  });

  test('Balete Drive has a dedicated visual family and restrained effects',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.baleteDriveCourt05);
    expect(profile,CourtVisualRegistry.baleteDrive);
    expect(profile.family,CourtVisualFamily.baleteDrive);
    expect(profile.effects.length,5);
    expect(profile.effects.map((effect)=>effect.zone),CourtZonePosition.values);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isBaleteDrive=visualProfile.family==CourtVisualFamily.baleteDrive'),isTrue);
    expect(source.contains('class _BaleteDriveIdentityPainter'),isTrue);
    expect(source.contains('class _BaleteDriveFrontAccentPainter'),isTrue);
    expect(source.contains("courtDefinition.id=='balete_drive_05'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
  });

  test('Court 05 is promoted exactly once in the fourteen-Court catalog',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('balete_drive_05'),isNull);
    expect(BibayCourtManifest.dulaCourts.map((court)=>court.id),[
      'siquijor_01','davao_02','biringan_03','mount_banahaw_04','balete_drive_05','intramuros_06','mount_makiling_07','panay_08','camiguin_09','baguio_cordillera_10','palawan_11','agusan_marsh_12','mayon_albay_13','cebu_14',
    ]);
  });

  test('Balete Drive lore separates the real road from project fiction',(){
    final lore=BibayCourtManifest.baleteDriveCourt05.shortLore.toLowerCase();
    expect(lore,contains('real quezon city road'));
    expect(lore,contains('urban legend'));
    expect(lore,contains('project canon'));
    expect(lore,contains('not claims'));
  });
}

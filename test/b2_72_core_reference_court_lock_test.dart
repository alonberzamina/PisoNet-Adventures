import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('approved Courts are validated production references',(){
    final courts=BibayCourtManifest.productionReferenceCourts.toList();
    expect(courts.map((court)=>court.id),[
      'siquijor_01','davao_02','biringan_03','mount_banahaw_04','balete_drive_05','intramuros_06','mount_makiling_07','panay_08','camiguin_09','baguio_cordillera_10','palawan_11','agusan_marsh_12','mayon_albay_13','cebu_14',
    ]);
    for(final court in courts){
      expect(BibayCourtManifest.validationIssues(court),isEmpty,
          reason:'${court.id} must remain internally aligned');
      expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
      expect(court.zones.map((zone)=>zone.id).toSet().length,5);
      expect(court.playableHexCount,30);
    }
  });

  test('stable zone IDs and approved visual variants are locked',(){
    expect(BibayCourtManifest.siquijorCourt01.zones.map((zone)=>[zone.id,zone.visualVariant]),[
      ['siquijor_01.home_a','island_village'],
      ['siquijor_01.near_a','tropical_forest'],
      ['siquijor_01.center','healing_clearing'],
      ['siquijor_01.near_b','limestone_coast'],
      ['siquijor_01.home_b','reef_ocean'],
    ]);
    expect(BibayCourtManifest.davaoCourt02.zones.map((zone)=>zone.visualVariant),[
      'tropical_rainforest','mountain_settlement','freshwater_lake',
      'volcanic_geyser_clearing','mossy_high_forest',
    ]);
    expect(BibayCourtManifest.biringanCourt03.zones.map((zone)=>zone.visualVariant),[
      'ancient_balete','vanishing_road','hidden_city','mirror_river','vanishing_cemetery',
    ]);
  });

  test('approved affinity and ambient zone contracts remain aligned',(){
    expect(BibayCourtManifest.davaoCourt02.zones.map((zone)=>zone.affinity),[
      CourtAffinity.forest,CourtAffinity.village,CourtAffinity.water,
      CourtAffinity.clearing,CourtAffinity.forest,
    ]);
    expect(BibayCourtManifest.biringanCourt03.zones.map((zone)=>zone.affinity),[
      CourtAffinity.forest,CourtAffinity.village,CourtAffinity.clearing,
      CourtAffinity.water,CourtAffinity.enchanted,
    ]);
    final davao=LaikaAmbientDirector.profileFor(BibayCourtManifest.davaoCourt02);
    expect(LaikaAmbientDirector.hasEffect(profile:davao,type:CourtAmbientEffectType.waterRipples,zone:CourtZonePosition.center),isTrue);
    expect(LaikaAmbientDirector.hasEffect(profile:davao,type:CourtAmbientEffectType.geyser,zone:CourtZonePosition.nearB),isTrue);
    final siquijor=LaikaAmbientDirector.profileFor(BibayCourtManifest.siquijorCourt01);
    expect(LaikaAmbientDirector.hasEffect(profile:siquijor,type:CourtAmbientEffectType.jumpingFish,zone:CourtZonePosition.homeB),isTrue);
  });

  test('production continues through the named Court services',(){
    final services=File('lib/features/dula/domain/pisonet_court_services.dart').readAsStringSync();
    final match=File('lib/features/dula/domain/dula_match_controller.dart').readAsStringSync();
    final renderer=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(services.contains('class BibayCourtManifest'),isTrue);
    expect(match.contains('DudayAffinityResolver.matches('),isTrue);
    expect(renderer.contains('LaikaAmbientDirector.profileFor('),isTrue);
  });
}

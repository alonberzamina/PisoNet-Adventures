import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';

void main(){
  test('approved Courts keep explicit affinities',(){
    expect(CourtRegistry.courts.map((court)=>court.id),[
      'siquijor_01','davao_02','biringan_03','mount_banahaw_04','balete_drive_05','intramuros_06','mount_makiling_07','panay_08','camiguin_09','baguio_cordillera_10','palawan_11','agusan_marsh_12','mayon_albay_13','cebu_14',
    ]);
    for(final court in CourtRegistry.courts){
      expect(court.zones.length,5);
      expect(court.playableHexCount,30);
      expect(court.zones.every((zone)=>zone.affinity.name.isNotEmpty),isTrue);
      expect(court.environmentRules.neutral,isTrue);
      expect(court.availableInDula,isTrue);
    }
  });

  test('B2.69 provides Suroy and hidden-location integration metadata',(){
    final biringan=CourtRegistry.biringanCourt03;
    expect(biringan.availableInSuroy,isTrue);
    expect(biringan.hiddenLocation,isTrue);
    expect(biringan.initiallyUnlocked,isFalse);
    expect(biringan.entryRequirementIds,['story.biringan.invitation']);
    expect(biringan.category,CourtCategory.hidden);
  });

  test('B2.69 registers typed ambient effects for approved animations',(){
    expect(CourtVisualRegistry.siquijor.hasEffect(
      CourtAmbientEffectType.jumpingFish,zone:CourtZonePosition.homeB,
    ),isTrue);
    expect(CourtVisualRegistry.davao.hasEffect(
      CourtAmbientEffectType.geyser,zone:CourtZonePosition.nearB,
    ),isTrue);
    expect(CourtVisualRegistry.biringan.hasEffect(
      CourtAmbientEffectType.swayingVines,zone:CourtZonePosition.homeA,
    ),isTrue);
    expect(CourtVisualRegistry.biringan.effects.length,5);
  });

  test('B2.69 presentation is profile-driven and reduced-motion ready',(){
    final source=File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();
    expect(source.contains('LaikaAmbientDirector.profileFor(courtDefinition)'),isTrue);
    expect(source.contains("courtDefinition.id=='davao_02'"),isFalse);
    expect(source.contains("courtDefinition.id=='biringan_03'"),isFalse);
    expect(source.contains('MediaQuery.disableAnimationsOf(context)'),isTrue);
    expect(source.contains('LaikaAmbientDirector.hasEffect('),isTrue);
  });
}

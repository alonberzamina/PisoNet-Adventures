import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/core/enums/being_role.dart';
import 'package:pisonet_adventures/core/enums/biome_type.dart';
import 'package:pisonet_adventures/core/models/being.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

Being affinityBeing(String id,AffinityType affinity)=>Being(
  id:id,name:id,originalLocation:'Test',role:BeingRole.control,
  primaryBiome:BiomeType.forest,affinities:<AffinityType>{affinity},
  chargeCost:1,traits:const <String>[],
);

CourtZoneDefinition multiZone({
  required CourtAffinity primary,
  required Set<AffinityType> affinities,
})=>CourtZoneDefinition(
  id:'test.zone',position:CourtZonePosition.center,label:'CENTER',
  biome:CourtBiome.clearing,affinity:primary,affinities:affinities,
  terrainTags:const <CourtTerrainTag>{CourtTerrainTag.clearing},
  visualVariant:'test_multi_affinity',
);

void main(){
  test('core affinity vocabulary includes approved expansion types',(){
    expect(AffinityType.values.map((affinity)=>affinity.name),[
      'village','forest','clearing','coast','water',
      'mountain','cavern','enchanted','urban','wetland','volcanic',
    ]);
  });

  test('existing Beings migrate without gaining expansion affinities',(){
    for(final being in prototypeBeings){
      expect(being.effectiveAffinities.contains(AffinityType.mountain),isFalse);
      expect(being.effectiveAffinities.contains(AffinityType.cavern),isFalse);
      expect(being.effectiveAffinities.contains(AffinityType.enchanted),isFalse);
      expect(being.effectiveAffinities.contains(AffinityType.urban),isFalse);
      expect(being.effectiveAffinities.contains(AffinityType.wetland),isFalse);
      expect(being.effectiveAffinities.contains(AffinityType.volcanic),isFalse);
    }
    final duwende=prototypeBeings.firstWhere((being)=>being.id=='duwende');
    expect(duwende.effectiveAffinities,{AffinityType.village,AffinityType.forest});
  });

  test('one zone can match legacy and expansion affinities',(){
    final zone=multiZone(
      primary:CourtAffinity.forest,
      affinities:<AffinityType>{
        AffinityType.forest,AffinityType.mountain,AffinityType.enchanted,
      },
    );
    final tikbalang=prototypeBeings.firstWhere((being)=>being.id=='tikbalang');
    final aswang=prototypeBeings.firstWhere((being)=>being.id=='aswang');
    expect(DudayAffinityResolver.matches(being:tikbalang,zone:zone),isTrue);
    expect(DudayAffinityResolver.matches(
      being:affinityBeing('mountain',AffinityType.mountain),zone:zone),isTrue);
    expect(DudayAffinityResolver.matches(
      being:affinityBeing('enchanted',AffinityType.enchanted),zone:zone),isTrue);
    expect(DudayAffinityResolver.matches(being:aswang,zone:zone),isFalse);
  });

  test('Cavern is independent from Forest visual biome',(){
    final zone=multiZone(
      primary:CourtAffinity.clearing,
      affinities:<AffinityType>{AffinityType.clearing,AffinityType.cavern},
    );
    expect(DudayAffinityResolver.matches(
      being:affinityBeing('cavern',AffinityType.cavern),zone:zone),isTrue);
    expect(DudayAffinityResolver.matches(
      being:affinityBeing('mountain',AffinityType.mountain),zone:zone),isFalse);
  });

  test('reference Court zones retain their currently approved affinities',(){
    for(final zone in BibayCourtManifest.siquijorCourt01.zones){
      expect(zone.affinities,isEmpty);
      expect(zone.effectiveAffinities,{zone.affinity.affinityType});
    }
    final biringan=BibayCourtManifest.biringanCourt03;
    for(final zone in biringan.zones.take(4)){
      expect(zone.affinities,isEmpty);
      expect(zone.effectiveAffinities,{zone.affinity.affinityType});
    }
    expect(biringan.zones[4].effectiveAffinities,{AffinityType.enchanted});
    expect(BibayCourtManifest.validationIssues(BibayCourtManifest.siquijorCourt01),isEmpty);
    expect(BibayCourtManifest.validationIssues(biringan),isEmpty);
    expect(BibayCourtManifest.davaoCourt02.zones[3].effectiveAffinities,
      {AffinityType.clearing,AffinityType.volcanic});
  });
}

import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/data/prototype_beings.dart';
import 'package:pisonet_adventures/features/dula/domain/court_definition.dart';
import 'package:pisonet_adventures/features/dula/domain/court_expansion_catalog.dart';
import 'package:pisonet_adventures/features/dula/domain/court_visual_profile.dart';
import 'package:pisonet_adventures/features/dula/domain/pisonet_court_services.dart';

void main(){
  test('Mayon and Albay is production Court 13 in approved order',(){
    final court=BibayCourtManifest.mayonAlbayCourt13;
    expect(court.id,'mayon_albay_13');
    expect(court.zones.map((zone)=>zone.environmentLabel),[
      'MASARAGA WATERSHED FOREST','MAYON FOOTHILL RICE FIELDS','MAYON BASALT LAVA FIELD',
      'LAHAR RIVER CHANNEL','SUMLANG LAKE WETLAND',
    ]);
    expect(court.zones.map((zone)=>zone.position),CourtZonePosition.values);
    expect(BibayCourtManifest.validationIssues(court),isEmpty);
  });

  test('Volcanic affinity is exact and does not migrate to existing Beings',(){
    final zones=BibayCourtManifest.mayonAlbayCourt13.zones;
    expect(zones[2].effectiveAffinities,{AffinityType.volcanic,AffinityType.clearing,AffinityType.mountain});
    expect(zones[3].effectiveAffinities,{AffinityType.volcanic,AffinityType.water});
    expect(zones[4].effectiveAffinities,{AffinityType.water,AffinityType.wetland});
    expect(prototypeBeings.every((being)=>!being.effectiveAffinities.contains(AffinityType.volcanic)),isTrue);
    expect(BibayCourtManifest.davaoCourt02.zones[3].effectiveAffinities,contains(AffinityType.volcanic));
    expect(BibayCourtManifest.camiguinCourt09.zones[3].effectiveAffinities,contains(AffinityType.volcanic));
    expect(BibayCourtManifest.mountMakilingCourt07.zones[2].effectiveAffinities.contains(AffinityType.volcanic),isFalse);
  });

  test('Court 13 has profile-driven established volcanic visuals',(){
    final profile=LaikaAmbientDirector.profileFor(BibayCourtManifest.mayonAlbayCourt13);
    expect(profile,CourtVisualRegistry.mayonAlbay);
    final source=File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source.contains('final isMayonAlbay=visualProfile.family==CourtVisualFamily.mayonAlbay'),isTrue);
    expect(source.contains("courtDefinition.id=='mayon_albay_13'"),isFalse);
  });

  test('Court 13 promotion leaves only Cebu planned',(){
    expect(BibayCourtManifest.courts.length,14);
    expect(BibayCourtManifest.plannedExpansionCourts.length,0);
    expect(BibayCourtManifest.catalogedCourtCount,14);
    expect(CourtExpansionCatalog.byId('mayon_albay_13'),isNull);
    expect(BibayCourtManifest.dulaCourts.elementAt(12).id,'mayon_albay_13');
  });

  test('Mayon lore preserves safety, disaster, and cultural boundaries',(){
    final lore=BibayCourtManifest.mayonAlbayCourt13.shortLore.toLowerCase();
    for(final phrase in ['not an accessible route','danger zones','evacuations','cagsawa ruins','daragang magayon','not generic powers']){
      expect(lore,contains(phrase));
    }
  });
}

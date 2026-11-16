import '../../../../core/models/being.dart';
import '../../../../core/enums/affinity_type.dart';
import 'court_definition.dart';
import 'court_expansion_catalog.dart';
import 'court_visual_profile.dart';

/// Canonical Court manifest facade used by selection, battle initialization,
/// rendering, and future Suroy discovery. Stable registries remain underneath
/// so saved IDs and historical tests retain compatibility.
class BibayCourtManifest {
  BibayCourtManifest._();

  static const defaultCourtId=CourtRegistry.defaultCourtId;
  static const courts=CourtRegistry.courts;
  static const siquijorCourt01=CourtRegistry.siquijorCourt01;
  static const davaoCourt02=CourtRegistry.davaoCourt02;
  static const biringanCourt03=CourtRegistry.biringanCourt03;
  static const mountBanahawCourt04=CourtRegistry.mountBanahawCourt04;
  static const baleteDriveCourt05=CourtRegistry.baleteDriveCourt05;
  static const intramurosCourt06=CourtRegistry.intramurosCourt06;
  static const mountMakilingCourt07=CourtRegistry.mountMakilingCourt07;
  static const panayCourt08=CourtRegistry.panayCourt08;
  static const camiguinCourt09=CourtRegistry.camiguinCourt09;
  static const baguioCordilleraCourt10=CourtRegistry.baguioCordilleraCourt10;
  static const palawanCourt11=CourtRegistry.palawanCourt11;
  static const agusanMarshCourt12=CourtRegistry.agusanMarshCourt12;
  static const mayonAlbayCourt13=CourtRegistry.mayonAlbayCourt13;
  static const cebuCourt14=CourtRegistry.cebuCourt14;
  static const siquijorHexCourt15=CourtRegistry.siquijorHexCourt15;
  static const davaoRegionCourt16=CourtRegistry.davaoRegionCourt16;
  static const biringanHexCourt17=CourtRegistry.biringanHexCourt17;
  static const plannedExpansionCourts=CourtExpansionCatalog.plannedCourts;

  static int get catalogedCourtCount=>courts.length+plannedExpansionCourts.length;

  static List<String> get catalogedCourtIds=>[
    ...courts.map((court)=>court.id),
    ...plannedExpansionCourts.map((court)=>court.id),
  ];

  static CourtDefinition byId(String id)=>CourtRegistry.byId(id);

  static Iterable<CourtDefinition> get dulaCourts=>
      courts.where((court)=>court.availableInDula && !court.developmentOnly);

  static Iterable<CourtDefinition> get devDulaCourts=>
      CourtRegistry.devCourts.where((court)=>court.availableInDula);

  static Iterable<CourtDefinition> get suroyCourts=>
      courts.where((court)=>court.availableInSuroy);

  /// Courts whose approved gameplay and visual contracts are locked as
  /// references for future locations.
  static Iterable<CourtDefinition> get productionReferenceCourts=>
      courts.where((court)=>court.productionReady);

  /// Returns actionable manifest problems without falling back to a different
  /// Court or visual profile. An empty list means the Court is internally
  /// consistent and safe to expose as a production reference.
  static List<String> validationIssues(CourtDefinition court){
    final issues=<String>[];
    if(court.zones.length!=CourtZonePosition.values.length){
      issues.add('Court must define exactly five ordered zones.');
    }
    if(court.playableHexCount!=30){
      issues.add('Court must expose exactly 30 playable hexes.');
    }
    if(!CourtVisualRegistry.containsId(court.visualProfileId)){
      issues.add('Court visualProfileId must resolve without fallback.');
    }

    final zoneIds=<String>{};
    for(var index=0;index<court.zones.length;index++){
      final zone=court.zones[index];
      if(index<CourtZonePosition.values.length &&
          zone.position!=CourtZonePosition.values[index]){
        issues.add('Zone ${zone.id} is not in canonical Court order.');
      }
      if(zone.id.isEmpty || !zone.id.startsWith('${court.id}.')){
        issues.add('Every zone needs a stable Court-scoped ID.');
      }
      if(!zoneIds.add(zone.id)){
        issues.add('Zone IDs must be unique within a Court.');
      }
      if(zone.visualVariant.trim().isEmpty){
        issues.add('Zone ${zone.id} needs an explicit visual variant.');
      }
      if(zone.playableHexCount!=6){
        issues.add('Zone ${zone.id} must preserve the six-hex layout.');
      }
      if(!zone.effectiveAffinities.contains(zone.affinity.affinityType)){
        issues.add('Zone ${zone.id} affinities must include its primary affinity.');
      }
    }
    return issues;
  }
}

/// Single authoritative Being-to-zone affinity matcher. Both healing and
/// presentation call this service so they cannot disagree.
class DudayAffinityResolver {
  DudayAffinityResolver._();

  static bool matches({
    required Being being,
    required CourtZoneDefinition zone,
  })=>matchesAffinities(being:being,affinities:zone.effectiveAffinities);

  static bool matchesAffinity({
    required Being being,
    required CourtAffinity affinity,
  })=>matchesAffinities(being:being,affinities:<AffinityType>{affinity.affinityType});

  static bool matchesAffinities({
    required Being being,
    required Set<AffinityType> affinities,
  })=>being.effectiveAffinities.any(affinities.contains);
}

/// Pure-data ambient director. Flutter widgets retain their established art
/// and ticker lifecycles while this service decides which effects belong to a
/// Court and zone.
class LaikaAmbientDirector {
  LaikaAmbientDirector._();

  static CourtVisualProfile profileFor(CourtDefinition court)=>
      CourtVisualRegistry.byId(court.visualProfileId);

  static Iterable<CourtAmbientEffectDefinition> effectsFor({
    required CourtVisualProfile profile,
    required CourtZonePosition zone,
  })=>profile.effects.where((effect)=>effect.enabled && effect.zone==zone);

  static bool hasEffect({
    required CourtVisualProfile profile,
    required CourtAmbientEffectType type,
    required CourtZonePosition zone,
  })=>effectsFor(profile:profile,zone:zone).any((effect)=>effect.type==type);
}

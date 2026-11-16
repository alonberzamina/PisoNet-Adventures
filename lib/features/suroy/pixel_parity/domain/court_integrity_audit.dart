import '../../../../core/models/being.dart';
import '../../../../data/prototype_beings.dart';
import 'court_definition.dart';
import 'court_visual_profile.dart';
import 'pisonet_court_services.dart';

/// One zone's resolved gameplay and presentation contract. This is diagnostic
/// data only; live battle behavior remains owned by the Court services.
class CourtZoneAudit {
  const CourtZoneAudit({
    required this.zone,
    required this.ambientEffects,
    required this.affinityBeings,
  });

  final CourtZoneDefinition zone;
  final List<CourtAmbientEffectType> ambientEffects;
  final List<Being> affinityBeings;
}

class CourtAuditReport {
  const CourtAuditReport({
    required this.court,
    required this.issues,
    required this.zones,
  });

  final CourtDefinition court;
  final List<String> issues;
  final List<CourtZoneAudit> zones;
  bool get passed=>issues.isEmpty;
}

/// Development authority that resolves the same manifest, affinity, and
/// ambient services used at runtime into a human-readable Court report.
class CourtIntegrityAuditor {
  CourtIntegrityAuditor._();

  static CourtAuditReport audit(
    CourtDefinition court,{
    Iterable<Being> beings=prototypeBeings,
  }){
    final profile=LaikaAmbientDirector.profileFor(court);
    final zones=court.zones.map((zone)=>CourtZoneAudit(
      zone:zone,
      ambientEffects:LaikaAmbientDirector.effectsFor(
        profile:profile,
        zone:zone.position,
      ).map((effect)=>effect.type).toList(growable:false),
      affinityBeings:beings.where((being)=>DudayAffinityResolver.matches(
        being:being,
        zone:zone,
      )).toList(growable:false),
    )).toList(growable:false);

    return CourtAuditReport(
      court:court,
      issues:BibayCourtManifest.validationIssues(court),
      zones:zones,
    );
  }

  static List<CourtAuditReport> auditProductionReferences()=>
      BibayCourtManifest.productionReferenceCourts
          .map(audit)
          .toList(growable:false);
}

import 'court_definition.dart';

enum PlannedCourtStatus { planned, researchInProgress, approvedForBuild }

enum CourtGeographicGroup { luzon, visayas, mindanao, palawan }

enum CourtResearchRequirement {
  geography,
  folkloreSources,
  culturalReview,
  visualReferences,
  audioReferences,
}

/// Non-playable roadmap metadata. Planned Courts deliberately have no zones or
/// visual profile until their biome, affinity, lore, and art plans are approved.
class PlannedCourtDefinition {
  const PlannedCourtDefinition({
    required this.id,
    required this.courtNumber,
    required this.location,
    required this.geographicGroup,
    required this.category,
    required this.status,
    required this.researchRequirements,
    required this.loreBoundary,
  });

  final String id;
  final int courtNumber;
  final String location;
  final CourtGeographicGroup geographicGroup;
  final CourtCategory category;
  final PlannedCourtStatus status;
  final Set<CourtResearchRequirement> researchRequirements;

  /// Reminder that future narrative content must distinguish sourced tradition
  /// from original PisoNet Adventures fiction.
  final String loreBoundary;

  String get courtName=>'Court ${courtNumber.toString().padLeft(2,'0')}';
}

class CourtExpansionCatalog {
  CourtExpansionCatalog._();

  /// Exact approved sequence after production Courts 01–04.
  static const plannedCourts=<PlannedCourtDefinition>[
  ];

  static PlannedCourtDefinition? byId(String id){
    for(final court in plannedCourts){
      if(court.id==id){
        return court;
      }
    }
    return null;
  }
}

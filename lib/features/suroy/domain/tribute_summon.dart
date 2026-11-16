import '../../../core/enums/affinity_type.dart';
import 'suroy_campaign_state.dart';
import 'suroy_encounter_state.dart';
import 'suroy_manifestation.dart';

/// Pure data describing what a successful Tribute Summon would manifest.
/// Execution/cinematics are intentionally outside M1.
class TributeSummonDefinition {
  const TributeSummonDefinition({
    required this.id,
    required this.resultIdentity,
    required this.requirements,
  });

  final String id;
  final SuroyBeingIdentity resultIdentity;
  final List<TributeRequirement> requirements;
}

sealed class TributeRequirement {
  const TributeRequirement(this.id);

  final String id;

  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  );
}

class ActiveTributeCountRequirement extends TributeRequirement {
  const ActiveTributeCountRequirement({
    required String id,
    required this.minimum,
  }) : super(id);

  final int minimum;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    final actual = encounter.activeManifestations.length;
    if (actual >= minimum) return null;
    return TributeFailure(
      requirementId: id,
      code: 'active_tribute_count',
      message: 'Requires at least $minimum active manifested Beings; found $actual.',
    );
  }
}

class SpecificBeingTributeRequirement extends TributeRequirement {
  const SpecificBeingTributeRequirement({
    required String id,
    required this.beingId,
    this.requireActive = true,
  }) : super(id);

  final String beingId;
  final bool requireActive;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    final matches = encounter.manifestations.where(
      (manifestation) => manifestation.beingId == beingId,
    );
    final satisfied = requireActive
        ? matches.any((manifestation) => manifestation.isActiveManifestation)
        : matches.isNotEmpty;
    if (satisfied) return null;
    return TributeFailure(
      requirementId: id,
      code: 'specific_being',
      message: requireActive
          ? 'Requires active manifested Being: $beingId.'
          : 'Requires Being: $beingId.',
    );
  }
}

class ManifestationAffinityRequirement extends TributeRequirement {
  const ManifestationAffinityRequirement({
    required String id,
    required this.affinity,
    this.minimumActiveMatches = 1,
  }) : super(id);

  final AffinityType affinity;
  final int minimumActiveMatches;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    final matches = encounter.activeManifestations
        .where((manifestation) => manifestation.affinities.contains(affinity))
        .length;
    if (matches >= minimumActiveMatches) return null;
    return TributeFailure(
      requirementId: id,
      code: 'manifestation_affinity',
      message:
          'Requires $minimumActiveMatches active manifested Being(s) with ${affinity.name} affinity; found $matches.',
    );
  }
}

class LocationAffinityRequirement extends TributeRequirement {
  const LocationAffinityRequirement({
    required String id,
    required this.affinity,
  }) : super(id);

  final AffinityType affinity;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    if (encounter.activeLocationAffinities.contains(affinity)) return null;
    return TributeFailure(
      requirementId: id,
      code: 'location_affinity',
      message: 'Requires ${affinity.name} location affinity.',
    );
  }
}

class StoryFlagRequirement extends TributeRequirement {
  const StoryFlagRequirement({
    required String id,
    required this.flagId,
  }) : super(id);

  final String flagId;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    if (campaign.storyFlags.contains(flagId) ||
        encounter.localStoryFlags.contains(flagId)) {
      return null;
    }
    return TributeFailure(
      requirementId: id,
      code: 'story_flag',
      message: 'Requires story flag: $flagId.',
    );
  }
}

class LocationRequirement extends TributeRequirement {
  const LocationRequirement({
    required String id,
    required this.locationId,
  }) : super(id);

  final String locationId;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    if (encounter.locationId == locationId) return null;
    return TributeFailure(
      requirementId: id,
      code: 'location',
      message: 'Requires location: $locationId.',
    );
  }
}

class ItemRequirement extends TributeRequirement {
  const ItemRequirement({
    required String id,
    required this.itemId,
  }) : super(id);

  final String itemId;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    if (campaign.inventoryItemIds.contains(itemId) ||
        encounter.availableItemIds.contains(itemId)) {
      return null;
    }
    return TributeFailure(
      requirementId: id,
      code: 'item',
      message: 'Requires item: $itemId.',
    );
  }
}

class KarmaRequirement extends TributeRequirement {
  const KarmaRequirement({
    required String id,
    required this.minimum,
  }) : super(id);

  final int minimum;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    if (encounter.karma >= minimum) return null;
    return TributeFailure(
      requirementId: id,
      code: 'karma',
      message: 'Requires KARMA >= $minimum; found ${encounter.karma}.',
    );
  }
}

class GabaRangeRequirement extends TributeRequirement {
  const GabaRangeRequirement({
    required String id,
    this.minimum,
    this.maximum,
  }) : assert(minimum != null || maximum != null),
       super(id);

  final int? minimum;
  final int? maximum;

  @override
  TributeFailure? evaluate(
    SuroyCampaignState campaign,
    SuroyEncounterState encounter,
  ) {
    final value = encounter.gaba;
    if (minimum != null && value < minimum!) {
      return TributeFailure(
        requirementId: id,
        code: 'gaba_minimum',
        message: 'Requires GABA >= $minimum; found $value.',
      );
    }
    if (maximum != null && value > maximum!) {
      return TributeFailure(
        requirementId: id,
        code: 'gaba_maximum',
        message: 'Requires GABA <= $maximum; found $value.',
      );
    }
    return null;
  }
}

class TributeFailure {
  const TributeFailure({
    required this.requirementId,
    required this.code,
    required this.message,
  });

  final String requirementId;
  final String code;
  final String message;
}

class TributeEligibility {
  const TributeEligibility({
    required this.definitionId,
    required this.failures,
  });

  final String definitionId;
  final List<TributeFailure> failures;

  bool get eligible => failures.isEmpty;
}

/// Stateless evaluator. Calling [evaluate] never mutates campaign or encounter
/// state and never performs a Tribute transition.
class TributeSummonEvaluator {
  const TributeSummonEvaluator();

  TributeEligibility evaluate({
    required TributeSummonDefinition definition,
    required SuroyCampaignState campaign,
    required SuroyEncounterState encounter,
  }) {
    final failures = <TributeFailure>[];
    for (final requirement in definition.requirements) {
      final failure = requirement.evaluate(campaign, encounter);
      if (failure != null) failures.add(failure);
    }
    return TributeEligibility(
      definitionId: definition.id,
      failures: List<TributeFailure>.unmodifiable(failures),
    );
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';

void main() {
  test('Suroy Endgame M1 requirement model covers planned generic conditions', () {
    const resultIdentity = SuroyBeingIdentity(
      beingId: 'generic_legendary',
      manifestationIdentityId: 'generic_manifestation',
      gameplayIdentityId: 'generic_gameplay',
      storyIdentityId: 'generic_story',
    );
    const definition = TributeSummonDefinition(
      id: 'generic_requirement_probe',
      resultIdentity: resultIdentity,
      requirements: <TributeRequirement>[
        ActiveTributeCountRequirement(id: 'count', minimum: 1),
        SpecificBeingTributeRequirement(id: 'being', beingId: 'aswang'),
        ManifestationAffinityRequirement(
          id: 'being_affinity',
          affinity: AffinityType.forest,
        ),
        LocationAffinityRequirement(
          id: 'location_affinity',
          affinity: AffinityType.water,
        ),
        StoryFlagRequirement(id: 'flag', flagId: 'ready'),
        LocationRequirement(id: 'location', locationId: 'endgame'),
        ItemRequirement(id: 'item', itemId: 'gold_coin'),
        KarmaRequirement(id: 'karma', minimum: 4),
        GabaRangeRequirement(id: 'gaba', maximum: 8),
      ],
    );
    const campaign = SuroyCampaignState(
      campaignId: 'story_main',
      currentChapterId: 'chapter_test',
      currentStoryNodeId: 'node_test',
      storyFlags: <String>{'ready'},
      inventoryItemIds: <String>{'gold_coin'},
    );
    const encounter = SuroyEncounterState(
      encounterId: 'encounter_test',
      courtId: 'court_test',
      locationId: 'endgame',
      manifestations: <SuroyManifestation>[
        SuroyManifestation(
          instanceId: 'aswang_1',
          identity: SuroyBeingIdentity(
            beingId: 'aswang',
            manifestationIdentityId: 'aswang_manifestation',
            gameplayIdentityId: 'aswang_gameplay',
            storyIdentityId: 'aswang_story',
          ),
          state: SuroyManifestationState.manifested,
          affinities: <AffinityType>{AffinityType.forest},
        ),
      ],
      activeLocationAffinities: <AffinityType>{AffinityType.water},
      karma: 4,
      gaba: 8,
    );

    final eligibility = const TributeSummonEvaluator().evaluate(
      definition: definition,
      campaign: campaign,
      encounter: encounter,
    );

    expect(definition.requirements, hasLength(9));
    expect(
      definition.requirements.map((requirement) => requirement.id).toSet(),
      hasLength(9),
    );
    expect(eligibility.eligible, isTrue);
  });
}

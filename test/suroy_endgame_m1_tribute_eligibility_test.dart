import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/enums/affinity_type.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';

const kaptanIdentity = SuroyBeingIdentity(
  beingId: 'kaptan',
  manifestationIdentityId: 'kaptan_gold_legendary_manifestation',
  gameplayIdentityId: 'kaptan_leviathan_climax_gameplay',
  storyIdentityId: 'kaptan_story_actor',
);

SuroyManifestation companion(String beingId) => SuroyManifestation(
      instanceId: 'companion_$beingId',
      identity: SuroyBeingIdentity(
        beingId: beingId,
        manifestationIdentityId: '${beingId}_story_manifestation',
        gameplayIdentityId: '${beingId}_suroy_gameplay',
        storyIdentityId: 'companion_$beingId',
      ),
      state: SuroyManifestationState.battleActive,
      affinities: const <AffinityType>{AffinityType.forest},
    );

const kaptanDefinition = TributeSummonDefinition(
  id: 'kaptan_tribute_summon',
  resultIdentity: kaptanIdentity,
  requirements: <TributeRequirement>[
    ActiveTributeCountRequirement(id: 'three_active', minimum: 3),
    SpecificBeingTributeRequirement(id: 'aswang', beingId: 'aswang'),
    SpecificBeingTributeRequirement(id: 'tikbalang', beingId: 'tikbalang'),
    SpecificBeingTributeRequirement(id: 'duwende', beingId: 'duwende'),
    StoryFlagRequirement(id: 'story_ready', flagId: 'kaptan_tribute_ready'),
    LocationRequirement(id: 'endgame_location', locationId: 'leviathan_climax'),
    ItemRequirement(id: 'gold_coin', itemId: 'gold_coin_kaptan'),
  ],
);

SuroyCampaignState eligibleCampaign() => const SuroyCampaignState(
      campaignId: 'story_main',
      currentChapterId: 'chapter_18',
      currentStoryNodeId: 'tribute_choice',
      storyFlags: <String>{'kaptan_tribute_ready'},
      inventoryItemIds: <String>{'gold_coin_kaptan'},
    );

SuroyEncounterState eligibleEncounter() => SuroyEncounterState(
      encounterId: 'endgame_proto',
      courtId: 'court_endgame_proto',
      locationId: 'leviathan_climax',
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: <SuroyManifestation>[
        companion('aswang'),
        companion('tikbalang'),
        companion('duwende'),
      ],
    );

void main() {
  const evaluator = TributeSummonEvaluator();

  test('KAPTAN Tribute is eligible only when every requirement is met', () {
    final result = evaluator.evaluate(
      definition: kaptanDefinition,
      campaign: eligibleCampaign(),
      encounter: eligibleEncounter(),
    );

    expect(result.eligible, isTrue);
    expect(result.failures, isEmpty);
  });

  test('KAPTAN Tribute returns deterministic failure reasons', () {
    final result = evaluator.evaluate(
      definition: kaptanDefinition,
      campaign: eligibleCampaign().copyWith(
        storyFlags: const <String>{},
        inventoryItemIds: const <String>{},
      ),
      encounter: SuroyEncounterState(
        encounterId: 'endgame_proto',
        courtId: 'court_endgame_proto',
        locationId: 'wrong_location',
        manifestations: <SuroyManifestation>[
          companion('aswang'),
          companion('tikbalang'),
        ],
      ),
    );

    expect(result.eligible, isFalse);
    expect(
      result.failures.map((failure) => failure.requirementId).toList(),
      <String>[
        'three_active',
        'duwende',
        'story_ready',
        'endgame_location',
        'gold_coin',
      ],
    );
  });

  test('Eligibility evaluation never mutates manifestations', () {
    final encounter = eligibleEncounter();
    final originalStates = encounter.manifestations
        .map((manifestation) => manifestation.state)
        .toList(growable: false);

    evaluator.evaluate(
      definition: kaptanDefinition,
      campaign: eligibleCampaign(),
      encounter: encounter,
    );

    expect(
      encounter.manifestations.map((manifestation) => manifestation.state).toList(),
      originalStates,
    );
    expect(
      encounter.manifestations.every(
        (manifestation) =>
            manifestation.state == SuroyManifestationState.battleActive,
      ),
      isTrue,
    );
  });

  test('The same evaluator supports a non-KAPTAN Tribute definition', () {
    const rainSpirit = TributeSummonDefinition(
      id: 'rain_spirit_test_tribute',
      resultIdentity: SuroyBeingIdentity(
        beingId: 'rain_spirit_test',
        manifestationIdentityId: 'rain_spirit_manifestation',
        gameplayIdentityId: 'rain_spirit_gameplay',
        storyIdentityId: 'rain_spirit_story',
      ),
      requirements: <TributeRequirement>[
        ActiveTributeCountRequirement(id: 'one_active', minimum: 1),
        KarmaRequirement(id: 'karma_four', minimum: 4),
        GabaRangeRequirement(id: 'gaba_cap', maximum: 2),
      ],
    );

    final result = evaluator.evaluate(
      definition: rainSpirit,
      campaign: eligibleCampaign(),
      encounter: eligibleEncounter().copyWith(karma: 4, gaba: 2),
    );

    expect(result.eligible, isTrue);
  });
}

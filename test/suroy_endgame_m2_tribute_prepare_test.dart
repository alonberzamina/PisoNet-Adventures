import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

SuroyManifestation companion(String beingId, {String? instanceId}) =>
    SuroyManifestation(
      instanceId: instanceId ?? 'companion_$beingId',
      identity: SuroyBeingIdentity(
        beingId: beingId,
        manifestationIdentityId: '${beingId}_manifestation',
        gameplayIdentityId: '${beingId}_gameplay',
        storyIdentityId: '${beingId}_story',
      ),
      state: SuroyManifestationState.battleActive,
      currentHex: 7,
    );

const definition = TributeSummonDefinition(
  id: 'kaptan_tribute',
  resultIdentity: SuroyBeingIdentity(
    beingId: 'kaptan',
    manifestationIdentityId: 'kaptan_gold_manifestation',
    gameplayIdentityId: 'kaptan_climax_gameplay',
    storyIdentityId: 'kaptan_story',
  ),
  requirements: <TributeRequirement>[
    ActiveTributeCountRequirement(id: 'count', minimum: 3),
    SpecificBeingTributeRequirement(id: 'aswang', beingId: 'aswang'),
    SpecificBeingTributeRequirement(id: 'tikbalang', beingId: 'tikbalang'),
    SpecificBeingTributeRequirement(id: 'duwende', beingId: 'duwende'),
    StoryFlagRequirement(id: 'ready', flagId: 'kaptan_tribute_ready'),
    ItemRequirement(id: 'coin', itemId: 'gold_coin_kaptan'),
  ],
);

const campaign = SuroyCampaignState(
  campaignId: 'story',
  currentChapterId: 'chapter_18',
  currentStoryNodeId: 'tribute_choice',
  storyFlags: <String>{'kaptan_tribute_ready'},
  inventoryItemIds: <String>{'gold_coin_kaptan'},
);

SuroyEncounterState encounter() => SuroyEncounterState(
      encounterId: 'endgame',
      courtId: 'court_endgame',
      locationId: 'leviathan_climax',
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: <SuroyManifestation>[
        companion('aswang'),
        companion('tikbalang'),
        companion('duwende'),
        companion('kapre'),
      ],
    );

void main() {
  const service = TributeTransactionService();

  test('M2 prepare locks exact selected participants without mutating encounter', () {
    final before = encounter();
    final result = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: before,
      participantInstanceIds: const <String>[
        'companion_duwende',
        'companion_aswang',
        'companion_tikbalang',
      ],
    );

    expect(result.succeeded, isTrue);
    expect(result.encounter, same(before));
    expect(result.transaction!.stage, TributeTransactionStage.locked);
    expect(
      result.transaction!.participantInstanceIds,
      <String>[
        'companion_aswang',
        'companion_tikbalang',
        'companion_duwende',
      ],
    );
    expect(
      before.manifestations.every(
        (manifestation) =>
            manifestation.state == SuroyManifestationState.battleActive,
      ),
      isTrue,
    );
  });

  test('M2 selected subset itself must satisfy Tribute requirements', () {
    final result = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: encounter(),
      participantInstanceIds: const <String>[
        'companion_aswang',
        'companion_tikbalang',
        'companion_kapre',
      ],
    );

    expect(result.succeeded, isFalse);
    expect(
      result.failures.map((failure) => failure.requirementId),
      contains('duwende'),
    );
  });

  test('M2 prepare rejects duplicate unknown and inactive participants safely', () {
    final duplicate = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: encounter(),
      participantInstanceIds: const <String>[
        'companion_aswang',
        'companion_aswang',
      ],
    );
    expect(duplicate.failures.single.code, 'duplicate_participant');

    final unknown = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: encounter(),
      participantInstanceIds: const <String>['missing'],
    );
    expect(unknown.failures.single.code, 'unknown_participant');

    final inactiveEncounter = encounter().copyWith(
      manifestations: <SuroyManifestation>[
        companion('aswang').copyWith(
          state: SuroyManifestationState.returnedToCore,
        ),
        companion('tikbalang'),
        companion('duwende'),
      ],
    );
    final inactive = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: inactiveEncounter,
      participantInstanceIds: const <String>[
        'companion_aswang',
        'companion_tikbalang',
        'companion_duwende',
      ],
    );
    expect(inactive.failures.single.code, 'inactive_participant');
  });
}

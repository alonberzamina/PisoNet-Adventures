import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

SuroyManifestation unit(String id) => SuroyManifestation(
      instanceId: id,
      identity: SuroyBeingIdentity(
        beingId: id,
        manifestationIdentityId: '${id}_manifestation',
        gameplayIdentityId: '${id}_gameplay',
        storyIdentityId: '${id}_story',
      ),
      state: SuroyManifestationState.manifested,
    );

void main() {
  test('M2 transaction engine supports non-KAPTAN subset Tribute', () {
    const definition = TributeSummonDefinition(
      id: 'future_two_being_tribute',
      resultIdentity: SuroyBeingIdentity(
        beingId: 'future_legendary',
        manifestationIdentityId: 'future_manifestation',
        gameplayIdentityId: 'future_gameplay',
        storyIdentityId: 'future_story',
      ),
      requirements: <TributeRequirement>[
        ActiveTributeCountRequirement(id: 'two', minimum: 2),
        SpecificBeingTributeRequirement(id: 'alpha_req', beingId: 'alpha'),
      ],
    );
    const campaign = SuroyCampaignState(
      campaignId: 'story',
      currentChapterId: 'future',
      currentStoryNodeId: 'future_node',
    );
    final encounter = SuroyEncounterState(
      encounterId: 'future_encounter',
      courtId: 'future_court',
      locationId: 'future_location',
      phase: SuroyEncounterPhase.exploration,
      manifestations: <SuroyManifestation>[
        unit('alpha'),
        unit('beta'),
        unit('gamma'),
      ],
    );

    const service = TributeTransactionService();
    final locked = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: encounter,
      participantInstanceIds: const <String>['alpha', 'beta'],
    );
    final transition = service.startTransition(
      transaction: locked.transaction!,
      encounter: locked.encounter,
    );
    final committed = service.commit(
      transaction: transition.transaction!,
      encounter: transition.encounter,
    );

    expect(committed.succeeded, isTrue);
    expect(
      committed.encounter.manifestations
          .firstWhere((manifestation) => manifestation.instanceId == 'gamma')
          .state,
      SuroyManifestationState.manifested,
    );
    expect(committed.transaction!.resultIdentity.beingId, 'future_legendary');
  });
}

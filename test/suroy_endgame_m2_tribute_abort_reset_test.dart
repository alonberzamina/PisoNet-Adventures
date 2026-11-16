import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

const identity = SuroyBeingIdentity(
  beingId: 'aswang',
  manifestationIdentityId: 'aswang_manifestation',
  gameplayIdentityId: 'aswang_gameplay',
  storyIdentityId: 'aswang_story',
);

const definition = TributeSummonDefinition(
  id: 'single_test_tribute',
  resultIdentity: SuroyBeingIdentity(
    beingId: 'legendary',
    manifestationIdentityId: 'legendary_manifestation',
    gameplayIdentityId: 'legendary_gameplay',
    storyIdentityId: 'legendary_story',
  ),
  requirements: <TributeRequirement>[
    ActiveTributeCountRequirement(id: 'one', minimum: 1),
  ],
);

const campaign = SuroyCampaignState(
  campaignId: 'story',
  currentChapterId: 'chapter',
  currentStoryNodeId: 'node',
);

const seed = SuroyEncounterSeed(
  encounterId: 'resettable',
  courtId: 'court',
  locationId: 'location',
  phase: SuroyEncounterPhase.tributeAvailable,
  manifestations: <SuroyManifestation>[
    SuroyManifestation(
      instanceId: 'aswang',
      identity: identity,
      state: SuroyManifestationState.hidden,
      currentHex: 3,
    ),
  ],
);

void main() {
  const service = TributeTransactionService();

  test('M2 abort before commit restores exact manifestation lifecycle state', () {
    final initial = seed.create();
    final locked = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: initial,
      participantInstanceIds: const <String>['aswang'],
    );
    final transition = service.startTransition(
      transaction: locked.transaction!,
      encounter: locked.encounter,
    );
    final aborted = service.abort(
      transaction: transition.transaction!,
      encounter: transition.encounter,
    );

    expect(aborted.succeeded, isTrue);
    expect(aborted.transaction!.stage, TributeTransactionStage.aborted);
    expect(aborted.encounter.phase, SuroyEncounterPhase.tributeAvailable);
    expect(
      aborted.encounter.manifestations.single.state,
      SuroyManifestationState.hidden,
    );
    expect(aborted.encounter.manifestations.single.currentHex, 3);
  });

  test('M2 replay/reset restores clean pre-Tribute state after commit', () {
    final initial = seed.create();
    final locked = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: initial,
      participantInstanceIds: const <String>['aswang'],
    );
    final transition = service.startTransition(
      transaction: locked.transaction!,
      encounter: locked.encounter,
    );
    final committed = service.commit(
      transaction: transition.transaction!,
      encounter: transition.encounter,
    );

    expect(
      committed.encounter.manifestations.single.state,
      SuroyManifestationState.returnedToCore,
    );

    final reset = seed.create();
    expect(reset.phase, SuroyEncounterPhase.tributeAvailable);
    expect(reset.manifestations.single.state, SuroyManifestationState.hidden);
    expect(reset.manifestations.single.currentHex, 3);
  });
}

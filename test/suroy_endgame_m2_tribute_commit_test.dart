import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

SuroyManifestation companion(String beingId) => SuroyManifestation(
      instanceId: beingId,
      identity: SuroyBeingIdentity(
        beingId: beingId,
        manifestationIdentityId: '${beingId}_manifestation',
        gameplayIdentityId: '${beingId}_gameplay',
        storyIdentityId: '${beingId}_story',
      ),
      state: SuroyManifestationState.battleActive,
      currentHex: 19,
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
    ActiveTributeCountRequirement(id: 'three', minimum: 3),
  ],
);

const campaign = SuroyCampaignState(
  campaignId: 'story',
  currentChapterId: 'chapter_18',
  currentStoryNodeId: 'sacrifice',
);

SuroyEncounterState encounter() => SuroyEncounterState(
      encounterId: 'endgame',
      courtId: 'court',
      locationId: 'climax',
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: <SuroyManifestation>[
        companion('aswang'),
        companion('tikbalang'),
        companion('duwende'),
      ],
    );

void main() {
  const service = TributeTransactionService();

  test('M2 commit returns tributes to Core without spawning KAPTAN', () {
    final start = encounter();
    final locked = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: start,
      participantInstanceIds: const <String>['aswang', 'tikbalang', 'duwende'],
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
    expect(committed.transaction!.stage, TributeTransactionStage.committed);
    expect(
      committed.encounter.phase,
      SuroyEncounterPhase.legendaryManifestation,
    );
    expect(
      committed.encounter.manifestations.every(
        (manifestation) =>
            manifestation.state == SuroyManifestationState.returnedToCore &&
            manifestation.currentHex == null,
      ),
      isTrue,
    );
    expect(
      committed.encounter.manifestations.any(
        (manifestation) => manifestation.beingId == 'kaptan',
      ),
      isFalse,
    );
  });

  test('M2 committed transaction cannot commit twice or abort in-place', () {
    final locked = service.prepare(
      definition: definition,
      campaign: campaign,
      encounter: encounter(),
      participantInstanceIds: const <String>['aswang', 'tikbalang', 'duwende'],
    );
    final transition = service.startTransition(
      transaction: locked.transaction!,
      encounter: locked.encounter,
    );
    final committed = service.commit(
      transaction: transition.transaction!,
      encounter: transition.encounter,
    );

    final twice = service.commit(
      transaction: committed.transaction!,
      encounter: committed.encounter,
    );
    expect(twice.succeeded, isFalse);
    expect(twice.failures.map((failure) => failure.code), contains('invalid_stage'));

    final abort = service.abort(
      transaction: committed.transaction!,
      encounter: committed.encounter,
    );
    expect(abort.succeeded, isFalse);
    expect(abort.failures.single.code, 'already_committed');
  });
}

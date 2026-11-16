import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_summon.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

SuroyManifestation being(String id) => SuroyManifestation(
      instanceId: id,
      identity: SuroyBeingIdentity(
        beingId: id,
        manifestationIdentityId: '${id}_manifestation',
        gameplayIdentityId: '${id}_gameplay',
        storyIdentityId: '${id}_story',
      ),
      state: SuroyManifestationState.battleActive,
      currentHex: 11,
    );

const definition = TributeSummonDefinition(
  id: 'generic_three',
  resultIdentity: SuroyBeingIdentity(
    beingId: 'legendary',
    manifestationIdentityId: 'legendary_manifestation',
    gameplayIdentityId: 'legendary_gameplay',
    storyIdentityId: 'legendary_story',
  ),
  requirements: <TributeRequirement>[
    ActiveTributeCountRequirement(id: 'three', minimum: 3),
  ],
);

const campaign = SuroyCampaignState(
  campaignId: 'story',
  currentChapterId: 'chapter',
  currentStoryNodeId: 'node',
);

SuroyEncounterState encounter() => SuroyEncounterState(
      encounterId: 'encounter',
      courtId: 'court',
      locationId: 'location',
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: <SuroyManifestation>[
        being('one'),
        being('two'),
        being('three'),
        being('observer'),
      ],
    );

void main() {
  const service = TributeTransactionService();

  TributeTransactionOutcome prepare() => service.prepare(
        definition: definition,
        campaign: campaign,
        encounter: encounter(),
        participantInstanceIds: const <String>['one', 'two', 'three'],
      );

  test('M2 transition changes only locked Beings to becomingTribute', () {
    final locked = prepare();
    final transitioning = service.startTransition(
      transaction: locked.transaction!,
      encounter: locked.encounter,
    );

    expect(transitioning.succeeded, isTrue);
    expect(
      transitioning.encounter.phase,
      SuroyEncounterPhase.tributeTransition,
    );
    expect(
      transitioning.transaction!.stage,
      TributeTransactionStage.transitioning,
    );

    for (final manifestation in transitioning.encounter.manifestations) {
      if (manifestation.instanceId == 'observer') {
        expect(manifestation.state, SuroyManifestationState.battleActive);
      } else {
        expect(manifestation.state, SuroyManifestationState.becomingTribute);
      }
    }
  });

  test('M2 transition fails atomically if a locked participant changed', () {
    final locked = prepare();
    final changed = locked.encounter.copyWith(
      manifestations: locked.encounter.manifestations
          .map(
            (manifestation) => manifestation.instanceId == 'two'
                ? manifestation.copyWith(
                    state: SuroyManifestationState.hidden,
                  )
                : manifestation,
          )
          .toList(),
    );

    final result = service.startTransition(
      transaction: locked.transaction!,
      encounter: changed,
    );

    expect(result.succeeded, isFalse);
    expect(result.encounter, same(changed));
    expect(
      result.encounter.manifestations.any(
        (manifestation) =>
            manifestation.state == SuroyManifestationState.becomingTribute,
      ),
      isFalse,
    );
  });
}

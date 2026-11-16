import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

void main() {
  test('M3 legendary manifestation service is reusable beyond KAPTAN', () {
    const identity = SuroyBeingIdentity(
      beingId: 'future_legendary',
      manifestationIdentityId: 'future_manifestation',
      gameplayIdentityId: 'future_gameplay',
      storyIdentityId: 'future_story',
    );
    final definition = LegendaryManifestationDefinition(
      id: 'future_definition',
      resultIdentity: identity,
      sourceItemId: 'future_coin',
      manifestationInstanceId: 'future_01',
      presentationCues: const <LegendaryPresentationCue>[
        LegendaryPresentationCue.formManifestation,
      ],
    );
    const encounter = SuroyEncounterState(
      encounterId: 'future_encounter',
      courtId: 'future_court',
      locationId: 'future_location',
      phase: SuroyEncounterPhase.legendaryManifestation,
    );
    final tribute = TributeTransaction(
      definitionId: 'future_tribute',
      encounterId: encounter.encounterId,
      resultIdentity: identity,
      participantInstanceIds: const <String>['future_tribute_01'],
      originalStates: const <String, SuroyManifestationState>{
        'future_tribute_01': SuroyManifestationState.manifested,
      },
      sourcePhase: SuroyEncounterPhase.tributeAvailable,
      stage: TributeTransactionStage.committed,
    );
    const service = LegendaryManifestationService();
    final begun = service.begin(
      definition: definition,
      tribute: tribute,
      encounter: encounter,
    );
    expect(begun.succeeded, isTrue);
    final completed = service.advance(
      definition: definition,
      session: begun.session!,
      encounter: begun.encounter,
    );
    expect(completed.succeeded, isTrue);
    expect(completed.encounter.phase, SuroyEncounterPhase.climax);
    expect(completed.encounter.manifestations.single.beingId, 'future_legendary');
  });
}

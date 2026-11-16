import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/kaptan_endgame_definition.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

void main() {
  test('M3 committed Tribute advances through cues then manifests KAPTAN', () {
    final companion = const SuroyManifestation(
      instanceId: 'aswang_01',
      identity: SuroyBeingIdentity(
        beingId: 'aswang',
        manifestationIdentityId: 'aswang_manifestation',
        gameplayIdentityId: 'aswang_gameplay',
        storyIdentityId: 'story_aswang',
      ),
      state: SuroyManifestationState.returnedToCore,
    );
    var encounter = SuroyEncounterState(
      encounterId: 'leviathan_endgame',
      courtId: 'endgame_court',
      locationId: 'endgame_location',
      phase: SuroyEncounterPhase.legendaryManifestation,
      manifestations: <SuroyManifestation>[companion],
    );
    final tribute = TributeTransaction(
      definitionId: 'kaptan_tribute',
      encounterId: encounter.encounterId,
      resultIdentity: kaptanEndgameIdentity,
      participantInstanceIds: const <String>['aswang_01'],
      originalStates: const <String, SuroyManifestationState>{
        'aswang_01': SuroyManifestationState.battleActive,
      },
      sourcePhase: SuroyEncounterPhase.tributeAvailable,
      stage: TributeTransactionStage.committed,
    );
    const service = LegendaryManifestationService();

    var outcome = service.begin(
      definition: kaptanEndgameManifestationDefinition,
      tribute: tribute,
      encounter: encounter,
    );
    expect(outcome.succeeded, isTrue);
    expect(outcome.cue, LegendaryPresentationCue.lockEncounterInput);
    expect(encounter.manifestations.where((m) => m.beingId == 'kaptan'), isEmpty);

    var session = outcome.session!;
    while (session.stage != LegendaryManifestationStage.complete) {
      outcome = service.advance(
        definition: kaptanEndgameManifestationDefinition,
        session: session,
        encounter: encounter,
      );
      expect(outcome.succeeded, isTrue);
      encounter = outcome.encounter;
      session = outcome.session!;
    }

    expect(encounter.phase, SuroyEncounterPhase.climax);
    final kaptan = encounter.manifestations.singleWhere(
      (manifestation) => manifestation.beingId == 'kaptan',
    );
    expect(kaptan.state, SuroyManifestationState.manifested);
    expect(kaptan.sourceCoinId, 'gold_coin_kaptan');
    expect(companion.state, SuroyManifestationState.returnedToCore);
  });
}

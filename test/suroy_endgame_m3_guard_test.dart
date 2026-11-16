import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/kaptan_endgame_definition.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';
import 'package:pisonet_adventures/features/suroy/domain/tribute_transaction.dart';

void main() {
  test('M3 refuses legendary manifestation before Tribute commit', () {
    final encounter = const SuroyEncounterState(
      encounterId: 'leviathan_endgame',
      courtId: 'endgame_court',
      locationId: 'endgame_location',
      phase: SuroyEncounterPhase.legendaryManifestation,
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
      stage: TributeTransactionStage.transitioning,
    );

    final outcome = const LegendaryManifestationService().begin(
      definition: kaptanEndgameManifestationDefinition,
      tribute: tribute,
      encounter: encounter,
    );
    expect(outcome.succeeded, isFalse);
    expect(outcome.failures.map((failure) => failure.code), contains('tribute_not_committed'));
    expect(outcome.encounter, same(encounter));
  });
}

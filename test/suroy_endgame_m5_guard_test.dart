import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';

void main() {
  test('M5 rejects climax state with missing required KAPTAN manifestation', () {
    const encounter = SuroyEncounterState(
      encounterId: 'leviathan_endgame',
      courtId: 'court_endgame_prototype',
      locationId: 'leviathan_climax',
      phase: SuroyEncounterPhase.climax,
    );

    final outcome = const SuroyClimaxEncounterService().begin(
      definition: kaptanLeviathanClimaxDefinition,
      encounter: encounter,
    );
    expect(outcome.succeeded, isFalse);
    expect(outcome.failures.map((failure) => failure.code),
        contains('hero_manifestation_missing'));
  });
}

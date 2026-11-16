import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_encounter_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';

void main() {
  test('Suroy Endgame M1 encounter seed restores prototype deterministically', () {
    const seed = SuroyEncounterSeed(
      encounterId: 'endgame_proto',
      courtId: 'court_endgame_proto',
      locationId: 'leviathan_climax',
      phase: SuroyEncounterPhase.tributeAvailable,
      manifestations: <SuroyManifestation>[
        SuroyManifestation(
          instanceId: 'companion_aswang',
          identity: SuroyBeingIdentity(
            beingId: 'aswang',
            manifestationIdentityId: 'aswang_story_manifestation',
            gameplayIdentityId: 'aswang_suroy_gameplay',
            storyIdentityId: 'companion_aswang',
          ),
          state: SuroyManifestationState.battleActive,
        ),
      ],
    );

    final first = seed.create();
    first.manifestations[0] = first.manifestations[0].copyWith(
      state: SuroyManifestationState.returnedToCore,
    );

    final reset = seed.create();
    expect(reset.encounterId, 'endgame_proto');
    expect(reset.phase, SuroyEncounterPhase.tributeAvailable);
    expect(reset.manifestations.single.state, SuroyManifestationState.battleActive);
    expect(identical(first.manifestations, reset.manifestations), isFalse);
  });
}

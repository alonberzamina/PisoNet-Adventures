import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_manifestation.dart';

void main() {
  const identity = SuroyBeingIdentity(
    beingId: 'aswang',
    manifestationIdentityId: 'aswang_story_manifestation',
    gameplayIdentityId: 'aswang_suroy_gameplay',
    storyIdentityId: 'companion_aswang',
  );

  test('Suroy Endgame M1 manifestation lifecycle is not defeat lifecycle', () {
    const active = SuroyManifestation(
      instanceId: 'companion_aswang_1',
      identity: identity,
      state: SuroyManifestationState.battleActive,
    );

    final tribute = active.copyWith(
      state: SuroyManifestationState.becomingTribute,
    );
    final core = tribute.copyWith(
      state: SuroyManifestationState.returnedToCore,
    );

    expect(active.isActiveManifestation, isTrue);
    expect(tribute.isActiveManifestation, isFalse);
    expect(core.isActiveManifestation, isFalse);
    expect(core.beingId, 'aswang');
  });

  test('KAPTAN identity keeps manifestation gameplay and story identities apart', () {
    const kaptan = SuroyBeingIdentity(
      beingId: 'kaptan',
      manifestationIdentityId: 'kaptan_gold_legendary_manifestation',
      gameplayIdentityId: 'kaptan_leviathan_climax_gameplay',
      storyIdentityId: 'kaptan_story_actor',
    );

    expect(kaptan.manifestationIdentityId, isNot(kaptan.gameplayIdentityId));
    expect(kaptan.gameplayIdentityId, isNot(kaptan.storyIdentityId));
    expect(kaptan.manifestationIdentityId, isNot(kaptan.storyIdentityId));
  });
}

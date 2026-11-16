import 'legendary_manifestation.dart';
import 'suroy_manifestation.dart';

const kaptanEndgameIdentity = SuroyBeingIdentity(
  beingId: 'kaptan',
  manifestationIdentityId: 'kaptan_legendary_manifestation',
  gameplayIdentityId: 'kaptan_leviathan_climax_gameplay',
  storyIdentityId: 'story_kaptan',
);

final kaptanEndgameManifestationDefinition = LegendaryManifestationDefinition(
  id: 'kaptan_endgame_manifestation',
  resultIdentity: kaptanEndgameIdentity,
  sourceItemId: 'gold_coin_kaptan',
  manifestationInstanceId: 'kaptan_endgame_01',
  presentationCues: const <LegendaryPresentationCue>[
    LegendaryPresentationCue.lockEncounterInput,
    LegendaryPresentationCue.focusSource,
    LegendaryPresentationCue.activateLegendaryCoin,
    LegendaryPresentationCue.gatherTributeLight,
    LegendaryPresentationCue.eruptLegendaryLight,
    LegendaryPresentationCue.formManifestation,
    LegendaryPresentationCue.revealIdentity,
    LegendaryPresentationCue.releaseEncounterInput,
  ],
);

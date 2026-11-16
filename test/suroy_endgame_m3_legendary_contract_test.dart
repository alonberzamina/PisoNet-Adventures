import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/kaptan_endgame_definition.dart';
import 'package:pisonet_adventures/features/suroy/domain/legendary_manifestation.dart';

void main() {
  test('M3 KAPTAN presentation contract is deterministic and ordered', () {
    expect(
      kaptanEndgameManifestationDefinition.presentationCues,
      const <LegendaryPresentationCue>[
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
  });
}

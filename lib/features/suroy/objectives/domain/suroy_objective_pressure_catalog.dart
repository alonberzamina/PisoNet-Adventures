import 'suroy_book1_endgame_siquijor_profile.dart';
import 'suroy_book1_endgame_biringan_profile.dart';
import 'suroy_book1_endgame_davao_profile.dart';
import 'suroy_book1_story_objective_registry.dart';
import 'suroy_objective_pressure.dart';

class SuroyBook1ObjectivePressureCatalog {
  const SuroyBook1ObjectivePressureCatalog._();

  static const holdGround = SuroyObjectivePressureProfile(
    objectiveId:
        SuroyBook1StoryObjectiveRegistry.firstHoldGroundObjectiveId,
    waves: <SuroyObjectivePressureWave>[
      SuroyObjectivePressureWave(
        id: 'book1.hold.wave.1',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 1,
        storyCaption: 'Something moves beyond the edge of the ground.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.duwende,
            count: 2,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
          ),
        ],
      ),
      SuroyObjectivePressureWave(
        id: 'book1.hold.wave.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 2,
        storyCaption: 'The pressure grows.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
        ],
      ),
      SuroyObjectivePressureWave(
        id: 'book1.hold.wave.3',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 3,
        storyCaption: 'One final surge closes in.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
        ],
      ),
    ],
  );

  static const searchRetrieval = SuroyObjectivePressureProfile(
    objectiveId:
        SuroyBook1StoryObjectiveRegistry.firstSearchObjectiveId,
    waves: <SuroyObjectivePressureWave>[
      SuroyObjectivePressureWave(
        id: 'book1.search.wave.item_found',
        trigger: SuroyObjectivePressureTrigger.onItemFound,
        sequence: 1,
        storyCaption: 'The discovery draws unwanted attention.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.veiled},
          ),
        ],
      ),
    ],
  );

  static SuroyObjectivePressureProfile? forObjective(String objectiveId) {
    if (objectiveId == SuroyBook1EndgameSiquijorProfile.objectiveId) {
      return SuroyBook1EndgameSiquijorProfile.pressure;
    }
    if (objectiveId == SuroyBook1EndgameBiringanProfile.objectiveId) {
      return SuroyBook1EndgameBiringanProfile.pressure;
    }
    if (objectiveId == SuroyBook1EndgameDavaoProfile.objectiveId) {
      return SuroyBook1EndgameDavaoProfile.pressure;
    }
    if (objectiveId == holdGround.objectiveId) return holdGround;
    if (objectiveId == searchRetrieval.objectiveId) return searchRetrieval;
    return null;
  }
}

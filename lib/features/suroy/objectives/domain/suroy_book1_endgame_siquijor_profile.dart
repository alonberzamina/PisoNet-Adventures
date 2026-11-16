import '../../court/domain/suroy_court_3x10_foundation.dart';
import '../../pve/domain/suroy_book1_pve_spawn_catalog.dart';
import 'suroy_book1_endgame_siege_contract.dart';
import 'suroy_objective_definition.dart';
import 'suroy_objective_pressure.dart';

/// Chapter17 authoring over the existing Hold Ground and Story spawn engines.
/// The reached Chapter16 landing formation stays in place. No boss is seeded.
/// Wave composition copies the validated Biringan profile into isolated IDs.
/// M77.36K.10.58 registers the reached hold with the live Sirena transition.
class SuroyBook1EndgameSiquijorProfile {
  const SuroyBook1EndgameSiquijorProfile();

  static const chapterId = 'chapter_17';
  static const storyNodeId = 'book1_endgame_siquijor_hold';
  static const completeFlag = 'book1.endgame.siquijor_hold_complete';
  static const objectiveId = 'book1.endgame.siquijor.hold_ground';
  static const kapreAnchorHex = 8;
  static const aswangStartHex = 5;
  static const tikbalangStartHex = 1;
  static const duwendeStartHex = 2;
  // The approved introduction reveals Sirena on visible HEX 16. Court
  // runtime IDs retain the legacy six-hex zone ordering, so visible HEX 16
  // maps to runtime hex 15.
  static const sirenaBossHex = 15;

  /// Visible HEX 16 and every Court hex physically to its left.
  ///
  /// This is an authored reveal region, not a Flash Flood Water field. The
  /// explicit IDs prevent screen-space approximations from changing which
  /// hexes the story reveal owns.
  static const sirenaIntroductionRevealHexes = <int>{
    4, 5, 10, 11, 16, 17, // visible 1-6
    2, 3, 8, 9, 14, 15, // visible 11-16
    0, 1, 6, 7, 12, 13, // visible 21-26
  };

  static Set<int> get healingAffinityHexes => Set<int>.unmodifiable({
    kapreAnchorHex, ...SuroyCourt3x10Foundation.adjacentHexes(kapreAnchorHex),
  });

  // Reuse the existing Court spawn candidates. The Story gateway must reserve
  // every current physical allied body and boy anchor, not just this formation.
  static const spawnCandidates = SuroyBook1PveSpawnCatalog.defaultEdgeCandidates;

  static const objective = SuroyObjectiveDefinition(
    id: objectiveId,
    kind: SuroyObjectiveKind.holdGround,
    title: 'Hold the Ground',
    source: SuroyObjectiveSource.book1Story,
    holdHexes: <int>{kapreAnchorHex},
    holdRounds: SuroyBook1EndgameSiegeContract.requiredHoldRounds,
    wavesEnabled: true,
    storyFlagOnComplete: completeFlag,
  );

  static const pressure = SuroyObjectivePressureProfile(
    objectiveId: objectiveId,
    waves: <SuroyObjectivePressureWave>[
      SuroyObjectivePressureWave(
        id: 'book1.endgame.siquijor.wave.1',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 1,
        storyCaption: 'GABA pressure answers from both ends of the court.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
          ),
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.duwende,
            count: 1,
          ),
        ],
      ),
      SuroyObjectivePressureWave(
        id: 'book1.endgame.siquijor.wave.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 2,
        storyCaption: 'The split defense is pressed harder.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
          ),
        ],
      ),
      SuroyObjectivePressureWave(
        id: 'book1.endgame.siquijor.wave.3',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 3,
        storyCaption: 'A final surge presses the Siquijor defense.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.kapre,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.frenzied},
          ),
        ],
      ),
    ],
  );

}

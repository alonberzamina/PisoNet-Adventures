import 'suroy_book1_endgame_siege_contract.dart';
import 'suroy_objective_definition.dart';
import 'suroy_objective_pressure.dart';

/// Authored Davao opening for the Book 1 endgame siege.
///
/// This class contains encounter authoring only. Movement, fog, Hold Ground,
/// pressure waves, live PvE spawning, turn economy, and combat remain owned by
/// the existing Suroy systems.
class SuroyBook1EndgameDavaoProfile {
  const SuroyBook1EndgameDavaoProfile();

  static const String chapterId = 'chapter_19';
  static const String storyNodeId = 'book1_endgame_davao_hold';
  static const String completeFlag = 'book1.endgame.davao_hold_complete';
  static const String objectiveId = 'book1.endgame.davao.hold_ground';

  static const int kapreAnchorHex = 15;
  static const int aswangStartHex = 14;
  static const int tikbalangStartHex = 20;
  static const int duwendeStartHex = 17;

  /// Exact six adjacent hexes around Court16/Davao anchor hex 16.
  static const Set<int> kapreAdjacentHexes = <int>{
    13,
    14,
    17,
    18,
    20,
    22,
  };

  static const Set<int> healingAffinityHexes = <int>{
    kapreAnchorHex,
    ...kapreAdjacentHexes,
  };

  /// The hidden GABA Tiyanak is intentionally outside the initial center
  /// reveal. Reaching/revealing this hex is the offensive progression route.
  static const int hiddenBossHex = 1;

  static const Set<int> primaryGabaEntryHexes = <int>{0, 2, 4};
  static const Set<int> secondaryGabaEntryHexes = <int>{25, 27, 29};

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
        id: 'book1.endgame.davao.wave.1',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 1,
        storyCaption: 'GABA movement closes in from the forest edge.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.duwende,
            count: 2,
          ),
        ],
      ),
      SuroyObjectivePressureWave(
        id: 'book1.endgame.davao.wave.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 2,
        storyCaption: 'The pressure splits around the defensive line.',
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
        id: 'book1.endgame.davao.wave.3',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 3,
        storyCaption: 'A final Davao surge reaches Kapre.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.aswang,
            count: 1,
          ),
        ],
      ),
    ],
  );

  bool bossRevealed(Set<int> discoveredHexes) =>
      discoveredHexes.contains(hiddenBossHex);

  bool shouldTriggerClimax({
    required Set<int> discoveredHexes,
    required int completedHoldRounds,
  }) =>
      const SuroyBook1EndgameSiegeContract().shouldTriggerCourtClimax(
        bossFogRevealed: bossRevealed(discoveredHexes),
        completedHoldRounds: completedHoldRounds,
      );

  bool isStoryFailure({
    required bool kapreDefeated,
    required Set<String> defeatedBeingKinds,
  }) =>
      const SuroyBook1EndgameSiegeContract().isStoryFailure(
        kapreDefeated: kapreDefeated,
        defeatedBeingKinds: defeatedBeingKinds,
        authoredBakunawaSequenceActive: false,
      );
}

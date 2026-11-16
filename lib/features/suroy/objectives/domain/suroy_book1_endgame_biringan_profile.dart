import 'suroy_book1_endgame_siege_contract.dart';
import 'suroy_objective_definition.dart';
import 'suroy_objective_pressure.dart';

/// Authored Biringan phase of the Book 1 endgame siege.
///
/// This is encounter authoring over the existing Suroy systems. It is not a
/// new objective, fog, spawn, or combat runtime.
class SuroyBook1EndgameBiringanProfile {
  const SuroyBook1EndgameBiringanProfile();

  static const String chapterId = 'chapter_19';
  static const String storyNodeId = 'book1_endgame_biringan_hold';
  static const String completeFlag = 'book1.endgame.biringan_hold_complete';
  static const String objectiveId = 'book1.endgame.biringan.hold_ground';

  static const int kapreAnchorHex = 15;
  static const int aswangStartHex = 14;
  static const int tikbalangStartHex = 20;
  static const int duwendeStartHex = 17;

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

  /// Manananggal is hidden on the opposite side from the Davao boss so
  /// offensive players must choose whether to leave the center defense.
  static const SuroyBook1EndgameBoss boss =
      SuroyBook1EndgameBoss.manananggal;
  static const int hiddenBossHex = 28;

  /// Internal orientation only. Player-facing Story never names these sides.
  static const Set<int> firstEntryEdge = <int>{0, 2, 4};
  static const Set<int> oppositeEntryEdge = <int>{25, 27, 29};

  static const Set<int> initialRevealHexes = <int>{
    aswangStartHex,
    kapreAnchorHex,
    tikbalangStartHex,
    duwendeStartHex,
  };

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
        id: 'book1.endgame.biringan.wave.1',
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
        id: 'book1.endgame.biringan.wave.2',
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
        id: 'book1.endgame.biringan.wave.3',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 3,
        storyCaption: 'Biringan closes from both directions.',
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

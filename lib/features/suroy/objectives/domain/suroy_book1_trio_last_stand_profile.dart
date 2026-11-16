import 'suroy_objective_pressure.dart';

/// Authored Chapter 18 pressure while Bakunawa remains concealed.
///
/// These are ordinary GABA manifestations routed through the existing Story
/// spawn and hostile-turn systems. They do not introduce a second encounter
/// engine or reveal the later Bakunawa owner.
class SuroyBook1TrioLastStandProfile {
  const SuroyBook1TrioLastStandProfile._();

  static const String pressureId =
      'book1.endgame.siquijor.trio_last_stand';

  /// Prefer the physical right side that produced the unseen Kapre ambush,
  /// with the opposite edge retained as a capacity-safe fallback.
  static const List<int> spawnCandidates = <int>[
    25,
    27,
    29,
    24,
    26,
    28,
    23,
    21,
    19,
    0,
    2,
    4,
    1,
    3,
    5,
  ];

  static int sequenceFor({
    required int response,
    required int pressureBeat,
  }) {
    if (response < 1 || response > 3 ||
        pressureBeat < 1 || pressureBeat > 2) {
      throw RangeError('Trio Last Stand pressure is outside K.10.64.');
    }
    return ((response - 1) * 2) + pressureBeat;
  }

  /// First-beat IDs stay compatible with K.10.62/K.10.63 runtime snapshots.
  static String waveIdFor({
    required int response,
    required int pressureBeat,
  }) =>
      pressureBeat == 1
          ? '$pressureId.response.$response'
          : '$pressureId.response.$response.beat.2';

  static const SuroyObjectivePressureProfile pressure =
      SuroyObjectivePressureProfile(
    objectiveId: pressureId,
    waves: <SuroyObjectivePressureWave>[
      SuroyObjectivePressureWave(
        id: '$pressureId.response.1',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 1,
        storyCaption: 'GABA close in after Kapre falls.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.aswang, count: 1),
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.duwende, count: 1),
        ],
      ),
      SuroyObjectivePressureWave(
        id: '$pressureId.response.1.beat.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 2,
        storyCaption: 'A second group tries to split the trio.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.tiyanak, count: 1),
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.aswang, count: 1),
        ],
      ),
      SuroyObjectivePressureWave(
        id: '$pressureId.response.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 3,
        storyCaption: 'The pressure tightens around the surviving trio.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.tikbalang, count: 1),
        ],
      ),
      SuroyObjectivePressureWave(
        id: '$pressureId.response.2.beat.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 4,
        storyCaption: 'The nearest threats surge before the trio can scatter.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.duwende,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.malicious},
          ),
          SuroyGabaWaveEntry(being: SuroyGabaBeingKind.aswang, count: 1),
        ],
      ),
      SuroyObjectivePressureWave(
        id: '$pressureId.response.3',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 5,
        storyCaption: 'A final unseen force bears down on the trio.',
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
      SuroyObjectivePressureWave(
        id: '$pressureId.response.3.beat.2',
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        sequence: 6,
        storyCaption: 'The last pressure breaks against the trio.',
        entries: <SuroyGabaWaveEntry>[
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tikbalang,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.relentless},
          ),
          SuroyGabaWaveEntry(
            being: SuroyGabaBeingKind.tiyanak,
            count: 1,
            modifiers: <SuroyGabaModifier>{SuroyGabaModifier.corrupting},
          ),
        ],
      ),
    ],
  );
}

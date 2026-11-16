/// Repository-resident implementation contract for the Book 1 climax after
/// M77.36K.10.63.1 R1.
///
/// This file is deliberately code, not chat-only planning. Future work must
/// audit this contract before changing Trio Last Stand, the former Coin Shine
/// checkpoint, GABA Bakunawa reveal, Gold Kaptan Coin, Tribute, or Kaptan.
/// Definitions describe required outcomes and sequencing only; they do not
/// make an unimplemented milestone production-reachable.
enum SuroyBook1ClimaxMilestone {
  trioLastStandEnduranceAndNanaiHints,
  goldKaptanCoinAsset,
  gabaBakunawaAsset,
  kaptanAsset,
  nanaiAlitaptapBattlefieldReveal,
  baleteCoinDiscoveryPanels,
  revealedCourtRefusalDialogue,
  battleTrayTributeTutorial,
  kaptanTributeAndClimaxHandoff,
  integratedClimaxAcceptance,
}

class SuroyBook1ClimaxMilestoneDefinition {
  const SuroyBook1ClimaxMilestoneDefinition({
    required this.milestone,
    required this.id,
    required this.title,
    required this.prerequisites,
    required this.requiredOutcomes,
    required this.deferredOutcomes,
  });

  final SuroyBook1ClimaxMilestone milestone;
  final String id;
  final String title;
  final List<SuroyBook1ClimaxMilestone> prerequisites;
  final List<String> requiredOutcomes;
  final List<String> deferredOutcomes;
}

/// Locked narrative and implementation decisions approved after K.10.63.1.
abstract final class SuroyBook1ClimaxLockedContract {
  // Authoritative current correction status; K-series fields below are historical.
  static const currentCorrectionMilestone = 'SUROY CH19–CH20 Stabilization R1';
  static const currentCorrectionStatus = 'accepted: 3249 tests and visual QA';
  static const currentPlaythroughMilestone = 'Chapter 16–20 Continuous Story R1';
  static const currentPlaythroughStatus = 'implemented; validation pending';
  static const currentFeatureBoundary = 'Chapter 20 farewell and credits';
  static const roadmapMilestoneId = 'M77.36K.10.63.2';
  // Historical compatibility marker: later milestones advance the two fields
  // below but retain this K.10.68.2 handoff baseline for older regressions.
  static const lastValidatedBaseline = 'M77.36K.10.68.2';
  static const implementedThrough = 'M77.36K.10.71';
  static const nextMilestone = 'M77.36K.10.72';
  static const legacyCoinShineCheckpoint =
      'ch18.cinematic.coin_shine_fog_clear';

  static const nanaiLastStandCueCount = 3;
  static const baletePanelCount = 4;

  static const noCoinPresentationOnTrio = true;
  static const fogClearBelongsToNanaiAlitaptap = true;
  static const boyRefusesAutomaticTribute = true;
  static const playerPerformsTributeFromBattleTray = true;
  static const reuseExistingTributeInfrastructure = true;
  static const reuseExistingKaptanBakunawaClimax = true;

  static const nanaiCueIntent = <String>[
    'Response 1: warn the trio not to scatter and to protect one another.',
    'Response 2: tell the trio to break the nearest threat and move together.',
    'Response 3: identify the final response and promise to tear away the fog if they survive.',
  ];

  static const baletePanelOrder = <String>[
    'The faceless Boy searches inside the old balete tree.',
    'The Boy finds an old tied coin pouch.',
    'The Boy reveals the Gold Kaptan Coin from the pouch.',
    'Aswang, Tikbalang, and Duwende look sincerely at the Boy.',
  ];

  static const globalRules = <String>[
    'Trio Last Stand remains tense live combat and is extended through authored pressure beats, not HP inflation.',
    'Exactly three Nanai hints occur once each at the three response boundaries.',
    'No Gold Coin or Coin Shine appears on Aswang, Tikbalang, or Duwende.',
    'After Last Stand, Nanai casts a spell and her alitaptap clear all thirty Siquijor Court fog hexes.',
    'Nanai’s reveal clears the complete live Court fog canvas behind its left-to-right front; polygon gaps and lower-row zigzag residue are forbidden.',
    'The revealed Court contains many GABA Beings and dedicated GABA Bakunawa staging on the physical right.',
    'The four Balete panels play only after the Alitaptap battlefield reveal.',
    'The story returns to the same revealed live Court for dialogue about the GABA army and Bakunawa.',
    'Nanai explains Tribute; the Boy refuses; the trio answers sincerely without overriding his choice.',
    'The cinematic ends before Tribute. The player must use the Gold Kaptan Coin from the Suroy Battle Tray.',
    'Nanai alitaptap reuse the established tutorial painter, colors, orbit, wings and semantics; do not introduce substitute light dots or detached tutorial arrows.',
    'The Gold Kaptan Coin receives an explicit irreversible-offer confirmation before consumption.',
    'Existing K.10.63 Coin Shine saves migrate forward without replaying trio-mounted coins or duplicating one-shots.',
    'Every one-shot and tutorial cursor resumes safely; canonical QA composes the same state without player-storage writes.',
    'Kaptan and GABA Bakunawa reuse their existing dedicated identities and climax architecture; no parallel battle engine.',
    'Dula remains frozen and Suroy must not import or modify Dula implementation files.',
  ];
}

class SuroyBook1ClimaxMilestoneCatalog {
  const SuroyBook1ClimaxMilestoneCatalog();

  static const definitions =
      <SuroyBook1ClimaxMilestone, SuroyBook1ClimaxMilestoneDefinition>{
    SuroyBook1ClimaxMilestone.trioLastStandEnduranceAndNanaiHints:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone:
          SuroyBook1ClimaxMilestone.trioLastStandEnduranceAndNanaiHints,
      id: 'M77.36K.10.64',
      title: 'Trio Last Stand Endurance and Nanai Hints',
      prerequisites: <SuroyBook1ClimaxMilestone>[],
      requiredOutcomes: <String>[
        'Keep the existing three-response Last Stand structure and tension.',
        'Give each response at least two authored pressure beats instead of inflating enemy HP.',
        'Deliver exactly one readable Nanai hint at each response boundary.',
        'Keep normal Being-style GABA movement, attacks, action cadence, save/resume, and failure rules.',
      ],
      deferredOutcomes: <String>[
        'Alitaptap fog clear, Bakunawa reveal, panels, Tribute, and Kaptan remain unreachable.',
      ],
    ),
    SuroyBook1ClimaxMilestone.goldKaptanCoinAsset:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone: SuroyBook1ClimaxMilestone.goldKaptanCoinAsset,
      id: 'M77.36K.10.65',
      title: 'Gold Kaptan Coin Visual Identity',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.trioLastStandEnduranceAndNanaiHints,
      ],
      requiredOutcomes: <String>[
        'Create and approve one aged Gold Kaptan Coin for cinematic close-up and Battle Tray use.',
        'The coin originates only from the Balete pouch and never appears mounted over the trio.',
        'Register asset paths and sizing without granting or consuming the coin in gameplay.',
      ],
      deferredOutcomes: <String>[
        'Coin discovery, tray grant, Tribute consumption, and Kaptan manifestation remain deferred.',
      ],
    ),
    SuroyBook1ClimaxMilestone.gabaBakunawaAsset:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone: SuroyBook1ClimaxMilestone.gabaBakunawaAsset,
      id: 'M77.36K.10.66',
      title: 'GABA Bakunawa Court Asset',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.goldKaptanCoinAsset,
      ],
      requiredOutcomes: <String>[
        'Create and approve the large right-facing GABA Bakunawa Court artwork and required reveal/combat states.',
        'Bind it to the existing dedicated Bakunawa/final-battle identity, never an ordinary generic GABA kind.',
        'Validate physical-right staging and multi-hex presentation independently of live reveal progression.',
      ],
      deferredOutcomes: <String>[
        'No Bakunawa reveal checkpoint or active boss battle is entered by this asset milestone.',
      ],
    ),
    SuroyBook1ClimaxMilestone.kaptanAsset:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone: SuroyBook1ClimaxMilestone.kaptanAsset,
      id: 'M77.36K.10.67',
      title: 'Kaptan Court Asset',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.gabaBakunawaAsset,
      ],
      requiredOutcomes: <String>[
        'Create and approve Kaptan as a precolonial Visayan sky ruler rather than a Greek deity copy.',
        'Provide Tribute arrival, idle, movement, attack, hit, departure/defeat, and victory presentation states.',
        'Bind artwork to the existing Kaptan identity without making Tribute reachable.',
      ],
      deferredOutcomes: <String>[
        'Battle Tray tutorial, Coin consumption, manifestation, and climax handoff remain deferred.',
      ],
    ),
    SuroyBook1ClimaxMilestone.nanaiAlitaptapBattlefieldReveal:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone:
          SuroyBook1ClimaxMilestone.nanaiAlitaptapBattlefieldReveal,
      id: 'M77.36K.10.68',
      title: 'Nanai Alitaptap Battlefield Reveal',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.kaptanAsset,
      ],
      requiredOutcomes: <String>[
        'Replace the trio-mounted Coin Shine presentation with Nanai spellcasting and alitaptap.',
        'Clear and persist all thirty fog hexes through the alitaptap sweep.',
        'Reveal many GABA Beings and GABA Bakunawa on the Court physical right while commands remain blocked.',
        'Project existing Coin Shine checkpoint saves safely into this one-shot exactly once.',
      ],
      deferredOutcomes: <String>[
        'Balete panels, refusal dialogue, player tutorial, Tribute, and active final combat remain deferred.',
      ],
    ),
    SuroyBook1ClimaxMilestone.baleteCoinDiscoveryPanels:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone: SuroyBook1ClimaxMilestone.baleteCoinDiscoveryPanels,
      id: 'M77.36K.10.69',
      title: 'Balete Gold Coin Discovery Panels',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.nanaiAlitaptapBattlefieldReveal,
      ],
      requiredOutcomes: <String>[
        'Play exactly four resumable panels in the locked Balete panel order.',
        'Use four dedicated full-screen cinematic artworks; runtime sprite '
            'collages and code-painted substitute props are forbidden.',
        'Keep the Boy faceless and show one pouch containing one Gold Kaptan Coin.',
        'End on the sincere trio looking at the Boy, then return to the revealed Court.',
      ],
      deferredOutcomes: <String>[
        'Do not grant the Coin, start the refusal dialogue, or enter Tribute in this panel milestone.',
      ],
    ),
    SuroyBook1ClimaxMilestone.revealedCourtRefusalDialogue:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone:
          SuroyBook1ClimaxMilestone.revealedCourtRefusalDialogue,
      id: 'M77.36K.10.70',
      title: 'Revealed Court Dialogue and Boy Refusal',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.baleteCoinDiscoveryPanels,
      ],
      requiredOutcomes: <String>[
        'Use Court-only cinematic dialogue over the revealed GABA army and Bakunawa.',
        'Nanai explains how Tribute can call Kaptan and that the offered Coin cannot return.',
        'The Boy refuses; Aswang, Tikbalang, and Duwende answer sincerely without forcing consent.',
        'End with the choice unresolved so the player performs the next action.',
      ],
      deferredOutcomes: <String>[
        'No automatic Coin use, Tribute transaction, Kaptan summon, or hostile handoff.',
      ],
    ),
    SuroyBook1ClimaxMilestone.battleTrayTributeTutorial:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone: SuroyBook1ClimaxMilestone.battleTrayTributeTutorial,
      id: 'M77.36K.10.71',
      title: 'Gold Coin Battle Tray and Alitaptap Tribute Tutorial',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.revealedCourtRefusalDialogue,
      ],
      requiredOutcomes: <String>[
        'Atomically grant the discovered Gold Kaptan Coin to the Suroy Battle Tray before returning control.',
        'Guide the player to select the Gold Coin in the visible bottom Battle Tray, hold it, and choose Tribute Summon on its real action ring.',
        'After Tribute Summon, let the player select Aswang, Duwende, and Tikbalang on the Court before committing the Tribute.',
        'Keep Pass, hostile handoff, and unrelated Court commands blocked until the guided choice completes.',
      ],
      deferredOutcomes: <String>[
        'Confirmation arms Tribute but Kaptan manifestation and final-battle handoff remain deferred.',
      ],
    ),
    SuroyBook1ClimaxMilestone.kaptanTributeAndClimaxHandoff:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone:
          SuroyBook1ClimaxMilestone.kaptanTributeAndClimaxHandoff,
      id: 'M77.36K.10.72',
      title: 'Kaptan Tribute Transaction and Climax Handoff',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.battleTrayTributeTutorial,
      ],
      requiredOutcomes: <String>[
        'Reuse the existing Tribute transaction and consume the Gold Kaptan Coin exactly once after a durable commit.',
        'Play Kaptan Tribute arrival on the live Court and preserve the reached trio/battlefield owners.',
        'Hand off to the existing Kaptan/GABA Bakunawa climax runtime without a parallel engine.',
        'Rollback a failed commit so the Coin and armed Tribute remain safely retryable.',
      ],
      deferredOutcomes: <String>[
        'Do not redesign established Holy Rain, anchor, exposed-phase, or victory mechanics.',
      ],
    ),
    SuroyBook1ClimaxMilestone.integratedClimaxAcceptance:
        SuroyBook1ClimaxMilestoneDefinition(
      milestone: SuroyBook1ClimaxMilestone.integratedClimaxAcceptance,
      id: 'M77.36K.10.73',
      title: 'Integrated Climax Acceptance and Compatibility',
      prerequisites: <SuroyBook1ClimaxMilestone>[
        SuroyBook1ClimaxMilestone.kaptanTributeAndClimaxHandoff,
      ],
      requiredOutcomes: <String>[
        'Validate the complete K.10.64 through K.10.72 vertical slice in Story and canonical QA.',
        'Validate resume at every response, reveal, panel, dialogue, tutorial, Tribute, and handoff cursor.',
        'Validate Reduce Motion, phone readability, Court occupancy, asset bounds, and performance.',
        'Keep Dula hashes unchanged and reject generic Manananggal or Bakunawa architecture branches.',
      ],
      deferredOutcomes: <String>[
        'Replay mode, economy additions, and unrelated post-climax chapters remain separate projects.',
      ],
    ),
  };

  SuroyBook1ClimaxMilestoneDefinition definitionFor(
    SuroyBook1ClimaxMilestone milestone,
  ) => definitions[milestone]!;
}

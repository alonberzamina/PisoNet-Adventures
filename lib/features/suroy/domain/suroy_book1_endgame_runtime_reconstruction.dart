import 'suroy_book1_endgame_phase.dart';

enum SuroyBook1EndgameObjectiveResumeMode { none, holdGroundFresh, bossCombat, postBoss, cinematic, lastStand, battlefieldReveal, tribute }
enum SuroyBook1EndgameFogResumeMode { preserveExploration, authoredArrivalReveal, normalFog, authoredFogClear, fullBattlefieldVisible }
enum SuroyBook1EndgameCooldownResumePolicy { preservePersisted, resetForFreshPhase }
enum SuroyBook1EndgamePartyRoster { fullEndgameParty, trioAfterKapre }
enum SuroyBook1EndgameBossPresence { none, tiyanak, manananggal, sirena, bakunawaAuthoredReveal }

class SuroyBook1EndgameRuntimeReconstruction {
  const SuroyBook1EndgameRuntimeReconstruction({
    required this.phase,
    required this.partyRoster,
    required this.objectiveMode,
    required this.fogMode,
    required this.cooldownPolicy,
    required this.bossPresence,
    this.oneShotEventId,
    this.resumeAfterOneShot = false,
  });
  final SuroyBook1EndgamePhase phase;
  final SuroyBook1EndgamePartyRoster partyRoster;
  final SuroyBook1EndgameObjectiveResumeMode objectiveMode;
  final SuroyBook1EndgameFogResumeMode fogMode;
  final SuroyBook1EndgameCooldownResumePolicy cooldownPolicy;
  final SuroyBook1EndgameBossPresence bossPresence;
  final String? oneShotEventId;
  final bool resumeAfterOneShot;
}

class SuroyBook1EndgameRuntimeReconstructionCatalog {
  const SuroyBook1EndgameRuntimeReconstructionCatalog();
  static const definitions = <SuroyBook1EndgamePhase, SuroyBook1EndgameRuntimeReconstruction>{
    SuroyBook1EndgamePhase.ch16SiquijorPreTeleport: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.none, fogMode: SuroyBook1EndgameFogResumeMode.preserveExploration, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none, oneShotEventId: 'ch16.teleport.siquijor_to_davao'),
    SuroyBook1EndgamePhase.ch16DavaoArrival: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16DavaoArrival, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.none, fogMode: SuroyBook1EndgameFogResumeMode.authoredArrivalReveal, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.resetForFreshPhase, bossPresence: SuroyBook1EndgameBossPresence.none, oneShotEventId: 'ch16.teleport.siquijor_to_davao', resumeAfterOneShot: true),
    SuroyBook1EndgamePhase.ch16DavaoHoldGround: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.holdGroundFresh, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none),
    SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.bossCombat, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.tiyanak),
    SuroyBook1EndgamePhase.ch16BiringanArrival: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16BiringanArrival, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.none, fogMode: SuroyBook1EndgameFogResumeMode.authoredArrivalReveal, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.resetForFreshPhase, bossPresence: SuroyBook1EndgameBossPresence.none, oneShotEventId: 'ch16.teleport.davao_to_biringan', resumeAfterOneShot: true),
    SuroyBook1EndgamePhase.ch16BiringanHoldGround: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.holdGroundFresh, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none),
    SuroyBook1EndgamePhase.ch16BiringanManananggalBoss: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.bossCombat, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.manananggal),
    SuroyBook1EndgamePhase.ch16SiquijorReturn: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch16SiquijorReturn, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.none, fogMode: SuroyBook1EndgameFogResumeMode.authoredArrivalReveal, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.resetForFreshPhase, bossPresence: SuroyBook1EndgameBossPresence.none, oneShotEventId: 'ch16.teleport.biringan_to_siquijor', resumeAfterOneShot: true),
    SuroyBook1EndgamePhase.ch17SiquijorHoldGround: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.holdGroundFresh, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none),
    SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.bossCombat, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.sirena),
    SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated, partyRoster: SuroyBook1EndgamePartyRoster.fullEndgameParty, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.postBoss, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none),
    SuroyBook1EndgamePhase.ch17KapreDefeatCinematic: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch17KapreDefeatCinematic, partyRoster: SuroyBook1EndgamePartyRoster.trioAfterKapre, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.cinematic, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none, oneShotEventId: 'ch17.cinematic.kapre_defeat', resumeAfterOneShot: true),
    SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand, partyRoster: SuroyBook1EndgamePartyRoster.trioAfterKapre, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.lastStand, fogMode: SuroyBook1EndgameFogResumeMode.normalFog, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none),
    SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic, partyRoster: SuroyBook1EndgamePartyRoster.trioAfterKapre, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.cinematic, fogMode: SuroyBook1EndgameFogResumeMode.authoredFogClear, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.none, oneShotEventId: 'ch18.cinematic.coin_shine_fog_clear', resumeAfterOneShot: true),
    SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal, partyRoster: SuroyBook1EndgamePartyRoster.trioAfterKapre, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.battlefieldReveal, fogMode: SuroyBook1EndgameFogResumeMode.fullBattlefieldVisible, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.bakunawaAuthoredReveal, oneShotEventId: 'ch18.cinematic.nanai_alitaptap_battlefield_reveal', resumeAfterOneShot: true),
    SuroyBook1EndgamePhase.ch19KaptanTributeCinematic: SuroyBook1EndgameRuntimeReconstruction(phase: SuroyBook1EndgamePhase.ch19KaptanTributeCinematic, partyRoster: SuroyBook1EndgamePartyRoster.trioAfterKapre, objectiveMode: SuroyBook1EndgameObjectiveResumeMode.tribute, fogMode: SuroyBook1EndgameFogResumeMode.fullBattlefieldVisible, cooldownPolicy: SuroyBook1EndgameCooldownResumePolicy.preservePersisted, bossPresence: SuroyBook1EndgameBossPresence.bakunawaAuthoredReveal, oneShotEventId: 'ch19.cinematic.kaptan_tribute'),
  };
  SuroyBook1EndgameRuntimeReconstruction definitionFor(SuroyBook1EndgamePhase phase) => definitions[phase]!;
}

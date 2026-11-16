import 'suroy_campaign_state.dart';

enum SuroyBook1EndgamePhase {
  ch16SiquijorPreTeleport,
  ch16DavaoArrival,
  ch16DavaoHoldGround,
  ch16DavaoTiyanakBoss,
  ch16BiringanArrival,
  ch16BiringanHoldGround,
  ch16BiringanManananggalBoss,
  ch16SiquijorReturn,
  ch17SiquijorHoldGround,
  ch17SiquijorSirenaBoss,
  ch17SiquijorSirenaDefeated,
  ch17KapreDefeatCinematic,
  ch18SiquijorTrioLastStand,
  ch18CoinShineFogClearCinematic,
  ch18SiquijorBakunawaReveal,
  ch19KaptanTributeCinematic,
}

class SuroyBook1EndgamePhaseDefinition {
  const SuroyBook1EndgamePhaseDefinition({
    required this.phase,
    required this.savepointId,
    required this.chapterId,
    required this.mapId,
    required this.nanaiCueId,
    this.isCinematic = false,
  });

  final SuroyBook1EndgamePhase phase;
  final String savepointId;
  final String chapterId;
  final String mapId;
  final String nanaiCueId;
  final bool isCinematic;
}

class SuroyBook1EndgamePhaseCatalog {
  const SuroyBook1EndgamePhaseCatalog();

  static const definitions =
      <SuroyBook1EndgamePhase, SuroyBook1EndgamePhaseDefinition>{
    SuroyBook1EndgamePhase.ch16SiquijorPreTeleport:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport,
      savepointId: 'ch16.siquijor.pre_teleport',
      chapterId: 'chapter_16',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch16.siquijor.pre_teleport',
    ),
    SuroyBook1EndgamePhase.ch16DavaoArrival:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16DavaoArrival,
      savepointId: 'ch16.davao.arrival',
      chapterId: 'chapter_16',
      mapId: 'davao',
      nanaiCueId: 'nanai.ch16.davao.arrival',
    ),
    SuroyBook1EndgamePhase.ch16DavaoHoldGround:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      savepointId: 'ch16.davao.hold_ground',
      chapterId: 'chapter_16',
      mapId: 'davao',
      nanaiCueId: 'nanai.ch16.davao.hold_ground',
    ),
    SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss,
      savepointId: 'ch16.davao.tiyanak_boss',
      chapterId: 'chapter_16',
      mapId: 'davao',
      nanaiCueId: 'nanai.ch16.davao.tiyanak_boss',
    ),
    SuroyBook1EndgamePhase.ch16BiringanArrival:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16BiringanArrival,
      savepointId: 'ch16.biringan.arrival',
      chapterId: 'chapter_16',
      mapId: 'biringan',
      nanaiCueId: 'nanai.ch16.biringan.arrival',
    ),
    SuroyBook1EndgamePhase.ch16BiringanHoldGround:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      savepointId: 'ch16.biringan.hold_ground',
      chapterId: 'chapter_16',
      mapId: 'biringan',
      nanaiCueId: 'nanai.ch16.biringan.hold_ground',
    ),
    SuroyBook1EndgamePhase.ch16BiringanManananggalBoss:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss,
      savepointId: 'ch16.biringan.manananggal_boss',
      chapterId: 'chapter_16',
      mapId: 'biringan',
      nanaiCueId: 'nanai.ch16.biringan.manananggal_boss',
    ),
    SuroyBook1EndgamePhase.ch16SiquijorReturn:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch16SiquijorReturn,
      savepointId: 'ch16.siquijor.return',
      chapterId: 'chapter_16',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch16.siquijor.return',
    ),
    SuroyBook1EndgamePhase.ch17SiquijorHoldGround:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
      savepointId: 'ch17.siquijor.hold_ground',
      chapterId: 'chapter_17',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch17.siquijor.hold_ground',
    ),
    SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      savepointId: 'ch17.siquijor.sirena_boss',
      chapterId: 'chapter_17',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch17.siquijor.sirena_boss',
    ),
    SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
      savepointId: 'ch17.siquijor.sirena_defeated',
      chapterId: 'chapter_17',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch17.siquijor.sirena_defeated',
    ),
    SuroyBook1EndgamePhase.ch17KapreDefeatCinematic:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch17KapreDefeatCinematic,
      savepointId: 'ch17.cinematic.kapre_defeat',
      chapterId: 'chapter_17',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch17.cinematic.kapre_defeat',
      isCinematic: true,
    ),
    SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
      savepointId: 'ch18.siquijor.trio_last_stand',
      chapterId: 'chapter_18',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch18.siquijor.trio_last_stand',
    ),
    SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic,
      savepointId: 'ch18.cinematic.coin_shine_fog_clear',
      chapterId: 'chapter_18',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch18.cinematic.coin_shine_fog_clear',
      isCinematic: true,
    ),
    SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      savepointId: 'ch18.siquijor.bakunawa_reveal',
      chapterId: 'chapter_18',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch18.siquijor.bakunawa_reveal',
    ),
    SuroyBook1EndgamePhase.ch19KaptanTributeCinematic:
        SuroyBook1EndgamePhaseDefinition(
      phase: SuroyBook1EndgamePhase.ch19KaptanTributeCinematic,
      savepointId: 'ch19.cinematic.kaptan_tribute',
      chapterId: 'chapter_19',
      mapId: 'siquijor',
      nanaiCueId: 'nanai.ch19.cinematic.kaptan_tribute',
      isCinematic: true,
    ),
  };

  SuroyBook1EndgamePhaseDefinition definitionFor(
    SuroyBook1EndgamePhase phase,
  ) => definitions[phase]!;

  SuroyBook1EndgamePhase? phaseForSavepointId(String? id) {
    if (id == null || id.isEmpty) return null;
    for (final entry in definitions.entries) {
      if (entry.value.savepointId == id) return entry.key;
    }
    return null;
  }

  SuroyBook1EndgamePhase? phaseForCampaign(SuroyCampaignState campaign) =>
      phaseForSavepointId(campaign.activeCheckpointId);

  SuroyCampaignState stampSavepoint({
    required SuroyCampaignState campaign,
    required SuroyBook1EndgamePhase phase,
  }) {
    final definition = definitionFor(phase);
    return campaign.copyWith(
      currentChapterId: definition.chapterId,
      activeCheckpointId: definition.savepointId,
    );
  }
}

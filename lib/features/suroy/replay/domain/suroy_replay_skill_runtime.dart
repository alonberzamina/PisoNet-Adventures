import '../../pve/domain/suroy_aswang_skill_state.dart';
import '../../pve/domain/suroy_duwende_skill_state.dart';
import '../../pve/domain/suroy_kapre_skill_state.dart';
import '../../pve/domain/suroy_manananggal_skill_state.dart';
import '../../pve/domain/suroy_player_being.dart';
import '../../pve/domain/suroy_pve_status_state.dart';
import '../../pve/domain/suroy_sirena_skill_state.dart';
import '../../pve/domain/suroy_tikbalang_skill_state.dart';

enum SuroyReplaySkillId {
  aswangKalmot,
  aswangTikTik,
  aswangBalatKayo,
  tikbalangSipa,
  tikbalangIkotIkot,
  tikbalangHagisSanga,
  kapreHampas,
  kapreUsok,
  manananggalDagit,
  manananggalHagupit,
  manananggalPagaspas,
  duwendePitikBato,
  duwendePunso,
  duwendeTabiTabiPo,
  sirenaBuntotHampas,
  sirenaFlashFlood,
  sirenaLuringSong,
  tiyanakKagat,
  tiyanakTaeThrow,
  tiyanakBakho,
}

class SuroyReplaySkillDefinition {
  const SuroyReplaySkillDefinition({
    required this.id,
    required this.label,
    this.requiresEnemyTarget = false,
    this.targetsEnemyHex = false,
  });

  final SuroyReplaySkillId id;
  final String label;
  final bool requiresEnemyTarget;
  final bool targetsEnemyHex;
}

class SuroyReplaySkillCatalog {
  const SuroyReplaySkillCatalog._();

  static const Map<SuroyPlayerBeingKind, List<SuroyReplaySkillDefinition>>
      byBeing = <SuroyPlayerBeingKind, List<SuroyReplaySkillDefinition>>{
    SuroyPlayerBeingKind.aswang: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.aswangKalmot,
        label: 'KALMOT',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.aswangTikTik,
        label: 'TIK-TIK',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.aswangBalatKayo,
        label: 'BALAT-KAYO',
      ),
    ],
    SuroyPlayerBeingKind.tikbalang: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.tikbalangSipa,
        label: 'SIPA',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.tikbalangIkotIkot,
        label: 'IKOT-IKOT',
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.tikbalangHagisSanga,
        label: 'HAGIS-SANGA',
        requiresEnemyTarget: true,
      ),
    ],
    SuroyPlayerBeingKind.kapre: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.kapreHampas,
        label: 'HAMPAS',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.kapreUsok,
        label: 'USOK',
        requiresEnemyTarget: true,
        targetsEnemyHex: true,
      ),
    ],
    SuroyPlayerBeingKind.manananggal: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.manananggalDagit,
        label: 'DAGIT',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.manananggalHagupit,
        label: 'HAGUPIT',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.manananggalPagaspas,
        label: 'PAGASPAS',
      ),
    ],
    SuroyPlayerBeingKind.duwende: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.duwendePitikBato,
        label: 'PITIK-BATO',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.duwendePunso,
        label: 'PUNSO',
        requiresEnemyTarget: true,
        targetsEnemyHex: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.duwendeTabiTabiPo,
        label: 'TABI-TABI PO',
      ),
    ],
    SuroyPlayerBeingKind.sirena: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.sirenaBuntotHampas,
        label: 'BUNTOT-HAMPAS',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.sirenaFlashFlood,
        label: 'FLASH FLOOD',
        requiresEnemyTarget: true,
        targetsEnemyHex: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.sirenaLuringSong,
        label: 'LURING SONG',
        requiresEnemyTarget: true,
      ),
    ],
    SuroyPlayerBeingKind.tiyanak: <SuroyReplaySkillDefinition>[
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.tiyanakKagat,
        label: 'KAGAT',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.tiyanakTaeThrow,
        label: 'TAE THROW',
        requiresEnemyTarget: true,
      ),
      SuroyReplaySkillDefinition(
        id: SuroyReplaySkillId.tiyanakBakho,
        label: 'BAKHO',
      ),
    ],
  };

  static List<SuroyReplaySkillDefinition> forBeing(
    SuroyPlayerBeingKind kind,
  ) =>
      byBeing[kind] ?? const <SuroyReplaySkillDefinition>[];
}

class SuroyReplaySkillState {
  const SuroyReplaySkillState({
    this.aswang = const SuroyAswangSkillState(),
    this.tikbalang = const SuroyTikbalangSkillState(),
    this.kapre = const SuroyKapreSkillState(),
    this.manananggal = const SuroyManananggalSkillState(),
    this.duwende = const SuroyDuwendeSkillState(),
    this.sirena = const SuroySirenaSkillState(),
    this.status = const SuroyPveStatusState(),
    this.bakhoMobilityHexes = const <int>{},
  });

  final SuroyAswangSkillState aswang;
  final SuroyTikbalangSkillState tikbalang;
  final SuroyKapreSkillState kapre;
  final SuroyManananggalSkillState manananggal;
  final SuroyDuwendeSkillState duwende;
  final SuroySirenaSkillState sirena;
  final SuroyPveStatusState status;
  final Set<int> bakhoMobilityHexes;

  SuroyReplaySkillState copyWith({
    SuroyAswangSkillState? aswang,
    SuroyTikbalangSkillState? tikbalang,
    SuroyKapreSkillState? kapre,
    SuroyManananggalSkillState? manananggal,
    SuroyDuwendeSkillState? duwende,
    SuroySirenaSkillState? sirena,
    SuroyPveStatusState? status,
    Set<int>? bakhoMobilityHexes,
  }) =>
      SuroyReplaySkillState(
        aswang: aswang ?? this.aswang,
        tikbalang: tikbalang ?? this.tikbalang,
        kapre: kapre ?? this.kapre,
        manananggal: manananggal ?? this.manananggal,
        duwende: duwende ?? this.duwende,
        sirena: sirena ?? this.sirena,
        status: status ?? this.status,
        bakhoMobilityHexes:
            bakhoMobilityHexes ?? this.bakhoMobilityHexes,
      );
}

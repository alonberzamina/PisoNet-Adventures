import '../pve/domain/suroy_duwende_skill_state.dart';
import '../objectives/domain/suroy_objective_engine.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
import '../pve/domain/suroy_aswang_skill_state.dart';
import '../pve/domain/suroy_book1_boss_skill_state.dart';
import '../pve/domain/suroy_kapre_skill_state.dart';
import '../pve/domain/suroy_manananggal_skill_state.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import '../pve/domain/suroy_pve_status_state.dart';
import '../pve/domain/suroy_pve_turn_state.dart';
import '../pve/domain/suroy_sirena_skill_state.dart';
import '../pve/domain/suroy_tikbalang_skill_state.dart';
import 'suroy_book1_endgame_encounter_repository.dart';
import 'suroy_book1_endgame_runtime_state_codec.dart';

/// Phase-scoped persistence facade for the existing Suroy runtime owners.
///
/// This class only captures, stores, loads, and decodes state. It does not own
/// party persistence and never runs encounter or story behavior.
class SuroyBook1EndgameRuntimeStateRepository {
  const SuroyBook1EndgameRuntimeStateRepository({
    this.snapshotRepository = const SuroyBook1EndgameEncounterRepository(),
  });

  final SuroyBook1EndgameEncounterRepository snapshotRepository;

  Future<SuroyBook1EndgameDecodedRuntimeState?> loadForPhase(
    String canonicalPhaseId,
  ) async {
    final snapshot = await snapshotRepository.loadForPhase(canonicalPhaseId);
    if (snapshot == null) return null;
    return SuroyBook1EndgameRuntimeStateCodec.restore(snapshot);
  }

  Future<bool> saveRuntime({
    required String canonicalPhaseId,
    required String mapId,
    required String traySignature,
    SuroyObjectiveState? objective,
    SuroyObjectivePressureState? pressure,
    SuroyPveRuntimeState? pveRuntime,
    SuroyPveTurnState? combatTurn,
    SuroyPveStatusState? pveStatus,
    SuroyBook1BossSkillState? book1BossSkill,
    SuroyAswangSkillState? aswangSkill,
    SuroyTikbalangSkillState? tikbalangSkill,
    SuroyKapreSkillState? kapreSkill,
    SuroyManananggalSkillState? playerManananggalSkill,
    SuroySirenaSkillState? sirenaSkill,
    SuroyDuwendeSkillState? duwendeSkill,
    int? endgameActionsRemaining,
    Set<String> consumedOneShotIds = const <String>{},
  }) async {
    try {
      final snapshot = SuroyBook1EndgameRuntimeStateCodec.capture(
        canonicalPhaseId: canonicalPhaseId,
        mapId: mapId,
        traySignature: traySignature,
        objective: objective,
        pressure: pressure,
        pveRuntime: pveRuntime,
        combatTurn: combatTurn,
        pveStatus: pveStatus,
        book1BossSkill: book1BossSkill,
        aswangSkill: aswangSkill,
        tikbalangSkill: tikbalangSkill,
        kapreSkill: kapreSkill,
        playerManananggalSkill: playerManananggalSkill,
        sirenaSkill: sirenaSkill,
        duwendeSkill: duwendeSkill,
        endgameActionsRemaining: endgameActionsRemaining,
        consumedOneShotIds: consumedOneShotIds,
      );
      return await snapshotRepository.save(snapshot);
    } on Object {
      return false;
    }
  }

  Future<bool> clearForPhase(String canonicalPhaseId) =>
      snapshotRepository.clearForPhase(canonicalPhaseId);
}

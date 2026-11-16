import 'suroy_sirena_boss_encounter_state.dart';

class SuroyBook1BossSkillState {
  const SuroyBook1BossSkillState({
    this.sirenaEncounterByBoss = const <String, SuroySirenaBossEncounterState>{},
    this.tiyanakBakhoUsedBossIds = const <String>{},
    this.pagaspasLastUsedRoundByBoss = const <String, int>{},
  });

  final Map<String, SuroySirenaBossEncounterState> sirenaEncounterByBoss;

  SuroyBook1BossSkillState withSirenaEncounter(String bossId,
      SuroySirenaBossEncounterState encounter) {
    if (bossId.trim().isEmpty) throw ArgumentError.value(bossId);
    return SuroyBook1BossSkillState(
      sirenaEncounterByBoss: Map.unmodifiable({...sirenaEncounterByBoss, bossId: encounter}),
      tiyanakBakhoUsedBossIds: tiyanakBakhoUsedBossIds,
      pagaspasLastUsedRoundByBoss: pagaspasLastUsedRoundByBoss);
  }

  SuroyBook1BossSkillState withoutSirenaEncounter(String bossId) {
    if (!sirenaEncounterByBoss.containsKey(bossId)) return this;
    final encounters = <String, SuroySirenaBossEncounterState>{
      ...sirenaEncounterByBoss,
    }..remove(bossId);
    return SuroyBook1BossSkillState(
      sirenaEncounterByBoss: Map.unmodifiable(encounters),
      tiyanakBakhoUsedBossIds: tiyanakBakhoUsedBossIds,
      pagaspasLastUsedRoundByBoss: pagaspasLastUsedRoundByBoss,
    );
  }

  final Map<String, int> pagaspasLastUsedRoundByBoss;
  final Set<String> tiyanakBakhoUsedBossIds;

  SuroyBook1BossSkillState useTiyanakBakho(String runtimeId) =>
      SuroyBook1BossSkillState(
        sirenaEncounterByBoss: sirenaEncounterByBoss,
        pagaspasLastUsedRoundByBoss: pagaspasLastUsedRoundByBoss,
        tiyanakBakhoUsedBossIds: Set<String>.unmodifiable(
          <String>{...tiyanakBakhoUsedBossIds, runtimeId}),
      );

  bool isPagaspasOnCooldown(String runtimeId, int round) {
    final last = pagaspasLastUsedRoundByBoss[runtimeId];
    return last != null && round < last + 2;
  }

  int? pagaspasReadyRound(String runtimeId) {
    final last = pagaspasLastUsedRoundByBoss[runtimeId];
    return last == null ? null : last + 2;
  }

  SuroyBook1BossSkillState usePagaspas({
    required String runtimeId,
    required int round,
  }) =>
      SuroyBook1BossSkillState(
        sirenaEncounterByBoss: sirenaEncounterByBoss,
        tiyanakBakhoUsedBossIds: tiyanakBakhoUsedBossIds,
        pagaspasLastUsedRoundByBoss: Map<String, int>.unmodifiable(
          <String, int>{...pagaspasLastUsedRoundByBoss, runtimeId: round},
        ),
      );
}

import 'suroy_aswang_skill_contract.dart';

class SuroyAswangSkillState {
  const SuroyAswangSkillState({
    this.balatKayoActivatedRoundByBeing = const <String, int>{},
    this.balatKayoLastUsedRoundByBeing = const <String, int>{},
  });

  final Map<String, int> balatKayoActivatedRoundByBeing;
  final Map<String, int> balatKayoLastUsedRoundByBeing;

  bool isBalatKayoActive(String runtimeId) =>
      balatKayoActivatedRoundByBeing.containsKey(runtimeId);

  bool isBalatKayoOnCooldown(String runtimeId, int round) {
    final used = balatKayoLastUsedRoundByBeing[runtimeId];
    if (used == null) return false;
    return round < used + SuroyAswangSkillContract.balatKayoReuseRounds;
  }

  int? balatKayoReadyRound(String runtimeId) {
    final used = balatKayoLastUsedRoundByBeing[runtimeId];
    if (used == null) return null;
    return used + SuroyAswangSkillContract.balatKayoReuseRounds;
  }

  SuroyAswangSkillState activateBalatKayo(
    String runtimeId,
    int round,
  ) {
    return SuroyAswangSkillState(
      balatKayoActivatedRoundByBeing: Map.unmodifiable(
        <String, int>{
          ...balatKayoActivatedRoundByBeing,
          runtimeId: round,
        },
      ),
      balatKayoLastUsedRoundByBeing: Map.unmodifiable(
        <String, int>{
          ...balatKayoLastUsedRoundByBeing,
          runtimeId: round,
        },
      ),
    );
  }

  SuroyAswangSkillState beginPlayerRound(int round) {
    final active = <String, int>{
      for (final entry in balatKayoActivatedRoundByBeing.entries)
        if (entry.value >= round) entry.key: entry.value,
    };
    return SuroyAswangSkillState(
      balatKayoActivatedRoundByBeing: Map.unmodifiable(active),
      balatKayoLastUsedRoundByBeing: balatKayoLastUsedRoundByBeing,
    );
  }

  SuroyAswangSkillState revealBalatKayo(String runtimeId) {
    if (!isBalatKayoActive(runtimeId)) return this;
    final active = <String, int>{...balatKayoActivatedRoundByBeing}
      ..remove(runtimeId);
    return SuroyAswangSkillState(
      balatKayoActivatedRoundByBeing: Map.unmodifiable(active),
      balatKayoLastUsedRoundByBeing: balatKayoLastUsedRoundByBeing,
    );
  }
}

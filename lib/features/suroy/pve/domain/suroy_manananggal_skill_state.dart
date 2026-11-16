class SuroyManananggalSkillState {
  const SuroyManananggalSkillState({
    this.pagaspasLastUsedRoundByBeingId = const <String, int>{},
  });

  final Map<String, int> pagaspasLastUsedRoundByBeingId;

  bool isPagaspasOnCooldown(String runtimeId, int round) {
    final lastUsed = pagaspasLastUsedRoundByBeingId[runtimeId];
    if (lastUsed == null) return false;
    return round < lastUsed + 2;
  }

  int? pagaspasReadyRound(String runtimeId) {
    final lastUsed = pagaspasLastUsedRoundByBeingId[runtimeId];
    return lastUsed == null ? null : lastUsed + 2;
  }

  SuroyManananggalSkillState usePagaspas({
    required String runtimeId,
    required int round,
  }) {
    return SuroyManananggalSkillState(
      pagaspasLastUsedRoundByBeingId: Map<String, int>.unmodifiable(
        <String, int>{
          ...pagaspasLastUsedRoundByBeingId,
          runtimeId: round,
        },
      ),
    );
  }
}

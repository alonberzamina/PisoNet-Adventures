import 'suroy_sirena_skill_contract.dart';
import 'suroy_terrain_dispersion.dart';

class SuroyFlashFloodField {
  const SuroyFlashFloodField({
    required this.sourceRuntimeId,
    required this.centerHex,
    required this.hexes,
    required this.remainingRoundTransitions,
  });

  final String sourceRuntimeId;
  final int centerHex;
  final Set<int> hexes;
  final int remainingRoundTransitions;

  SuroyFlashFloodField copyWith({
    int? remainingRoundTransitions,
  }) =>
      SuroyFlashFloodField(
        sourceRuntimeId: sourceRuntimeId,
        centerHex: centerHex,
        hexes: hexes,
        remainingRoundTransitions:
            remainingRoundTransitions ?? this.remainingRoundTransitions,
      );
}

class SuroySirenaSkillState {
  const SuroySirenaSkillState({
    this.flashFloodBySirenaId = const <String, SuroyFlashFloodField>{},
    this.luringSongLastUsedRoundByBeingId = const <String, int>{},
  });

  final Map<String, SuroyFlashFloodField> flashFloodBySirenaId;
  final Map<String, int> luringSongLastUsedRoundByBeingId;

  Set<int> get waterHexes => <int>{
        for (final field in flashFloodBySirenaId.values) ...field.hexes,
      };

  bool hasActiveFlashFlood(String runtimeId) =>
      flashFloodBySirenaId.containsKey(runtimeId);

  bool isInsideFlashFlood(int hex) => waterHexes.contains(hex);

  bool isLuringSongOnCooldown(String runtimeId, int round) {
    final used = luringSongLastUsedRoundByBeingId[runtimeId];
    return used != null &&
        round < used + SuroySirenaSkillContract.luringSongReuseRounds;
  }

  int? luringSongReadyRound(String runtimeId) {
    final used = luringSongLastUsedRoundByBeingId[runtimeId];
    return used == null
        ? null
        : used + SuroySirenaSkillContract.luringSongReuseRounds;
  }

  SuroySirenaSkillState activateFlashFlood({
    required String runtimeId,
    required int centerHex,
    required Set<int> hexes,
  }) =>
      SuroySirenaSkillState(
        flashFloodBySirenaId:
            Map<String, SuroyFlashFloodField>.unmodifiable(
          <String, SuroyFlashFloodField>{
            ...flashFloodBySirenaId,
            runtimeId: SuroyFlashFloodField(
              sourceRuntimeId: runtimeId,
              centerHex: centerHex,
              hexes: Set<int>.unmodifiable(hexes),
              remainingRoundTransitions:
                  SuroySirenaSkillContract.flashFloodDurationRoundTransitions,
            ),
          },
        ),
        luringSongLastUsedRoundByBeingId:
            luringSongLastUsedRoundByBeingId,
      );

  SuroySirenaSkillState useLuringSong({
    required String runtimeId,
    required int round,
  }) =>
      SuroySirenaSkillState(
        flashFloodBySirenaId: flashFloodBySirenaId,
        luringSongLastUsedRoundByBeingId:
            Map<String, int>.unmodifiable(
          <String, int>{
            ...luringSongLastUsedRoundByBeingId,
            runtimeId: round,
          },
        ),
      );

  SuroySirenaSkillState afterRoundTransition() {
    final next = <String, SuroyFlashFloodField>{};
    for (final entry in flashFloodBySirenaId.entries) {
      final remaining = entry.value.remainingRoundTransitions - 1;
      if (remaining > 0) {
        next[entry.key] = entry.value.copyWith(
          remainingRoundTransitions: remaining,
        );
      }
    }
    return SuroySirenaSkillState(
      flashFloodBySirenaId:
          Map<String, SuroyFlashFloodField>.unmodifiable(next),
      luringSongLastUsedRoundByBeingId:
          luringSongLastUsedRoundByBeingId,
    );
  }

  SuroySirenaSkillState disperseFlashFloodOverlapping(
    SuroyTerrainDispersion dispersion,
  ) {
    if (flashFloodBySirenaId.isEmpty) return this;
    final next = <String, SuroyFlashFloodField>{
      for (final entry in flashFloodBySirenaId.entries)
        if (!dispersion.overlaps(entry.value.hexes))
          entry.key: entry.value,
    };
    if (next.length == flashFloodBySirenaId.length) return this;
    return SuroySirenaSkillState(
      flashFloodBySirenaId:
          Map<String, SuroyFlashFloodField>.unmodifiable(next),
      luringSongLastUsedRoundByBeingId:
          luringSongLastUsedRoundByBeingId,
    );
  }
}

class SuroySirenaNaturalWaterRegistry {
  const SuroySirenaNaturalWaterRegistry._();

  /// Book 1 currently has one explicitly mapped Suroy Water-affinity hex:
  /// Siquijor display HEX 19, represented internally as zero-based hex 18.
  /// Davao/Biringan are intentionally not inferred.
  static Set<int> forMap(String mapId) {
    if (mapId == 'siquijor_hex_15') {
      return const <int>{18};
    }
    return const <int>{};
  }
}

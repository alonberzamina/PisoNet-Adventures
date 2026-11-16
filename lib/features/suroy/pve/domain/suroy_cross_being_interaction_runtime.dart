import 'suroy_aswang_skill_state.dart';
import 'suroy_kapre_nakaugat.dart';
import 'suroy_kapre_skill_state.dart';
import 'suroy_player_being.dart';
import 'suroy_player_party_runtime.dart';
import 'suroy_sirena_skill_state.dart';
import 'suroy_terrain_dispersion.dart';

class SuroyFlashFloodRevealResult {
  const SuroyFlashFloodRevealResult({
    required this.aswangState,
    this.revealedBeingIds = const <String>{},
  });

  final SuroyAswangSkillState aswangState;
  final Set<String> revealedBeingIds;
}

class SuroyPagaspasTerrainInteractionResult {
  const SuroyPagaspasTerrainInteractionResult({
    required this.kapreState,
    required this.sirenaState,
    required this.usokDispersed,
    required this.flashFloodDispersed,
  });

  final SuroyKapreSkillState kapreState;
  final SuroySirenaSkillState sirenaState;
  final bool usokDispersed;
  final bool flashFloodDispersed;
}

enum SuroyPlayerPhysicalBody {
  primary,
  secondary,
}

class SuroyForcedMovementResult {
  const SuroyForcedMovementResult({
    required this.partyState,
    required this.moved,
    required this.message,
  });

  final SuroyPlayerPartyState partyState;
  final bool moved;
  final String message;
}

class SuroyCrossBeingInteractionRuntime {
  const SuroyCrossBeingInteractionRuntime({
    this.nakaugat = const SuroyKapreNakaugat(),
  });

  final SuroyKapreNakaugat nakaugat;

  /// Flash Flood reveals every active Balat-Kayo Aswang whose physical
  /// occupied hex is covered by the newly-created Water field. Cooldown is
  /// preserved by [SuroyAswangSkillState.revealBalatKayo].
  SuroyFlashFloodRevealResult resolveFlashFloodReveal({
    required SuroyPlayerPartyState partyState,
    required SuroyAswangSkillState aswangState,
    required Set<int> floodHexes,
  }) {
    var next = aswangState;
    final revealed = <String>{};

    final aswangs = partyState.activeBeings
        .where((being) => being.kind == SuroyPlayerBeingKind.aswang)
        .toList()
      ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

    for (final aswang in aswangs) {
      if (!next.isBalatKayoActive(aswang.runtimeId)) continue;
      if (!aswang.occupiedHexes.any(floodHexes.contains)) continue;
      next = next.revealBalatKayo(aswang.runtimeId);
      revealed.add(aswang.runtimeId);
    }

    return SuroyFlashFloodRevealResult(
      aswangState: next,
      revealedBeingIds: Set<String>.unmodifiable(revealed),
    );
  }

  /// Pagaspas uses one dispersion footprint for both terrain systems.
  /// Overlap removes the whole affected Usok/Flash Flood field rather than
  /// leaving a partial cloud or partial flood behind.
  SuroyPagaspasTerrainInteractionResult resolvePagaspasTerrain({
    required SuroyKapreSkillState kapreState,
    required SuroySirenaSkillState sirenaState,
    required SuroyTerrainDispersion dispersion,
  }) {
    final usokWasActive = kapreState.hasActiveUsok;
    final floodCountBefore = sirenaState.flashFloodBySirenaId.length;

    final nextKapre =
        kapreState.disperseUsokOverlapping(dispersion.affectedHexes);
    final nextSirena =
        sirenaState.disperseFlashFloodOverlapping(dispersion);

    return SuroyPagaspasTerrainInteractionResult(
      kapreState: nextKapre,
      sirenaState: nextSirena,
      usokDispersed: usokWasActive && !nextKapre.hasActiveUsok,
      flashFloodDispersed:
          nextSirena.flashFloodBySirenaId.length < floodCountBefore,
    );
  }

  /// Generic player-Being forced-movement primitive for future hostile or
  /// replay effects. Nakaugat is authoritative for Kapre immunity.
  ///
  /// For Manananggal, [primary] means Upper Body and [secondary] means Lower
  /// Body. Both continue to share the same HP/status object.
  SuroyForcedMovementResult forceMovePlayerBody({
    required SuroyPlayerPartyState partyState,
    required String runtimeId,
    required SuroyPlayerPhysicalBody body,
    required int destinationHex,
    required String mapId,
    required bool destinationLegal,
  }) {
    final being = partyState.beings[runtimeId];
    if (being == null || !being.isActive) {
      return SuroyForcedMovementResult(
        partyState: partyState,
        moved: false,
        message: 'Forced-movement target is not an active allied Being.',
      );
    }

    if (!destinationLegal) {
      return SuroyForcedMovementResult(
        partyState: partyState,
        moved: false,
        message: 'Forced-movement destination is blocked.',
      );
    }

    if (!nakaugat.canBeForcedMoved(being: being, mapId: mapId)) {
      return SuroyForcedMovementResult(
        partyState: partyState,
        moved: false,
        message: 'NAKAUGAT prevents forced movement.',
      );
    }

    if (body == SuroyPlayerPhysicalBody.secondary && !being.hasSplitBody) {
      return SuroyForcedMovementResult(
        partyState: partyState,
        moved: false,
        message: 'This Being has no secondary body to move.',
      );
    }

    final moved = body == SuroyPlayerPhysicalBody.primary
        ? being.copyWith(hex: destinationHex)
        : being.copyWith(secondaryHex: destinationHex);

    return SuroyForcedMovementResult(
      partyState: SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          ...partyState.beings,
          runtimeId: moved,
        },
        nextOrdinal: partyState.nextOrdinal,
      ),
      moved: true,
      message: body == SuroyPlayerPhysicalBody.primary
          ? 'Primary body force-moved.'
          : 'Secondary body force-moved.',
    );
  }
}

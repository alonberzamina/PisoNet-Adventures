import 'suroy_book1_endgame_phase.dart';

/// Selects an already-authored Chapter 16 runtime setup.
///
/// These values are neutral Story reconstruction inputs. They are not QA
/// presets and do not own combat, objective, party, fog, or boss behavior.
enum SuroyBook1EndgameAuthoredRuntimeSeed {
  davaoArrival,
  davaoHoldGround,
  davaoTiyanakBoss,
  biringanArrival,
  biringanHoldGround,
  biringanManananggalBoss,
}

extension SuroyBook1EndgameAuthoredRuntimeSeedX
    on SuroyBook1EndgameAuthoredRuntimeSeed {
  bool get isDavao => switch (this) {
        SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival ||
        SuroyBook1EndgameAuthoredRuntimeSeed.davaoHoldGround ||
        SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss => true,
        _ => false,
      };

  bool get bossRevealed => switch (this) {
        SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss ||
        SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss => true,
        _ => false,
      };

  int get seededWaveCount => switch (this) {
        SuroyBook1EndgameAuthoredRuntimeSeed.davaoHoldGround ||
        SuroyBook1EndgameAuthoredRuntimeSeed.biringanHoldGround => 3,
        _ => 0,
      };
}

/// Maps canonical phases to the proven Chapter 16 authored setup substrate.
///
/// Unsupported phases deliberately resolve to null. Later Story behavior is
/// not guessed from enum names or scaffolding.
class SuroyBook1EndgameAuthoredRuntimeSeedCatalog {
  const SuroyBook1EndgameAuthoredRuntimeSeedCatalog();

  SuroyBook1EndgameAuthoredRuntimeSeed? seedForPhase(
    SuroyBook1EndgamePhase phase,
  ) =>
      switch (phase) {
        SuroyBook1EndgamePhase.ch16DavaoArrival =>
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival,
        SuroyBook1EndgamePhase.ch16DavaoHoldGround =>
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoHoldGround,
        SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss =>
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss,
        SuroyBook1EndgamePhase.ch16BiringanArrival =>
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanArrival,
        SuroyBook1EndgamePhase.ch16BiringanHoldGround =>
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanHoldGround,
        SuroyBook1EndgamePhase.ch16BiringanManananggalBoss =>
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss,
        _ => null,
      };
}

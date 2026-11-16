import 'suroy_book1_endgame_authored_runtime_seed.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_book1_endgame_runtime_reconstruction.dart';
import 'suroy_campaign_state.dart';

/// Resolves one canonical Book 1 endgame phase into its already-authored
/// phase definition and M77.36K.6 runtime reconstruction contract.
///
/// This is intentionally a resolver, not an encounter engine. The Story
/// screen remains the sole owner of objective, party, PvE, boss, fog, and
/// presentation state. Supported Chapter 16 phases also expose the neutral
/// authored runtime seed extracted in M77.36K.9.
class SuroyBook1EndgameRuntimeReconstructionResolution {
  const SuroyBook1EndgameRuntimeReconstructionResolution({
    required this.campaign,
    required this.phase,
    required this.phaseDefinition,
    required this.runtimeContract,
    required this.authoredRuntimeSeed,
  });

  final SuroyCampaignState campaign;
  final SuroyBook1EndgamePhase phase;
  final SuroyBook1EndgamePhaseDefinition phaseDefinition;
  final SuroyBook1EndgameRuntimeReconstruction runtimeContract;
  final SuroyBook1EndgameAuthoredRuntimeSeed? authoredRuntimeSeed;
}

class SuroyBook1EndgameRuntimeReconstructionAdapter {
  const SuroyBook1EndgameRuntimeReconstructionAdapter();

  SuroyBook1EndgameRuntimeReconstructionResolution? resolve(
    SuroyCampaignState? campaign,
  ) {
    if (campaign == null) return null;

    const phaseCatalog = SuroyBook1EndgamePhaseCatalog();
    final phase = phaseCatalog.phaseForCampaign(campaign);
    if (phase == null) return null;

    final phaseDefinition = phaseCatalog.definitionFor(phase);
    final runtimeContract =
        const SuroyBook1EndgameRuntimeReconstructionCatalog()
            .definitionFor(phase);
    final authoredRuntimeSeed =
        const SuroyBook1EndgameAuthoredRuntimeSeedCatalog()
            .seedForPhase(phase);

    if (phaseDefinition.phase != phase || runtimeContract.phase != phase) {
      throw StateError(
        'Canonical endgame phase and reconstruction catalogs disagree.',
      );
    }

    return SuroyBook1EndgameRuntimeReconstructionResolution(
      campaign: campaign,
      phase: phase,
      phaseDefinition: phaseDefinition,
      runtimeContract: runtimeContract,
      authoredRuntimeSeed: authoredRuntimeSeed,
    );
  }
}

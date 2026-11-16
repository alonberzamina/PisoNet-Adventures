import '../domain/suroy_free_battle.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../domain/suroy_story_defeat.dart';
import '../data/suroy_story_retry_service.dart';
import '../domain/suroy_automatic_turn_handoff.dart';
import 'suroy_action_presentation_scope.dart';
import '../pve/domain/suroy_book1_tiyanak_opening_runtime.dart';
import '../pve/domain/suroy_book1_tiyanak_bakho_runtime.dart';
import '../pixel_parity/presentation/tiyanak_animation_runtime.dart' as bossTiyanakAnimation;
import '../pve/domain/suroy_gaba_action_budget.dart';
import '../domain/suroy_book1_siquijor_siege_arrival.dart';
import '../data/suroy_book1_siquijor_siege_arrival_service.dart';
import '../domain/suroy_book1_siquijor_sirena_defeat.dart';
import '../data/suroy_book1_siquijor_sirena_defeat_service.dart';
import '../domain/suroy_book1_kapre_defeat_cinematic.dart';
import '../domain/suroy_kapre_defeat_progress.dart';
import '../data/suroy_book1_kapre_defeat_cinematic_service.dart';
import 'suroy_kapre_defeat_court_cinematic.dart';
import '../domain/suroy_book1_trio_last_stand.dart';
import '../domain/suroy_trio_last_stand_endurance.dart';
import '../domain/suroy_trio_last_stand_progress.dart';
import '../data/suroy_book1_trio_last_stand_service.dart';
import '../domain/suroy_book1_coin_shine_fog_clear.dart';
import '../data/suroy_book1_coin_shine_fog_clear_service.dart';
import '../domain/suroy_book1_alitaptap_battlefield_reveal.dart';
import '../data/suroy_book1_alitaptap_battlefield_reveal_service.dart';
import 'suroy_nanai_alitaptap_battlefield_reveal.dart';
import 'suroy_gaba_bakunawa_court_art.dart';
import '../domain/suroy_balete_coin_discovery_progress.dart';
import '../domain/suroy_book1_balete_coin_discovery.dart';
import '../data/suroy_book1_balete_coin_discovery_service.dart';
import 'suroy_balete_coin_discovery_cinematic.dart';
import '../domain/suroy_revealed_court_refusal_progress.dart';
import '../domain/suroy_book1_revealed_court_refusal.dart';
import '../data/suroy_book1_revealed_court_refusal_service.dart';
import 'suroy_revealed_court_refusal_dialogue.dart';
import '../domain/suroy_kaptan_coin_tutorial_progress.dart';
import '../data/suroy_kaptan_coin_tutorial_service.dart';
import '../domain/suroy_book1_tribute_precommit.dart';
import '../domain/suroy_book1_tribute_commit.dart';
import '../domain/suroy_kaptan_tribute_farewell_progress.dart';
import '../data/suroy_book1_tribute_commit_service.dart';
import '../data/suroy_book1_kaptan_climax_handoff_service.dart';
import '../data/suroy_book1_climax_story_result_service.dart';
import '../domain/suroy_bakunawa_final_battle.dart';
import '../domain/suroy_bakunawa_final_battle_runtime.dart';
import 'suroy_bakunawa_battlefield_presentation.dart';
import 'suroy_kaptan_court_art.dart';
import 'suroy_kaptan_tribute_arrival.dart';
import 'suroy_kaptan_holy_rain_attack.dart';
import 'suroy_kaptan_victory_scene.dart';
import 'suroy_story_mode_entry.dart' show openSuroyChapter20FromCourt;
import '../domain/suroy_kaptan_victory_scene_progress.dart';
import '../domain/suroy_chapter20_ending_progress.dart';
import 'suroy_nanai_tutorial_alitaptap_guide.dart';
import '../objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import '../domain/suroy_endgame_party_sight.dart';
import '../domain/suroy_manananggal_scene_progress.dart';
import 'suroy_manananggal_cinematic.dart';
import '../domain/suroy_sirena_introduction_progress.dart';
import 'suroy_sirena_court_introduction.dart';
import 'suroy_sirena_warning_overlay.dart';
import '../domain/suroy_book1_siquijor_return.dart';
import '../data/suroy_book1_siquijor_return_service.dart';
import '../pve/domain/suroy_book1_biringan_manananggal_progression.dart';
import '../domain/suroy_tiyanak_introduction_progress.dart';
import 'suroy_tiyanak_introduction.dart';
import 'suroy_tiyanak_defeat_impact.dart';
import '../domain/suroy_tiyanak_defeat_progress.dart';
import 'suroy_tiyanak_defeat_cinematic.dart';
import '../domain/suroy_book1_biringan_arrival.dart';
import '../data/suroy_book1_biringan_arrival_service.dart';
import '../data/suroy_book1_davao_arrival_service.dart';
import '../domain/suroy_book1_davao_arrival.dart';
import '../domain/suroy_chapter16_prelude_progress.dart';
import '../domain/suroy_chapter16_story_opening.dart';
import '../../../app/orientation_policy.dart';
import '../court/domain/suroy_court_3x10_foundation.dart';
import '../court/domain/suroy_hex_rules.dart';
import '../court/presentation/suroy_court_3x10_renderer.dart';
import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show
        SuroyPixelCombatHud,
        SuroyPixelCourt,
        SuroyPixelCourtControls,
        SuroyPixelCourtVisualBeing,
        SuroyPixelCourtBossActionRing,
        SuroyPixelHudCoin,
        SuroyPixelCourtOverlayGeometry;
import 'suroy_endgame_being_figure.dart';

import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart' show debugPrintSynchronously;
import '../pve/data/suroy_player_party_snapshot.dart';
import '../pve/domain/suroy_aswang_skill_contract.dart';
import '../pve/domain/suroy_tikbalang_skill_contract.dart';

import 'package:flutter/material.dart';
import 'suroy_ui.dart';
import '../../../core/models/being_attack.dart';
import 'package:audioplayers/audioplayers.dart';

import '../data/suroy_exploration_repository.dart';
import '../data/suroy_persistence_repository.dart';
import '../domain/suroy_adventure_map_catalog.dart';
import '../domain/suroy_adventure_markers.dart';
import '../domain/suroy_book1_story_access_registry.dart';
import '../domain/suroy_book1_endgame_authored_party.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_exploration_state.dart';
import '../domain/suroy_fog_of_war.dart';
import '../domain/suroy_hex_access.dart';
import '../domain/suroy_marker_activation.dart';
import '../objectives/domain/suroy_book1_story_objective_registry.dart';
import '../objectives/domain/suroy_book1_endgame_davao_profile.dart';
import '../objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import '../objectives/domain/suroy_book1_endgame_siege_contract.dart'
    show SuroyBook1EndgameBoss, SuroyBook1EndgameSiegeContract;
import '../objectives/domain/suroy_objective_pressure_catalog.dart';
import '../objectives/domain/suroy_objective_pressure.dart';
import '../objectives/domain/suroy_objective_pressure_engine.dart';
import '../pve/domain/suroy_book1_pve_spawn_catalog.dart';
import '../pve/domain/suroy_pve_combat_runtime.dart';
import '../pve/domain/suroy_pve_enemy_turn_engine.dart';
import '../pve/domain/suroy_player_being_combat_runtime.dart';
import '../pve/data/suroy_player_party_repository.dart';
import '../pve/domain/suroy_book1_hex_affinity_registry.dart';
import '../pve/domain/suroy_aswang_skill_runtime.dart';
import '../pve/domain/suroy_aswang_skill_state.dart';
import '../pve/domain/suroy_player_basic_attack.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_dula_gameplay_parity.dart';
import '../pve/domain/suroy_pve_turn_state.dart';
import '../pve/domain/suroy_pve_being_stats.dart';
import '../pve/domain/suroy_tikbalang_skill_runtime.dart';
import '../pve/domain/suroy_tikbalang_skill_state.dart';
import '../pve/domain/suroy_kapre_skill_runtime.dart';
import '../pve/domain/suroy_manananggal_skill_runtime.dart';
import '../pve/domain/suroy_manananggal_skill_state.dart';
import '../pve/domain/suroy_duwende_skill_runtime.dart';
import '../pve/domain/suroy_duwende_skill_state.dart';
import '../pve/domain/suroy_sirena_skill_runtime.dart';
import '../pve/domain/suroy_sirena_skill_state.dart';
import '../pve/domain/suroy_cross_being_interaction_runtime.dart';
import '../pve/domain/suroy_kapre_skill_state.dart';
import '../pve/domain/suroy_kapre_nakaugat.dart';
import '../pve/domain/suroy_book1_endgame_kapre_healing.dart';
import '../pve/domain/suroy_book1_boss_pagaspas_runtime.dart';
import '../pve/domain/suroy_book1_biringan_boss_action_policy.dart';
import '../pve/domain/suroy_book1_biringan_boss_pursuit_runtime.dart';
import '../pve/domain/suroy_book1_boss_normal_attack_runtime.dart';
import '../pve/domain/suroy_book1_boss_phase_usage.dart';
import '../pve/domain/suroy_book1_boss_combatant.dart';
import '../pve/domain/suroy_book1_davao_tiyanak_progression.dart';
import '../pve/domain/suroy_book1_siquijor_sirena_progression.dart';
import '../domain/suroy_book1_endgame_nanai_cues.dart';
import '../pve/domain/suroy_book1_boss_skill_state.dart';
import '../pve/domain/suroy_sirena_boss_combat.dart';
import '../pve/domain/suroy_sirena_boss_encounter_state.dart';
import '../pve/domain/suroy_encounter_difficulty.dart';
import '../pve/domain/suroy_pve_status_state.dart';
import '../pve/domain/suroy_special_skill.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../pve/domain/suroy_pve_runtime.dart';
import '../pve/domain/suroy_story_gaba_spawn_runtime.dart';
import '../pve/presentation/suroy_pve_enemy_marker.dart';
import '../pve/presentation/suroy_player_being_marker.dart';
import '../tray/data/suroy_tray_repository.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import '../tray/domain/suroy_tray_party_bridge.dart';
import '../objectives/domain/suroy_objective_definition.dart';
import '../objectives/domain/suroy_objective_engine.dart';
import '../objectives/domain/suroy_story_objective_campaign_bridge.dart';
import '../objectives/domain/suroy_story_objective_runtime_controller.dart';
import '../objectives/presentation/suroy_story_objective_hud.dart';
import 'suroy_battle_chrome.dart';
import 'suroy_fog_of_war_overlay.dart';
import 'suroy_marker_encounter_screen.dart';

import '../domain/suroy_book1_endgame_phase.dart';
import '../domain/suroy_book1_endgame_resume_projection.dart';
import '../domain/suroy_book1_endgame_authored_runtime_seed.dart';
import '../domain/suroy_book1_endgame_runtime_reconstruction_adapter.dart';
import '../data/suroy_book1_endgame_runtime_state_repository.dart';
import '../data/suroy_book1_endgame_runtime_state_codec.dart';

enum SuroyEndgameQaPreset {
  canonicalPhase,
  chapter16SiquijorLeviathan,
  davaoOpening,
  davaoWave3,
  davaoTiyanakReveal,
  biringanOpening,
  biringanWave3,
  biringanManananggalReveal,
}

extension SuroyEndgameQaPresetX on SuroyEndgameQaPreset {
  bool get isChapter16Siquijor => this == SuroyEndgameQaPreset.chapter16SiquijorLeviathan;
  bool get isDavao => name.startsWith('davao');
  bool get bossRevealed =>
      this == SuroyEndgameQaPreset.davaoTiyanakReveal ||
      this == SuroyEndgameQaPreset.biringanManananggalReveal;
  int get seededWaveCount => switch (this) {
        SuroyEndgameQaPreset.davaoWave3 ||
        SuroyEndgameQaPreset.biringanWave3 => 3,
        _ => 0,
      };
}

class SuroyAdventureHexMapScreen extends StatefulWidget {
  const SuroyAdventureHexMapScreen({
    super.key,
    required this.mapId,
    this.storyFacing = false,
    this.accessProfile,
    this.storyFlags = const <String>{},
    this.objectiveDefinition,
    this.objectiveSeed = 1,
    this.encounterDifficulty = SuroyEncounterDifficulty.normal,
    this.encounterModifiers,
    this.repository = const SuroyExplorationRepository(),
    this.campaignRepository = const SuroyPersistenceRepository(),
    this.trayRepository = const SuroyTrayRepository(),
    this.partyRepository = const SuroyPlayerPartyRepository(),
    this.freeBattle,
    this.qaPreset,
    this.qaCanonicalPhase,
    this.qaStartAtKaptanCoinLesson = false,
    this.qaStartAtKaptanSummoned = false,
    this.qaTraceSink,
    this.bossSpawnRandom,
    this.biringanArrival,
    this.davaoArrival,
    this.siquijorReturn,
  });

  /// Optional injected entropy for deterministic regression tests. Production
  /// and both QA routes default to normal random choice through the same factory.
  final math.Random? bossSpawnRandom;

  /// Production replay encounter; uses shared combat with transient owners.
  final SuroyFreeBattle? freeBattle;

  final String mapId;
  final bool storyFacing;
  final SuroyHexAccessProfile? accessProfile;
  final Set<String> storyFlags;
  final SuroyObjectiveDefinition? objectiveDefinition;
  final int objectiveSeed;
  final SuroyEncounterDifficulty encounterDifficulty;
  final SuroyEncounterCombatModifiers? encounterModifiers;
  final SuroyExplorationRepository repository;
  final SuroyPersistenceRepository campaignRepository;
  final SuroyTrayRepository trayRepository;
  final SuroyPlayerPartyRepository partyRepository;

  /// Debug-only, ephemeral visual-QA state. When present, the screen bypasses
  /// all persisted Story/exploration/party state and never writes QA changes.
  final SuroyEndgameQaPreset? qaPreset;
  final SuroyBook1EndgamePhase? qaCanonicalPhase;
  /// The Chapter 19 QA menu starts before Tribute, at Nanai's Coin lesson.
  /// The committed Chapter 19 story phase is reached only after the player
  /// confirms the in-memory Tribute.
  final bool qaStartAtKaptanCoinLesson;
  /// Ephemeral Chapter 19 QA begins immediately after the completed summon.
  final bool qaStartAtKaptanSummoned;

  /// Debug-only observation for live QA parity tests. Receives detached JSON.
  /// Ignored outside ephemeral Davao QA and in builds without assertions.
  final ValueChanged<String>? qaTraceSink;

  /// One in-memory route handoff. Normal Story still loads committed storage;
  /// only ephemeral QA may apply its detached runtime without storage access.
  final SuroyBook1BiringanArrival? biringanArrival;
  final SuroyBook1DavaoArrival? davaoArrival;
  final SuroyBook1SiquijorReturn? siquijorReturn;

  /// Compatibility isolation guard for both QA and production Free battles.
  /// Free battles do not set a QA preset or open the QA launcher.
  bool get isEphemeralQa => qaPreset != null || freeBattle != null;

  @override
  State<SuroyAdventureHexMapScreen> createState() =>
      _SuroyAdventureHexMapScreenState();
}

class _SuroyAdventureHexMapScreenState
    extends State<SuroyAdventureHexMapScreen> {
  static const int _hexCount = SuroyCourt3x10Foundation.hexCount;

  late final SuroyAdventureMapDefinition _definition;
  SuroyBook1ExplorationState _bookState =
      const SuroyBook1ExplorationState();
  SuroyCampaignState? _campaign;
  SuroyObjectiveDefinition? _resolvedObjectiveDefinition;
  SuroyObjectiveState? _objectiveState;
  SuroyObjectivePressureState _pressureState =
      const SuroyObjectivePressureState();
  SuroyPveRuntimeState _pveState = const SuroyPveRuntimeState();
  SuroyPlayerPartyState _playerParty = const SuroyPlayerPartyState();
  String? _selectedPlayerBeingId;
  String _loadedTraySignature = '';
  Set<String> _consumedCanonicalOneShotIds = const <String>{};
  SuroyTraySnapshot _battleTray = const SuroyTraySnapshot();
  bool _beingMoveMode = false;
  SuroyPveTurnState _combatTurn = const SuroyPveTurnState();
  SuroyPveStatusState _pveStatusState = const SuroyPveStatusState();
  SuroyBook1BossSkillState _book1BossSkillState =
      const SuroyBook1BossSkillState();
  SuroyAswangSkillState _aswangSkillState = const SuroyAswangSkillState();
  SuroyTikbalangSkillState _tikbalangSkillState =
      const SuroyTikbalangSkillState();
  SuroyKapreSkillState _kapreSkillState = const SuroyKapreSkillState();
  SuroyManananggalSkillState _manananggalSkillState =
      const SuroyManananggalSkillState();
  SuroyDuwendeSkillState _duwendeSkillState =
      const SuroyDuwendeSkillState();
  SuroySirenaSkillState _sirenaSkillState =
      const SuroySirenaSkillState();
  bool _flashFloodTargetMode = false;
  bool _punsoTargetMode = false;
  bool _usokTargetMode = false;
  bool _ikotIkotTargetMode = false;
  Set<int> _bakhoMobilityHexes = const <int>{};
  String? _selectedGabaEnemyId;
  bool _objectiveCommitInProgress = false;
  bool _loading = true;
  String? _persistenceWarning;
  int _chapter16QaBeat = 0;

  // M76.16.5: endgame gameplay feedback is owned by the copied Dula/Nanai HUD.
  int _pixelFeedbackSerial = 0;
  String? _pixelFeedbackMessage;

  // M76.19.4: presentation events only. GABA continues to use the same
  // normal BeingBattleFigure animation runtime as every other Being.
  int _gabaVisualEventSerial = 0;
  final Map<String, int> _gabaAttackPulseById = <String, int>{};
  final Map<String, String> _gabaAttackIdById = <String, String>{};
  final Map<String, int> _gabaMoveSerialById = <String, int>{};
  final Map<String, int> _gabaMoveFromHexById = <String, int>{};
  // M77.36J: defeated Book 1 bosses leave gameplay immediately but retain a
  // short presentation-only snapshot so the copied normal death controller
  // can play from HP=0. This never restores boss gameplay activity.
  final Map<String, SuroyBook1BossCombatant> _book1BossDeathSnapshots =
      <String, SuroyBook1BossCombatant>{};
  // M77.36E: presentation-only bridge for boss Pagaspas forced movement.
  // Gameplay position truth remains in SuroyBook1BossPagaspasRuntime.
  final Map<String, int> _pagaspasForcedMoveSerialByVisualId =
      <String, int>{};
  final Map<String, int> _pagaspasForcedMoveFromHexByVisualId =
      <String, int>{};
  // M76.22.2: presentation-only bridge into the existing copied affinity
  // healing animation. Gameplay healing remains owned by the endgame runtime.
  final Map<String, int> _affinityHealPulseByBeingId = <String, int>{};
  final Map<String, int> _affinityHealAmountByBeingId = <String, int>{};
  // M76.23: presentation-only pulse for automatic allied-AI attacks.
  // Combat truth remains in the existing Suroy Kapre skill runtime.
  final Map<String, int> _alliedAiAttackPulseByBeingId = <String, int>{};
  final Map<String, String> _alliedAiAttackIdByBeingId = <String, String>{};
  // M76.27.2: accepted player-controlled attacks need a persistent parent-owned
  // presentation event. The copied court may rebuild immediately after gameplay
  // state changes, so do not rely only on its transient local attack pulse.
  final Map<String, int> _controlledAttackPulseByBeingId = <String, int>{};
  final Map<String, String> _controlledAttackIdByBeingId = <String, String>{};
  // M76.27: presentation-only hit/recoil bridge for Story/endgame allied
  // Beings. Gameplay HP/status remain owned by the existing party runtime.
  final Map<String, int> _alliedRecoilPulseByBeingId = <String, int>{};
  final Map<String, int> _alliedReceivedDamageByBeingId = <String, int>{};
  // M77.24: damage numbers are transient Court feedback. Track the latest
  // presentation event per Being so an older delayed clear cannot erase a
  // newer hit that arrived before the first number expired.
  final Map<String, int> _alliedDamageFeedbackSerialByBeingId = <String, int>{};

  String _normalAttackAnimationIdForGaba(String beingId) => switch (beingId) {
        'duwende' => 'duwende_stone_toss',
        'aswang' => 'aswang_claw',
        'tiyanak' => 'tiyanak_kagat',
        'tikbalang' => 'tikbalang_wild_kick',
        'sirena' => 'sirena_claw',
        'kapre' => 'kapre_heavy_strike',
        _ => '',
      };

  bool get _usesSuroyEndgameCourtPresentation {
    if (!widget.storyFacing) return false;
    final node = _campaign?.currentStoryNodeId.toLowerCase() ?? '';
    return node.startsWith('book1_endgame_') ||
        node == 'chapter_19_kaptan_climax';
  }
  @override
  void initState() {
    super.initState();
    OrientationPolicy.applyCourtPolicy();
    _definition = SuroyBook1AdventureMapCatalog.byId(widget.mapId);
    _load();
  }

  @override
  void dispose() {
    _automaticTurnHandoff.cancel();
    _manananggalIntroRouteAnimation?.removeStatusListener(_manananggalIntroRouteStatus);
    OrientationPolicy.applyMenuPolicy();
    super.dispose();
  }

  Future<void> _load() async {
    if (widget.freeBattle != null) {
      _loadFreeBattle();
      return;
    }
    if (!widget.isEphemeralQa) {
      try {
        await const SuroyBook1TributeCommitService().recover();
        await const SuroyKaptanCoinTutorialService().recover();
      } on Object {
        if (!mounted) return;
        setState(() {
          _loading = false;
          _canonicalBiringanRestoreUnavailable = true;
          _persistenceWarning =
              'The Tribute or Coin save could not be recovered. Restart to retry safely.';
        });
        return;
      }
    }
    if (widget.isEphemeralQa && widget.davaoArrival != null) {
      _loadDavaoQaHandoff(widget.davaoArrival!);
      return;
    }
    if (widget.isEphemeralQa && widget.biringanArrival != null) {
      _loadBiringanQaHandoff(widget.biringanArrival!);
      return;
    }
    if (widget.isEphemeralQa && widget.siquijorReturn != null) {
      _loadSiquijorQaHandoff(widget.siquijorReturn!);
      return;
    }
    final qaPreset = widget.qaPreset;
    if (qaPreset != null) {
      _loadEndgameQaPreset(qaPreset);
      _traceQaRuntime('loaded');
      return;
    }

    final loaded = await widget.repository.load();
    final startup = await widget.campaignRepository.loadForStartup();
    final suroyTray = await widget.trayRepository.load();
    final persistedParty = await widget.partyRepository.loadForMap(widget.mapId);
    if (!mounted) return;

    _campaign = const SuroyBook1EndgameResumeProjection()
        .projectCampaignForResume(startup.campaign);
    final canonicalRuntimeResolution =
        const SuroyBook1EndgameRuntimeReconstructionAdapter()
            .resolve(_campaign);
    if (canonicalRuntimeResolution != null) {
      _campaign = canonicalRuntimeResolution.campaign;
    }
    final tributeReceiptValid =
        canonicalRuntimeResolution?.phase !=
            SuroyBook1EndgamePhase.ch19KaptanTributeCinematic ||
        await const SuroyBook1TributeCommitService().hasValidReceipt(
          campaign: _campaign!, tray: suroyTray,
        );
    if (!mounted) return;

    if (widget.storyFacing && widget.mapId == SuroyBook1MapIds.siquijor &&
        canonicalRuntimeResolution?.phase == SuroyBook1EndgamePhase.ch16SiquijorPreTeleport) {
      await _loadChapter16StoryPrelude(loaded.state, suroyTray, persistedParty);
      return;
    }

    var map = loaded.state.forMap(widget.mapId);

    _loadedTraySignature = suroyTray.signature;
    _battleTray = suroyTray;

    final strictBiringanResume = widget.storyFacing &&
        (_isCanonicalBiringanPhase(canonicalRuntimeResolution?.phase) ||
         _isSiquijorReturn || _isSiquijorSiege || _isSiquijorSirenaBoss ||
         _isSiquijorSirenaDefeated || _isKapreDefeatCinematic ||
         _isTrioLastStand || _isLegacyCoinShineFogClear ||
         _isAlitaptapBattlefieldReveal || _isKaptanTributePhase);
    var restoredPlayerParty = false;
    if (_playerParty.beings.isEmpty) {
      final startHex = map.currentHex ?? _definition.startHex;
      final canRestore = persistedParty != null &&
          persistedParty.mapId == widget.mapId &&
          persistedParty.traySignature == suroyTray.signature;

      _playerParty = canRestore
          ? persistedParty.party
          : strictBiringanResume
              ? const SuroyPlayerPartyState()
              : const SuroyTrayPartyBridge().buildParty(
              tray: suroyTray,
              startHex: startHex,
            );
      restoredPlayerParty = canRestore;

      _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;

      if (!canRestore && !strictBiringanResume) {
        await widget.partyRepository.saveForMap(
          mapId: widget.mapId,
          traySignature: suroyTray.signature,
          party: _playerParty,
        );
      }
    }

    // M77.36K.10.22: a matching saved party is authoritative on canonical
    // Davao resume, including empty/defeated membership and reached positions.
    // Encounter fallback must not reapply the fresh opening to that party.
    final partyResumePhase = canonicalRuntimeResolution?.phase;
    final preserveCanonicalDavaoParty = restoredPlayerParty &&
        partyResumePhase != null &&
        _supportsCanonicalStoryRuntimePhase(partyResumePhase);

    // M76.5: Story Davao is an authored siege formation, not a tray-only
    // exploration start. Materialize the canonical allies as real Suroy PvE
    // entities so combat, HP, movement, persistence and transition all use the
    // normal party runtime. Never apply this to Free Suroy or non-endgame maps.
    if (widget.storyFacing &&
        widget.mapId == SuroyBook1MapIds.davao &&
        !preserveCanonicalDavaoParty &&
        _campaign?.currentStoryNodeId ==
            SuroyBook1EndgameDavaoProfile.storyNodeId) {
      final authoredParty = const SuroyBook1EndgameAuthoredParty()
          .ensureDavaoOpening(_playerParty);
      if (authoredParty.beings != _playerParty.beings) {
        _playerParty = authoredParty;
        _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
        await widget.partyRepository.saveForMap(
          mapId: widget.mapId,
          traySignature: suroyTray.signature,
          party: _playerParty,
        );
      }
    }

    // M77.36K.10.11.2: normal Continue Story Davao runtime restore.
    // Load only after the projected canonical phase and party/tray identity
    // exist. Bind the objective definition after the load, then either apply
    // the preserved runtime atomically or retain the exact fresh-state path.
    final canonicalPhase = canonicalRuntimeResolution?.phase;
    final restoredCanonicalDavaoRuntime = canonicalPhase == null
        ? null
        : await _loadCanonicalDavaoRuntime(canonicalPhase);
    if (!mounted) return;

    final authoredBinding = widget.storyFacing
        ? const SuroyBook1StoryObjectiveRegistry().resolve(_campaign)
        : null;
    final baseObjective = (_isSiquijorReturn || _isSiquijorSirenaDefeated ||
            _isKapreDefeatCinematic || _isTrioLastStand ||
            _isLegacyCoinShineFogClear || _isAlitaptapBattlefieldReveal ||
            _isKaptanTributePhase)
        ? null
        : widget.objectiveDefinition ?? authoredBinding?.objective;
    _resolvedObjectiveDefinition = baseObjective == null
        ? null
        : _activeCombatModifiers.applyToObjective(baseObjective);

    var appliedCanonicalDavaoRuntime = false;
    if (canonicalPhase != null && restoredCanonicalDavaoRuntime != null &&
        (!strictBiringanResume || restoredPlayerParty) &&
        tributeReceiptValid) {
      appliedCanonicalDavaoRuntime = _applyCanonicalDavaoRuntime(
        phase: canonicalPhase,
        restored: restoredCanonicalDavaoRuntime,
      );
    }

    _canonicalBiringanRestoreUnavailable = strictBiringanResume && !appliedCanonicalDavaoRuntime;
    _canonicalDavaoBossRestoreUnavailable =
        canonicalPhase == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss &&
        !appliedCanonicalDavaoRuntime;
    if (!appliedCanonicalDavaoRuntime && !_isSiquijorSiege) {
      final objective = _resolvedObjectiveDefinition;
      if (objective != null) {
        _objectiveState = const SuroyStoryObjectiveRuntimeController().begin(
          objective,
          seed: widget.objectiveSeed,
        );
        // A persisted completion flag remains proof of a finished hold even
        // when its encounter snapshot is unavailable. Do not replay its waves.
        final completeFlag = objective.storyFlagOnComplete;
        if (_isAuthoredSiegeHoldObjective &&
            completeFlag != null &&
            (_campaign?.storyFlags.contains(completeFlag) ?? false)) {
          _objectiveState = _objectiveState!.copyWith(
            status: SuroyObjectiveStatus.completed,
            heldRounds: objective.holdRounds,
          );
        }
      }
      _combatTurn = SuroyPveTurnState.begin(
        _playerParty.activeBeings.map((being) => being.runtimeId),
      );
    }
    // M77.36K.10.11.2 END: normal resume only; save triggers remain deferred.

    final current = map.currentHex ?? _definition.startHex;
    map = map.copyWith(currentHex: current);
    final visible = _visibleFrom(current);
    map = const SuroyFogOfWarProjector().commitVisibleDiscovery(
      exploration: map,
      visibleNow: visible,
    );

    final state = loaded.state.updateMap(map);
    setState(() {
      _bookState = state;
      _loading = false;
      _persistenceWarning = _canonicalDavaoBossRestoreUnavailable
          ? 'The saved Tiyanak encounter is unavailable. Story progress was not reset.'
          : _canonicalBiringanRestoreUnavailable
              ? (_isSiquijorReturn
                  ? 'The saved Siquijor return is unavailable. Story progress was not reset.'
                  : _isSiquijorSiege
                      ? 'The saved Siquijor siege is unavailable. Story progress was not reset.'
                      : _isSiquijorSirenaBoss
                          ? 'The saved Sirena encounter is unavailable. Story progress was not reset.'
                          : _isSiquijorSirenaDefeated
                              ? 'The saved post-Sirena checkpoint is unavailable. Story progress was not reset.'
                          : _isKapreDefeatCinematic
                              ? 'The saved Kapre defeat scene is unavailable. Story progress was not reset.'
                          : _isTrioLastStand
                              ? 'The saved trio Last Stand is unavailable. Story progress was not reset.'
                          : _isKaptanTributePhase
                              ? 'The saved Kaptan Tribute is unavailable. Story progress was not reset.'
                          : _isLegacyCoinShineFogClear ||
                                  _isAlitaptapBattlefieldReveal
                              ? 'The saved Alitaptap reveal is unavailable. Story progress was not reset.'
                  : 'The saved Biringan encounter is unavailable. Story progress was not reset.')
              : loaded.failureMessage;
    });
    if (_storyDefeated) return;
    await _ensureStoryRetryCheckpoint(allowRuntimeInitialization: true);
    if (!mounted) return;
    if (!_canonicalBiringanRestoreUnavailable && !_isSiquijorReturn && !_isSiquijorSiege) await _save(state);
    if (mounted && (_canEnterDavaoTiyanak || _canDepartDavaoForBiringan)) {
      await _saveCanonicalDavaoPartyAndRuntime();
    }
    if (mounted && _isSiquijorReturn) await _tryEnterSiquijorSiege();
    if (mounted && _canCompleteSiquijorSirenaDefeat) {
      await _tryCompleteSiquijorSirenaDefeat();
    } else if (mounted && _isSiquijorSirenaDefeated) {
      await _tryEnterKapreDefeatCinematic();
    }
    if (mounted) _openTiyanakIntroduction();
    if (mounted) _openManananggalIntroduction();
    if (mounted) _openSirenaIntroduction();
    if (mounted) _openKapreDefeatCinematic();
    if (mounted && _canEnterTrioLastStand) await _tryEnterTrioLastStand();
    if (mounted && _canEnterAlitaptapBattlefieldReveal) {
      await _tryEnterAlitaptapBattlefieldReveal();
    } else if (mounted && _isAlitaptapBattlefieldReveal) {
      _openAlitaptapBattlefieldReveal();
    }
    if (mounted) _openBaleteCoinDiscovery();
    if (mounted) _openRevealedCourtRefusalDialogue();
    if (mounted) _openKaptanCoinTutorial();
    if (mounted) _openKaptanTributeSelection();
    if (mounted && _isKaptanTributePhase &&
        !_canonicalBiringanRestoreUnavailable &&
        _campaign != null &&
        SuroyKaptanTributeFarewellProgress.read(_campaign!).pending) {
      setState(() => _kaptanFarewellActive = true);
      await precacheImage(
        const AssetImage(SuroyRevealedCourtRefusalOverlay.boyPortraitAsset),
        context,
      );
      if (!mounted) return;
    }
    if (mounted && _isKaptanTributePhase &&
        !_canonicalBiringanRestoreUnavailable &&
        !_kaptanFarewellProgress.pending) {
      await _restoreOrBeginKaptanBattle();
    }
    if (mounted && _canReturnFromBiringan) await _tryReturnFromBiringan();
    if (mounted && widget.davaoArrival != null) _announceDavaoArrival();
    if (mounted && widget.biringanArrival != null && !_canonicalBiringanRestoreUnavailable) {
      _announceBiringanArrival();
    }
  }

  bool _freeBattlePaused = false;
  bool _freeRetryInProgress = false;
  SuroyFreeBattleOutcome get _freeOutcome => widget.freeBattle == null || _loading
      ? SuroyFreeBattleOutcome.active
      : widget.freeBattle!.outcome(pve: _pveState, party: _playerParty);
  bool get _freeBattleBlocked => widget.freeBattle != null &&
      (_freeBattlePaused || _freeRetryInProgress ||
       _freeOutcome != SuroyFreeBattleOutcome.active);

  void _loadFreeBattle() {
    final battle = widget.freeBattle!;
    if (widget.qaPreset != null || !widget.storyFacing || widget.mapId != battle.mapId) {
      throw StateError('Free Suroy encounter identity is invalid.');
    }
    final campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: SuroyCampaignState(campaignId: 'free_suroy',
        currentChapterId: 'chapter_16', currentStoryNodeId: 'free_battle',
        unlockedCourtIds: {battle.mapId}), phase: battle.openingPhase);
    if (battle != SuroyFreeBattle.siquijor) {
      _reconstructAuthoredEndgameRuntime(
        battle == SuroyFreeBattle.davao
          ? SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival
          : SuroyBook1EndgameAuthoredRuntimeSeed.biringanArrival,
        canonicalCampaign: const SuroyBook1EndgameResumeProjection()
            .projectCampaignForResume(campaign));
    } else {
      // Compose the same neutral return/siege factories used by Story. No QA
      // preset, progression shortcut or seeded completed wave enters this run.
      const opening = SuroyChapter16StoryOpening();
      const returnFactory = SuroyBook1SiquijorReturnFactory();
      final arrival = returnFactory.buildReturn(campaign: campaign,
        party: opening.party, exploration: opening.exploration,
        traySignature: 'free.siquijor', consumedOneShotIds: const {});
      final siege = const SuroyBook1SiquijorSiegeFactory().prepare(
        campaign: arrival.campaign, party: arrival.party,
        exploration: arrival.exploration, reached: arrival.runtime,
        traySignature: arrival.runtime.traySignature);
      _campaign = siege.campaign;
      _playerParty = siege.party;
      _bookState = siege.exploration;
      _resolvedObjectiveDefinition = _activeCombatModifiers.applyToObjective(
        SuroyBook1EndgameSiquijorProfile.objective);
      _objectiveState = const SuroyStoryObjectiveRuntimeController().begin(
        _resolvedObjectiveDefinition!, seed: widget.objectiveSeed);
      _consumedCanonicalOneShotIds = siege.runtime.consumedOneShotIds;
      _combatTurn = SuroyPveTurnState.begin(
        _playerParty.activeBeings.map((b) => b.runtimeId));
      _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
      setState(() => _loading = false);
    }
    _loadedTraySignature = 'free.${battle.mapId}';
    _battleTray = const SuroyTraySnapshot(coinQuantities: {
      'being:aswang': 1, 'being:duwende': 1,
      'being:tikbalang': 1, 'being:kapre': 1});
  }

  void _pauseFreeBattle() {
    if (widget.freeBattle == null || _loading ||
        _automaticSiegeRoundInProgress || _canonicalDavaoAttackCommitInProgress ||
        _freeOutcome != SuroyFreeBattleOutcome.active) return;
    _automaticTurnHandoff.cancel();
    setState(() => _freeBattlePaused = true);
  }

  void _retryFreeBattle() {
    if (_freeRetryInProgress || _automaticSiegeRoundInProgress ||
        _canonicalDavaoAttackCommitInProgress) return;
    setState(() => _freeRetryInProgress = true);
    Navigator.of(context).pushReplacement<void, void>(MaterialPageRoute<void>(
      builder: (_) => SuroyAdventureHexMapScreen(mapId: widget.mapId,
        storyFacing: true, freeBattle: widget.freeBattle,
        objectiveSeed: widget.objectiveSeed,
        encounterDifficulty: widget.encounterDifficulty,
        bossSpawnRandom: math.Random(widget.objectiveSeed))));
  }

  Widget _buildFreeBattlePanel() {
    final won = _freeOutcome == SuroyFreeBattleOutcome.victory;
    final active = _freeOutcome == SuroyFreeBattleOutcome.active;
    final busy = _automaticSiegeRoundInProgress ||
        _canonicalDavaoAttackCommitInProgress || _freeRetryInProgress;
    return SuroyBattlePanel(
      title: active ? 'BATTLE PAUSED' : won ? 'VICTORY' : 'DEFEAT',
      titleKey: const Key('free_battle_panel'),
      message: active ? 'Continue this battle, or leave and choose another encounter.'
          : won ? '${widget.freeBattle!.bossName} defeated. The Court is clear.'
          : 'Your party was overwhelmed. Try a new approach.',
      status: 'ROUND ${_combatTurn.round} · '
          '${_playerParty.activeBeings.length}/${_playerParty.beings.length} ALLIES',
      actions: [
        if (active) PisonetOrnateButton(key: const Key('free_battle_resume'),
          label: 'CONTINUE BATTLE', primary: true, icon: Icons.play_arrow_rounded,
          onPressed: busy ? null : () => setState(() => _freeBattlePaused = false)),
        PisonetOrnateButton(key: const Key('free_battle_retry'),
          label: busy ? 'PLEASE WAIT…' : 'RETRY ENCOUNTER', primary: !active,
          icon: Icons.replay_rounded, onPressed: busy ? null : _retryFreeBattle),
        PisonetOrnateButton(key: const Key('free_battle_leave'),
          label: 'CHOOSE ENCOUNTER', icon: Icons.arrow_back_rounded,
          onPressed: busy ? null : () => Navigator.pop(context)),
      ],
    );
  }

  SuroyBook1EndgameAuthoredRuntimeSeed? _authoredRuntimeSeedForQaPreset(
    SuroyEndgameQaPreset preset,
  ) =>
      switch (preset) {
        SuroyEndgameQaPreset.davaoOpening =>
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival,
        SuroyEndgameQaPreset.davaoWave3 =>
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoHoldGround,
        SuroyEndgameQaPreset.davaoTiyanakReveal =>
          SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss,
        SuroyEndgameQaPreset.biringanOpening =>
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanArrival,
        SuroyEndgameQaPreset.biringanWave3 =>
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanHoldGround,
        SuroyEndgameQaPreset.biringanManananggalReveal =>
          SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss,
        _ => null,
      };

  void _loadEndgameQaPreset(SuroyEndgameQaPreset preset) {
    if (preset == SuroyEndgameQaPreset.canonicalPhase) {
      _loadCanonicalPhaseQaPreset();
      return;
    }
    if (preset.isChapter16Siquijor) {
      _loadChapter16SiquijorQaPreset();
      return;
    }
    final seed = _authoredRuntimeSeedForQaPreset(preset);
    if (seed == null) {
      throw StateError('Unsupported authored endgame QA preset: $preset');
    }
    _reconstructAuthoredEndgameRuntime(seed);
  }

  void _reconstructAuthoredEndgameRuntime(
    SuroyBook1EndgameAuthoredRuntimeSeed seed, {
    SuroyCampaignState? canonicalCampaign,
  }) {
    final isDavao = seed.isDavao;
    final profileNode = isDavao
        ? SuroyBook1EndgameDavaoProfile.storyNodeId
        : SuroyBook1EndgameBiringanProfile.storyNodeId;
    final profileChapter = isDavao
        ? SuroyBook1EndgameDavaoProfile.chapterId
        : SuroyBook1EndgameBiringanProfile.chapterId;

    _campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: profileChapter,
      currentStoryNodeId: profileNode,
      unlockedCourtIds: <String>{widget.mapId},
    );

    final authoredBinding =
        const SuroyBook1StoryObjectiveRegistry().resolve(_campaign);
    final baseObjective =
        _isSiquijorReturn ? null : widget.objectiveDefinition ?? authoredBinding?.objective;
    _resolvedObjectiveDefinition = baseObjective == null
        ? null
        : _activeCombatModifiers.applyToObjective(baseObjective);
    final objective = _resolvedObjectiveDefinition;
    if (objective != null) {
      _objectiveState = const SuroyStoryObjectiveRuntimeController().begin(
        objective,
        seed: widget.objectiveSeed,
      );
    }

    final reveal = <int>{
      14,
      15,
      17,
      20,
      ..._visibleFrom(15),
      if (seed.bossRevealed)
        isDavao
            ? SuroyBook1EndgameDavaoProfile.hiddenBossHex
            : SuroyBook1EndgameBiringanProfile.hiddenBossHex,
    };
    _bookState = SuroyBook1ExplorationState(
      maps: <String, SuroyMapExplorationState>{
        widget.mapId: SuroyMapExplorationState(
          mapId: widget.mapId,
          currentHex: 15,
          discoveredHexes: reveal,
        ),
      },
    );

    _loadedTraySignature = 'qa.ephemeral';
    _battleTray = const SuroyTraySnapshot(
      coinQuantities: <String, int>{
        'being:aswang': 1,
        'being:duwende': 1,
        'being:kapre': 1,
        'being:tikbalang': 1,
      },
    );
    final authoredParty = const SuroyBook1EndgameAuthoredParty();
    _playerParty = isDavao
        ? authoredParty.ensureDavaoOpening(const SuroyPlayerPartyState())
        : widget.mapId == SuroyBook1MapIds.siquijor
            ? authoredParty.ensureSiquijorOpening(
                const SuroyPlayerPartyState(),
              )
            : authoredParty.ensureBiringanOpening(
                const SuroyPlayerPartyState(),
              );
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _combatTurn = SuroyPveTurnState.begin(
      _playerParty.activeBeings.map((being) => being.runtimeId),
    );
    _endgameActionsRemaining = 5;

    if (seed == SuroyBook1EndgameAuthoredRuntimeSeed.biringanArrival) {
      const factory = SuroyBook1BiringanArrivalFactory();
      _bookState = _bookState.updateMap(factory.openingMap());
      final fresh = factory.freshRuntime(
        party: _playerParty, traySignature: _loadedTraySignature,
        objective: _resolvedObjectiveDefinition!, objectiveSeed: widget.objectiveSeed,
      );
      if (!_applyCanonicalDavaoRuntime(phase: SuroyBook1BiringanArrivalFactory.phase, restored: fresh)) {
        throw StateError('Biringan authored arrival failed atomic apply.');
      }
    }
    if (seed == SuroyBook1EndgameAuthoredRuntimeSeed.davaoArrival) {
      const factory = SuroyBook1DavaoArrivalFactory();
      _bookState = _bookState.updateMap(factory.openingMap());
      _applyDavaoArrivalRuntime(factory.freshRuntime(
        party: _playerParty, traySignature: _loadedTraySignature,
        objective: _resolvedObjectiveDefinition!, objectiveSeed: widget.objectiveSeed));
    }
    if (seed.seededWaveCount > 0) _seedQaPressure(seed.seededWaveCount);
    if (_objectiveState != null && seed.seededWaveCount > 0) {
      final seededHoldRounds = _pressureState.emittedWaveIds.length;
      _objectiveState = _objectiveState!.copyWith(
        heldRounds: seededHoldRounds > 3 ? 3 : seededHoldRounds,
        round: 1 + seededHoldRounds,
      );
    }

    // M77.36B: instantiate the authored Biringan boss combatant inside the
    // existing Suroy PvE state. It remains separate from ordinary GABA waves.
    if (seed ==
        SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss) {
      _pveState = const SuroyBook1BiringanManananggalProgression().spawn(
        pve: _pveState, party: _playerParty,
        random: widget.bossSpawnRandom,
        fallbackHex: _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
        visibleHexes: _biringanPlacementVisibleHexes,
        accessibleHexes: _currentAccessibleHexes.toSet(),
      );
    }
    if (seed == SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss) {
      _pveState = _prepareDavaoTiyanakOpening(_pveState);
      _resolvedObjectiveDefinition = null;
    }
    if (canonicalCampaign != null) {
      _campaign = canonicalCampaign;
    }
    if (seed == SuroyBook1EndgameAuthoredRuntimeSeed.davaoTiyanakBoss) {
      _campaign = const SuroyTiyanakIntroductionProgress().stamp(_campaign!);
    }
    if (seed == SuroyBook1EndgameAuthoredRuntimeSeed.biringanManananggalBoss) {
      _campaign = const SuroyManananggalSceneProgress(introduction: true).stamp(
        const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
          const SuroyBook1EndgamePhaseCatalog().stampSavepoint(campaign: _campaign!,
            phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss))!);
    }
    setState(() {
      _loading = false;
      _persistenceWarning = null;
    });
    _openTiyanakIntroduction();
    _openManananggalIntroduction(panBeforeIntro: true);
  }

    void _loadCanonicalPhaseQaPreset() {
    final chapter19Summoned = widget.qaStartAtKaptanSummoned &&
        widget.isEphemeralQa &&
        widget.qaCanonicalPhase ==
            SuroyBook1EndgamePhase.ch19KaptanTributeCinematic &&
        widget.mapId == SuroyBook1MapIds.siquijor;
    final chapter19CoinLesson = (widget.qaStartAtKaptanCoinLesson ||
        chapter19Summoned) &&
        widget.isEphemeralQa &&
        widget.qaCanonicalPhase ==
            SuroyBook1EndgamePhase.ch19KaptanTributeCinematic &&
        widget.mapId == SuroyBook1MapIds.siquijor;
    final phase = chapter19CoinLesson
        ? SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal
        : widget.qaCanonicalPhase;
    if (phase == null) {
      throw StateError('Canonical QA checkpoint requires qaCanonicalPhase.');
    }
    const catalog = SuroyBook1EndgamePhaseCatalog();
    final definition = catalog.definitionFor(phase);
    _campaign = SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: definition.chapterId,
      currentStoryNodeId: 'qa_canonical_phase',
      activeCheckpointId: definition.savepointId,
      unlockedCourtIds: <String>{definition.mapId},
    );
    // M77.36K.10.19: use the same compatibility projection as Continue Story
    // before authored reconstruction so canonical QA selects story access.
    _campaign = const SuroyBook1EndgameResumeProjection()
        .projectCampaignForResume(_campaign);
    final canonicalRuntimeResolution =
        const SuroyBook1EndgameRuntimeReconstructionAdapter()
            .resolve(_campaign);
    if (canonicalRuntimeResolution == null ||
        canonicalRuntimeResolution.phase != phase) {
      throw StateError(
        'Canonical QA checkpoint failed runtime reconstruction resolution.',
      );
    }
    _campaign = canonicalRuntimeResolution.campaign;
    if (phase == SuroyBook1EndgamePhase.ch16SiquijorPreTeleport) {
      _loadChapter16SiquijorQaPreset();
      return;
    }
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss) {
      final campaign = _campaign!;
      _loadChapter16SiquijorQaPreset();
      _chapter16PreludeActive = false;
      _loadSiquijorSirenaQaPreset(campaign);
      return;
    }
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated ||
        phase == SuroyBook1EndgamePhase.ch17KapreDefeatCinematic ||
        phase == SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand ||
        phase ==
            SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic ||
        phase == SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal) {
      final targetCampaign = _campaign!;
      final bossCampaign = const SuroyBook1EndgameResumeProjection()
          .projectCampaignForResume(
        const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
          campaign: targetCampaign,
          phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
        ),
      )!;
      _loadChapter16SiquijorQaPreset();
      _chapter16PreludeActive = false;
      _loadSiquijorSirenaQaPreset(bossCampaign, openIntroduction: false);
      final defeatedPve = const SuroyPveRuntime().damageBook1Boss(
        state: _pveState,
        runtimeId: SuroyBook1SiquijorSirenaProgression.runtimeId,
        damage: SuroySirenaBossProfile.maxHp,
        round: _combatTurn.round,
      );
      final checkpoint = const SuroyBook1SiquijorSirenaDefeatFactory().prepare(
        campaign: bossCampaign,
        party: _playerParty,
        reached: _currentCanonicalRuntime(
          phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
          pve: defeatedPve,
        ),
      );
      _applySiquijorSirenaDefeat(checkpoint);
      if (phase == SuroyBook1EndgamePhase.ch17KapreDefeatCinematic) {
        final scene =
            const SuroyBook1KapreDefeatCinematicFactory().prepare(
          campaign: checkpoint.campaign,
          party: checkpoint.party,
          reached: checkpoint.runtime,
        );
        _applyKapreDefeatCinematic(scene);
        _openKapreDefeatCinematic();
      } else if (phase ==
              SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand ||
          phase ==
              SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic ||
          phase == SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal) {
        var scene = const SuroyBook1KapreDefeatCinematicFactory().prepare(
          campaign: checkpoint.campaign,
          party: checkpoint.party,
          reached: checkpoint.runtime,
        );
        scene = SuroyBook1KapreDefeatCinematic(
          campaign: const SuroyKapreDefeatProgress(
            stage: SuroyKapreDefeatProgress.ambushArmedStage,
          ).stamp(scene.campaign),
          party: scene.party,
          runtime: scene.runtime,
        );
        final completed =
            const SuroyBook1KapreDefeatCinematicFactory().complete(
          campaign: scene.campaign,
          party: scene.party,
          reached: scene.runtime,
        );
        var lastStand = const SuroyBook1TrioLastStandFactory().prepare(
          campaign: completed.campaign,
          party: completed.party,
          reached: completed.runtime,
          seed: widget.objectiveSeed,
        );
        if (phase != SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand) {
          for (var response = 0;
              response < SuroyTrioLastStandProgress.requiredResponses;
              response++) {
            lastStand = const SuroyBook1TrioLastStandFactory()
                .completeResponse(
              campaign: lastStand.campaign,
              party: lastStand.party,
              reached: lastStand.runtime,
              seed: widget.objectiveSeed,
            );
          }
          final source = phase ==
                  SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic
              ? const SuroyBook1CoinShineFogClearFactory().prepare(
                  campaign: lastStand.campaign,
                  party: lastStand.party,
                  reached: lastStand.runtime,
                  exploration: _bookState,
                )
              : null;
          final reveal =
              const SuroyBook1AlitaptapBattlefieldRevealFactory().prepare(
            campaign: source?.campaign ?? lastStand.campaign,
            party: source?.party ?? lastStand.party,
            reached: source?.runtime ?? lastStand.runtime,
            exploration: source?.exploration ?? _bookState,
          );
          _applyAlitaptapBattlefieldReveal(reveal);
          if (chapter19CoinLesson) {
            _seedKaptanCoinLessonQa(openTutorial: !chapter19Summoned);
            if (chapter19Summoned) _seedKaptanSummonedQa();
          } else {
            _openAlitaptapBattlefieldReveal();
          }
          return;
        }
        _applyTrioLastStand(lastStand);
        _announceTrioLastStand();
      } else {
        _announceSirenaDefeated();
      }
      return;
    }
    if (phase == SuroyBook1EndgamePhase.ch16SiquijorReturn ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorHoldGround) {
      final campaign = _campaign!;
      _loadChapter16SiquijorQaPreset();
      _chapter16PreludeActive = false;
      final arrival = const SuroyBook1SiquijorReturnFactory().buildReturn(
        campaign: campaign, party: _playerParty, exploration: _bookState,
        traySignature: _loadedTraySignature, consumedOneShotIds: const <String>{});
      _loadSiquijorQaHandoff(arrival);
      return;
    }
    final authoredRuntimeSeed =
        canonicalRuntimeResolution.authoredRuntimeSeed;
    if (authoredRuntimeSeed != null) {
      _reconstructAuthoredEndgameRuntime(
        authoredRuntimeSeed,
        canonicalCampaign: _campaign,
      );

      // M77.36K.10.12: canonical QA fresh runtime atomic-apply convergence.
      // The authored reconstruction remains the only QA seed. Davao arrival
      // and hold package those fresh in-memory owners through the same atomic
      // apply path as Continue Story, without reading or writing player state.
      if (_supportsCanonicalDavaoRuntimePhase(phase) ||
          _supportsTrioLastStandRuntimePhase(phase)) {
        final freshCanonicalQaRuntime =
            SuroyBook1EndgameDecodedRuntimeState(
          canonicalPhaseId: phase.name,
          mapId: definition.mapId,
          traySignature: _loadedTraySignature,
          objective: _objectiveState,
          pressure: _pressureState,
          pveRuntime: _pveState,
          combatTurn: _combatTurn,
          pveStatus: _pveStatusState,
          book1BossSkill: _book1BossSkillState,
          aswangSkill: _aswangSkillState,
          tikbalangSkill: _tikbalangSkillState,
          kapreSkill: _kapreSkillState,
          playerManananggalSkill: _manananggalSkillState,
          sirenaSkill: _sirenaSkillState,
          duwendeSkill: _duwendeSkillState,
          endgameActionsRemaining: _endgameActionsRemaining,
          consumedOneShotIds: const <String>{},
        );
        final appliedCanonicalDavaoQaRuntime = _applyCanonicalDavaoRuntime(
          phase: phase,
          restored: freshCanonicalQaRuntime,
        );
        if (!appliedCanonicalDavaoQaRuntime) {
          throw StateError(
            'Canonical Davao QA authored runtime failed atomic apply.',
          );
        }
      }
      // M77.36K.10.12 END: fresh QA only; no storage load or save.
      return;
    }
    _resolvedObjectiveDefinition = null;
    _objectiveState = null;
    _pressureState = const SuroyObjectivePressureState();
    _pveState = const SuroyPveRuntimeState();
    setState(() {
      _loading = false;
      _persistenceWarning = null;
    });
  }
  // Replay the pure story transitions in memory to reach the Chapter 18 Court.
  // The Coin lesson entry waits for player input; the summoned entry advances
  // through the same Tribute commit after this shared reconstruction.
  void _seedKaptanCoinLessonQa({bool openTutorial = true}) {
    final reveal = const SuroyBook1AlitaptapBattlefieldRevealFactory().complete(
      campaign: _campaign!, party: _playerParty,
      reached: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ), exploration: _bookState,
    );
    _applyAlitaptapBattlefieldReveal(reveal);
    _alitaptapArmyVisible = true;
    for (var panel = 0; panel < SuroyBaleteCoinDiscoveryProgress.panelCount;
        panel++) {
      final next = const SuroyBook1BaleteCoinDiscoveryFactory().advance(
        campaign: _campaign!, party: _playerParty,
        runtime: _currentCanonicalRuntime(
          phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
        ), exploration: _bookState,
      );
      _campaign = next.campaign;
      _consumedCanonicalOneShotIds = next.runtime.consumedOneShotIds;
    }
    // QA follows the same discovery-to-tray order without writing player data.
    _battleTray = _battleTray.withQuantity(
      SuroyKaptanCoinTutorialProgress.coinKey, 1,
    );
    _loadedTraySignature = _battleTray.signature;
    _campaign = const SuroyKaptanCoinTutorialProgress(0).stamp(_campaign!);
    for (var line = 0; line < SuroyRevealedCourtRefusalProgress.lineCount;
        line++) {
      final next = const SuroyBook1RevealedCourtRefusalFactory().advance(
        campaign: _campaign!, party: _playerParty,
        runtime: _currentCanonicalRuntime(
          phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
        ), exploration: _bookState,
      );
      _campaign = next.campaign;
      _consumedCanonicalOneShotIds = next.runtime.consumedOneShotIds;
    }
    if (!_revealedCourtRefusalComplete) {
      throw StateError('The Chapter 19 QA Coin lesson has no reached Court.');
    }
    if (openTutorial) _openKaptanCoinTutorial();
  }

  void _seedKaptanSummonedQa() {
    if (!widget.isEphemeralQa || !_isAlitaptapBattlefieldReveal ||
        !_revealedCourtRefusalComplete) {
      throw StateError('The summoned QA checkpoint needs the reached Court.');
    }
    final armed = const SuroyKaptanCoinTutorialProgress(4)
        .stamp(_campaign!);
    final committed = const SuroyBook1TributeCommitFactory().commit(
      campaign: armed,
      tray: _battleTray,
      party: _playerParty,
      runtime: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ),
    );
    var afterFarewell = committed.campaign;
    for (var line = 0; line < SuroyKaptanTributeFarewellProgress.lineCount;
        line++) {
      afterFarewell = SuroyKaptanTributeFarewellProgress
          .read(afterFarewell).advance(afterFarewell);
    }
    _campaign = afterFarewell;
    _battleTray = committed.tray;
    _loadedTraySignature = committed.tray.signature;
    _playerParty = committed.party;
    _consumedCanonicalOneShotIds = committed.runtime.consumedOneShotIds;
    _kaptanTutorialActive = false;
    _kaptanTributeSelectionActive = false;
    _kaptanFarewellActive = false;
    _kaptanTributeAnimationActive = false;
    _kaptanBattle = const SuroyBakunawaFinalBattleRuntime().begin(
      const SuroyBakunawaFinalBattleRuntime().create(),
    );
    if (!_isKaptanTributePhase ||
        SuroyKaptanTributeFarewellProgress.read(_campaign!).pending ||
        _playerParty.activeBeings.isNotEmpty ||
        _kaptanBattle!.battle.phase !=
            SuroyBakunawaBattlePhase.holyRainOneReady) {
      throw StateError('The summoned QA checkpoint is inconsistent.');
    }
  }
void _loadChapter16SiquijorQaPreset() {
    _campaign = const SuroyCampaignState(
      campaignId: 'suroy_story',
      currentChapterId: 'chapter_16',
      currentStoryNodeId: 'chapter16_siquijor_leviathan',
      unlockedCourtIds: <String>{SuroyBook1MapIds.siquijor},
    );
    _campaign = const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
      campaign: _campaign!, phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport);
    _chapter16PreludeActive = true;
    _resolvedObjectiveDefinition = null;
    _objectiveState = null;
    _pressureState = const SuroyObjectivePressureState();
    _pveState = const SuroyPveRuntimeState();

    SuroyPlayerBeing authored(
      String id,
      SuroyPlayerBeingKind kind,
      int hex,
    ) {
      final stats = SuroyPlayerBeingStatsCatalog.forKind(kind);
      return SuroyPlayerBeing(
        runtimeId: id,
        kind: kind,
        hex: hex,
        maxHp: stats.maxHp,
        hp: stats.maxHp,
        attackDamage: stats.attackDamage,
        attackRange: stats.attackRange,
      );
    }

    _playerParty = SuroyPlayerPartyState(
      beings: <String, SuroyPlayerBeing>{
        // M77.5: these are audited INTERNAL Court 15 ids derived from the
        // requested VISIBLE display hexes. Never treat display labels as raw ids.
        // display 2 -> internal 5; display 11 -> 2; display 22 -> 1;
        // display 13 -> 8. The Boy is a cutscene actor on display 12 -> internal 3.
        'chapter16_aswang': authored(
          'chapter16_aswang',
          SuroyPlayerBeingKind.aswang,
          5,
        ),
        'chapter16_duwende': authored(
          'chapter16_duwende',
          SuroyPlayerBeingKind.duwende,
          2,
        ),
        'chapter16_tikbalang': authored(
          'chapter16_tikbalang',
          SuroyPlayerBeingKind.tikbalang,
          1,
        ),
        'chapter16_kapre': authored(
          'chapter16_kapre',
          SuroyPlayerBeingKind.kapre,
          8,
        ),
      },
      nextOrdinal: 5,
    );
    _selectedPlayerBeingId = 'chapter16_aswang';
    _combatTurn = SuroyPveTurnState.begin(
      _playerParty.activeBeings.map((being) => being.runtimeId),
    );
    _battleTray = const SuroyTraySnapshot();
    _loadedTraySignature = 'qa.chapter16.ephemeral';
    _endgameActionsRemaining = 5;
    _chapter16QaBeat = 0;

    final reveal = <int>{
      // Chapter 16 opening formation: display 2, 11, 12, 13 and 22.
      1,
      2,
      3,
      5,
      8,
      ..._visibleFrom(3, radius: 2),
    };
    _bookState = SuroyBook1ExplorationState(
      maps: <String, SuroyMapExplorationState>{
        widget.mapId: SuroyMapExplorationState(
          mapId: widget.mapId,
          currentHex: 3,
          discoveredHexes: reveal,
        ),
      },
    );

    setState(() {
      _loading = false;
      _persistenceWarning = null;
    });
  }

  void _loadSiquijorSirenaQaPreset(
    SuroyCampaignState campaign, {
    bool openIntroduction = true,
  }) {
    const progression = SuroyBook1SiquijorSirenaProgression();
    final entry = progression.enter(
      pve: const SuroyPveRuntimeState(),
      bossSkills: const SuroyBook1BossSkillState(),
      party: _playerParty,
      accessibleHexes: {for (var hex = 0; hex < _hexCount; hex++) hex},
      difficulty: widget.encounterDifficulty,
    );
    if (!entry.pve.book1Bosses.containsKey(
          SuroyBook1SiquijorSirenaProgression.runtimeId,
        )) {
      throw StateError('Canonical Sirena QA entry could not be seeded.');
    }
    _campaign = campaign;
    _resolvedObjectiveDefinition = null;
    _objectiveState = const SuroyObjectiveEngine()
        .begin(SuroyBook1EndgameSiquijorProfile.objective)
        .copyWith(
          status: SuroyObjectiveStatus.completed,
          heldRounds: SuroyBook1EndgameSiegeContract.requiredHoldRounds,
          round: SuroyBook1EndgameSiegeContract.requiredHoldRounds + 1,
        );
    _pressureState = SuroyObjectivePressureState(
      emittedWaveIds: {
        for (final wave in SuroyBook1EndgameSiquijorProfile.pressure.waves)
          wave.id,
      },
    );
    final restored = SuroyBook1EndgameDecodedRuntimeState(
      canonicalPhaseId: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss.name,
      mapId: widget.mapId,
      traySignature: _loadedTraySignature,
      objective: _objectiveState,
      pressure: _pressureState,
      pveRuntime: entry.pve,
      combatTurn: _combatTurn,
      pveStatus: _pveStatusState,
      book1BossSkill: entry.bossSkills,
      aswangSkill: _aswangSkillState,
      tikbalangSkill: _tikbalangSkillState,
      kapreSkill: _kapreSkillState,
      playerManananggalSkill: _manananggalSkillState,
      sirenaSkill: _sirenaSkillState,
      duwendeSkill: _duwendeSkillState,
      endgameActionsRemaining: _endgameActionsRemaining,
      consumedOneShotIds: _consumedCanonicalOneShotIds,
    );
    if (!_applyCanonicalDavaoRuntime(
      phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      restored: restored,
    )) {
      throw StateError('Canonical Sirena QA runtime failed atomic apply.');
    }
    if (openIntroduction) _openSirenaIntroduction();
  }

  void _seedQaPressure(int waveCount) {
    final definition = _resolvedObjectiveDefinition;
    if (definition == null || waveCount <= 0) return;
    final profile = SuroyBook1ObjectivePressureCatalog.forObjective(definition.id);
    if (profile == null) return;

    for (var sequence = 1; sequence <= waveCount; sequence++) {
      final pressure = const SuroyObjectivePressureEngine().resolve(
        profile: profile,
        state: _pressureState,
        trigger: SuroyObjectivePressureTrigger.onHoldProgress,
        progressSequence: sequence,
      );
      var nextPve = _pveState;
      for (final directive in pressure.directives) {
        final tuned = _activeCombatModifiers.applyToPressure(directive);
        final spawn = const SuroyStoryGabaSpawnRuntime().applyDirective(
          state: nextPve,
          directive: tuned,
          spawnCandidates: SuroyBook1PveSpawnCatalog.defaultEdgeCandidates,
          seed: 7600 + sequence,
          reservedHexes: <int>{
            14, 15, 17, 20,
            ..._occupiedPressureSpawnHexes,
          },
        );
        if (!spawn.state.waves.containsKey(directive.waveId)) return;
        nextPve = spawn.state;
      }
      _pveState = nextPve;
      _pressureState = pressure.state;
    }
  }

  Map<int, Set<int>> get _adjacency => <int, Set<int>>{
        for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
          hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
      };

  Set<int> _visibleFrom(int currentHex, {int radius = 1}) =>
      const SuroyHexVisibilityService().visibleWithin(
        originHex: currentHex,
        radius: radius,
        adjacency: _adjacency,
      );

  Set<int> _endgameVisibleNow(int fallbackHex) {
    if (!_isEndgameCombat) return _visibleFrom(fallbackHex);
    final visible = _currentAlliedEndgameSight(fallbackHex);
    return <int>{
      ...visible,
      if (_sirenaIntroductionRevealIsVisible)
        ...SuroyBook1EndgameSiquijorProfile.sirenaIntroductionRevealHexes,
    };
  }

  Set<int> _currentAlliedEndgameSight(int fallbackHex) {
    return const SuroyEndgamePartySight().visibleNow(
      party: _playerParty, fallbackHex: fallbackHex, adjacency: _adjacency);
  }

  Future<void> _commitEndgameBeingDiscovery(
    String runtimeId,
    int beingHex,
  ) async {
    if (!_isEndgameCombat || !mounted) return;
    final being = _playerParty.beings[runtimeId];
    if (being == null || !being.isActive) return;
    final map = _bookState.forMap(widget.mapId);
    final next = const SuroyFogOfWarProjector().commitVisibleDiscovery(
      exploration: map,
      visibleNow: _visibleFrom(
        beingHex,
        radius: SuroyDulaGameplayParity.moveAllowance(being),
      ),
    );
    final state = _bookState.updateMap(next);
    setState(() => _bookState = state);
    await _save(state);
    if (widget.isEphemeralQa) {
      await _tryEnterBiringanManananggal();
      await _tryEnterDavaoTiyanak();
      await _tryEnterSiquijorSirena();
    }
  }

  SuroyEncounterCombatModifiers get _activeCombatModifiers =>
      widget.encounterModifiers ??
      SuroyEncounterDifficultyCatalog.forDifficulty(
        widget.encounterDifficulty,
      );

  SuroyHexAccessProfile get _activeProfile =>
      widget.accessProfile ??
      const SuroyBook1StoryAccessRegistry().resolve(
        mapId: widget.mapId,
        campaign: _campaign,
      );

  Set<String> get _activeStoryFlags => <String>{
        ...?_campaign?.storyFlags,
        ...widget.storyFlags,
      };

  Future<void> _moveTo(int targetHex) async {
    final map = _bookState.forMap(widget.mapId);
    final current = map.currentHex ?? _definition.startHex;

    if (!_activeProfile.canEnter(targetHex, _activeStoryFlags)) {
      _blocked('That hex is not accessible in the current story.');
      return;
    }

    if (!(_adjacency[current] ?? const <int>{}).contains(targetHex)) {
      _blocked('Explore one adjacent hex at a time.');
      return;
    }

    var next = map.copyWith(currentHex: targetHex);
    final visible = _visibleFrom(targetHex);
    next = const SuroyFogOfWarProjector().commitVisibleDiscovery(
      exploration: next,
      visibleNow: visible,
    );

    final state = _bookState.updateMap(next);
    setState(() => _bookState = state);
    await _save(state);
  }

  Future<void> _activateMarker(SuroyAdventureMarker marker) async {
    final campaign = _campaign;
    if (campaign == null) {
      _blocked('Story progress is not loaded yet.');
      return;
    }

    const service = SuroyAdventureMarkerActivationService();
    final activation = service.activate(
      marker: marker,
      campaign: campaign,
    );

    if (activation.kind == SuroyMarkerActivationKind.alreadyCompleted) {
      _blocked(activation.message ?? 'Already completed.');
      return;
    }

    if (activation.kind == SuroyMarkerActivationKind.encounter) {
      final completed = await Navigator.push<bool>(
        context,
        MaterialPageRoute<bool>(
          builder: (_) => SuroyMarkerEncounterScreen(
            encounterId: activation.encounterId ?? marker.id,
            title: marker.label,
          ),
        ),
      );
      if (completed != true || !mounted) return;

      final updated = service.completeEncounter(
        marker: marker,
        campaign: campaign,
      );
      await widget.campaignRepository.saveCampaign(updated);
      if (!mounted) return;
      setState(() => _campaign = updated);
      _blocked('Encounter completed.');
      return;
    }

    await widget.campaignRepository.saveCampaign(activation.campaign);
    if (!mounted) return;
    setState(() => _campaign = activation.campaign);

    if (activation.message != null) {
      _blocked(activation.message!);
    }
  }

  String? get _selectedActiveBeingId {
    final selected = _selectedPlayerBeingId;
    if (selected != null &&
        (_playerParty.beings[selected]?.isActive ?? false)) {
      return selected;
    }
    return _playerParty.firstActive?.runtimeId;
  }

  String get _selectedBasicAttackName {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    if (being == null) return 'ATTACK';
    return SuroyPlayerBasicAttackCatalog.forKind(being.kind).name;
  }

  bool get _endgameCanSpendPlayerAction =>
      !_siquijorSiegeEntryInProgress &&
      !_siquijorBossTransitionInProgress &&
      !_sirenaHoldTransitionActive &&
      !_sirenaDefeatTransitionInProgress &&
      !_sirenaDefeatPending &&
      !_isSiquijorSirenaDefeated &&
      !_isKapreDefeatCinematic &&
      !_kapreDefeatCinematicActive &&
      !_kapreDefeatEntryInProgress &&
      !_trioLastStandEntryInProgress &&
      !_trioLastStandResponseInProgress &&
      !_trioLastStandComplete &&
      !_alitaptapEntryInProgress &&
      !_isLegacyCoinShineFogClear &&
      !_isAlitaptapBattlefieldReveal &&
      !_isKaptanTributePhase &&
      !_alitaptapCinematicActive &&
      !_canCompleteSiquijorSirenaDefeat &&
      !_isSiquijorReturn &&
      !_manananggalIntroductionBlocksCombat &&
      !_sirenaIntroductionBlocksCombat &&
      !_siquijorDepartureInProgress &&
      !_canReturnFromBiringan &&
      !_biringanBossTransitionInProgress &&
      !_tiyanakIntroductionBlocksCombat &&
      !_biringanDepartureInProgress &&
      !_canDepartDavaoForBiringan &&
      !_canonicalBiringanRestoreUnavailable &&
      !_davaoBossTransitionInProgress &&
      !_canonicalDavaoBossRestoreUnavailable &&
      !_automaticSiegeRoundInProgress &&
      _canonicalDavaoPendingCommits == 0 &&
      _combatTurn.phase == SuroyPveTurnPhase.player &&
      _endgameActionsRemaining > 0 && _bakhoConcealedSpawnIds.isEmpty;

  bool get _endgameCanPass =>
      _combatTurn.phase == SuroyPveTurnPhase.player &&
      !_storyDefeated && !_freeBattleBlocked &&
      _canonicalDavaoPendingCommits == 0 &&
      !_canonicalDavaoAttackCommitInProgress &&
      !_sirenaHoldTransitionActive &&
      !_sirenaDefeatTransitionInProgress &&
      (!_sirenaDefeatPending || _book1BossDeathSnapshots.isEmpty) &&
      !_isSiquijorSirenaDefeated &&
      (!_isKapreDefeatCinematic || _canEnterTrioLastStand) &&
      !_kapreDefeatCinematicActive &&
      !_kapreDefeatEntryInProgress &&
      !_trioLastStandEntryInProgress &&
      !_trioLastStandResponseInProgress &&
      !_trioLastStandComplete &&
      !_alitaptapEntryInProgress &&
      !_isLegacyCoinShineFogClear &&
      !_isAlitaptapBattlefieldReveal &&
      !_isKaptanTributePhase &&
      !_alitaptapCinematicActive &&
      (!_canCompleteSiquijorSirenaDefeat || _book1BossDeathSnapshots.isEmpty);

  bool _canPlayerMoveAction(String runtimeId) =>
      _isEndgameCombat
          ? _endgameCanSpendPlayerAction
          : _combatTurn.canMove(runtimeId);

  bool _canPlayerAttackAction(String runtimeId) =>
      _isEndgameCombat
          ? _endgameCanSpendPlayerAction
          : _combatTurn.canAttack(runtimeId);

  final _automaticTurnHandoff = SuroyAutomaticTurnHandoff();
  final _actionPresentationActivity = SuroyActionPresentationActivity();
  bool _automaticTurnFrameQueued = false;

  void _scheduleExhaustedPlayerTurn() {
    if (_freeBattleBlocked) return;
    if (_storyDefeated) return;
    if (!_isEndgameCombat || _endgameActionsRemaining != 0 ||
        _sirenaDefeatPending || _sirenaDefeatTransitionInProgress ||
        _sirenaHoldTransitionActive ||
        _isSiquijorSirenaDefeated || _isKapreDefeatCinematic ||
        _kapreDefeatCinematicActive || _kapreDefeatEntryInProgress ||
        _trioLastStandEntryInProgress ||
        _trioLastStandResponseInProgress || _trioLastStandComplete ||
        _alitaptapEntryInProgress || _isLegacyCoinShineFogClear ||
        _isAlitaptapBattlefieldReveal || _isKaptanTributePhase ||
        _alitaptapCinematicActive ||
        _canCompleteSiquijorSirenaDefeat ||
        _automaticTurnFrameQueued || _automaticTurnHandoff.pending) return;
    final round = _combatTurn.round;
    final checkpoint = _campaign?.activeCheckpointId;
    _automaticTurnFrameQueued = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _automaticTurnFrameQueued = false;
      if (!mounted) return;
      _automaticTurnHandoff.request(
        isCurrent: () => mounted && !_loading && !_freeBattleBlocked && !_storyDefeated && _isEndgameCombat &&
            _combatTurn.round == round && _campaign?.activeCheckpointId == checkpoint &&
            _combatTurn.phase == SuroyPveTurnPhase.player && _endgameActionsRemaining == 0 &&
            _persistenceWarning == null && !_chapter16PreludeActive &&
            !_tiyanakIntroductionBlocksCombat && !_manananggalIntroductionBlocksCombat &&
            !_sirenaIntroductionBlocksCombat && !_sirenaHoldTransitionActive &&
            !_tiyanakCinematicPending && !_manananggalDefeatPending &&
            !_tiyanakCinematicScheduled && !_manananggalSceneScheduled &&
            !_tiyanakDefeatImpactActive && !_manananggalPanActive &&
            !_biringanRouteScheduled && !_siquijorRouteScheduled &&
            !_canonicalDavaoBossRestoreUnavailable && !_canonicalBiringanRestoreUnavailable,
        ready: () => !_actionPresentationActivity.busy &&
            _canonicalDavaoPendingCommits == 0 && !_canonicalDavaoAttackCommitInProgress &&
            !_automaticSiegeRoundInProgress && !_davaoBossTransitionInProgress &&
            !_biringanBossTransitionInProgress && !_siquijorBossTransitionInProgress &&
            !_biringanDepartureInProgress &&
            !_siquijorDepartureInProgress && !_siquijorSiegeEntryInProgress &&
            _bakhoConcealedSpawnIds.isEmpty,
        handoff: _endPlayerPhase,
      );
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  void _consumePlayerMoveAction(String runtimeId) {
    if (_isEndgameCombat) {
      _endgameActionsRemaining =
          (_endgameActionsRemaining - 1).clamp(0, 5).toInt();
      if (_kaptanBattle == null) _scheduleExhaustedPlayerTurn();
      return;
    }
    _combatTurn = _combatTurn.consumeMove(runtimeId);
  }

  void _consumePlayerAttackAction(String runtimeId) {
    if (_isEndgameCombat) {
      _endgameActionsRemaining =
          (_endgameActionsRemaining - 1).clamp(0, 5).toInt();
      _scheduleExhaustedPlayerTurn();
      return;
    }
    _combatTurn = _combatTurn.consumeAttack(runtimeId);
  }

  String _playerActionUnavailableMessage(String legacyMessage) {
    if (_isEndgameCombat &&
        _combatTurn.phase == SuroyPveTurnPhase.player &&
        _endgameActionsRemaining <= 0) {
      return 'No Suroy actions remain this round.';
    }
    return legacyMessage;
  }

  bool get _selectedCanMove {
    final selectedId = _selectedActiveBeingId;
    return selectedId != null &&
        !_selectedIsEndgameAlliedAi &&
        !_aswangSkillState.isBalatKayoActive(selectedId) &&
        _canPlayerMoveAction(selectedId);
  }

  bool get _selectedCanAttack {
    final selectedId = _selectedActiveBeingId;
    return selectedId != null &&
        !_selectedIsEndgameAlliedAi &&
        !_aswangSkillState.isBalatKayoActive(selectedId) &&
        _canPlayerAttackAction(selectedId);
  }

  // M77.36K.10.9.1: canonical Davao runtime capture bridge.
  //
  // Capture is deliberately separated from commit triggers. K.10.9.1 proves
  // the live owners map into the validated typed facade without changing when
  // Story or QA persists. Party state remains owned by partyRepository.
  SuroyBook1EndgameDecodedRuntimeState _currentCanonicalRuntime({
    required SuroyBook1EndgamePhase phase,
    SuroyPveRuntimeState? pve,
  }) =>
      SuroyBook1EndgameDecodedRuntimeState(
        canonicalPhaseId: phase.name,
        mapId: widget.mapId,
        traySignature: _loadedTraySignature,
        objective: _objectiveState,
        pressure: _pressureState,
        pveRuntime: pve ?? _pveState,
        combatTurn: _combatTurn,
        pveStatus: _pveStatusState,
        book1BossSkill: _book1BossSkillState,
        aswangSkill: _aswangSkillState,
        tikbalangSkill: _tikbalangSkillState,
        kapreSkill: _kapreSkillState,
        playerManananggalSkill: _manananggalSkillState,
        sirenaSkill: _sirenaSkillState,
        duwendeSkill: _duwendeSkillState,
        endgameActionsRemaining: _endgameActionsRemaining,
        consumedOneShotIds: _consumedCanonicalOneShotIds,
      );

  // ignore: unused_element
  Future<bool> _captureCanonicalDavaoRuntime({
    required SuroyBook1EndgamePhase phase,
    Set<String> consumedOneShotIds = const <String>{},
  }) async {
    final canonicalMapId =
        const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId;
    final supportsDavaoCapture =
        phase == SuroyBook1EndgamePhase.ch16DavaoArrival ||
        phase == SuroyBook1EndgamePhase.ch16DavaoHoldGround ||
        phase == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss ||
        phase == SuroyBook1EndgamePhase.ch16BiringanArrival ||
        phase == SuroyBook1EndgamePhase.ch16BiringanHoldGround ||
        phase == SuroyBook1EndgamePhase.ch16BiringanManananggalBoss ||
        phase == SuroyBook1EndgamePhase.ch16SiquijorReturn ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorHoldGround ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated ||
        phase == SuroyBook1EndgamePhase.ch17KapreDefeatCinematic ||
        _supportsTrioLastStandRuntimePhase(phase);
    if (widget.isEphemeralQa ||
        _loadedTraySignature.isEmpty ||
        widget.mapId != canonicalMapId ||
        !supportsDavaoCapture) {
      return false;
    }

    return const SuroyBook1EndgameRuntimeStateRepository().saveRuntime(
      canonicalPhaseId: phase.name,
      mapId: canonicalMapId,
      traySignature: _loadedTraySignature,
      objective: _objectiveState,
      pressure: _pressureState,
      pveRuntime: _pveState,
      combatTurn: _combatTurn,
      pveStatus: _pveStatusState,
      book1BossSkill: _book1BossSkillState,
      aswangSkill: _aswangSkillState,
      tikbalangSkill: _tikbalangSkillState,
      kapreSkill: _kapreSkillState,
      playerManananggalSkill: _manananggalSkillState,
      sirenaSkill: _sirenaSkillState,
      duwendeSkill: _duwendeSkillState,
      endgameActionsRemaining: _endgameActionsRemaining,
      consumedOneShotIds: consumedOneShotIds,
    );
  }
  // M77.36K.10.9.1 END: capture-only; no save trigger.

  // K.10.62 extends the canonical Story persistence boundary without
  // rewriting the frozen K.10.9.1/K.10.10.1 Chapter 16-17 contracts.
  bool _supportsTrioLastStandRuntimePhase(SuroyBook1EndgamePhase phase) =>
      phase == SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand;

  bool _supportsCoinShineRuntimePhase(SuroyBook1EndgamePhase phase) =>
      phase == SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic;

  bool _supportsAlitaptapRuntimePhase(SuroyBook1EndgamePhase phase) =>
      phase == SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;

  bool _supportsCanonicalStoryRuntimePhase(SuroyBook1EndgamePhase phase) =>
      _supportsCanonicalDavaoRuntimePhase(phase) ||
      _supportsTrioLastStandRuntimePhase(phase) ||
      _supportsCoinShineRuntimePhase(phase) ||
      _supportsAlitaptapRuntimePhase(phase) ||
      phase == SuroyBook1EndgamePhase.ch19KaptanTributeCinematic;

  // M77.36K.10.14: identity-gated normal Story Davao save helper.
  // Resolve the phase from the current canonical campaign instead of trusting
  // a caller-provided phase. This helper remains uncalled until audited commit
  // boundaries are wired in later milestones.
  // ignore: unused_element
  Future<bool> _saveCanonicalDavaoRuntime() async {
    if (!widget.storyFacing || widget.isEphemeralQa) return false;

    final canonicalRuntimeResolution =
        const SuroyBook1EndgameRuntimeReconstructionAdapter()
            .resolve(_campaign);
    final phase = canonicalRuntimeResolution?.phase;
    if (phase == null ||
        (!_supportsCanonicalDavaoRuntimePhase(phase) &&
            !_supportsTrioLastStandRuntimePhase(phase) &&
            !_supportsCoinShineRuntimePhase(phase) &&
            !_supportsAlitaptapRuntimePhase(phase))) {
      return false;
    }

    final canonicalMapId =
        const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId;
    if (_loadedTraySignature.isEmpty || widget.mapId != canonicalMapId) {
      return false;
    }

    final saved = await _captureCanonicalDavaoRuntime(
      phase: phase,
      consumedOneShotIds: _consumedCanonicalOneShotIds,
    );
    if (!saved && mounted) {
      setState(() {
        _persistenceWarning =
            'Unable to preserve the current Suroy encounter.';
      });
    }
    return saved;
  }
  // M77.36K.10.14 END: helper only; committed call sites remain deferred.

  // Story defeat presentation and retry checkpoint coordination.
  SuroyPlayerBeingKind? get _defeatedStoryCompanion =>
      const SuroyStoryDefeat().defeatedCompanion(
        storyMode: widget.storyFacing && !widget.isEphemeralQa,
        phase: _campaign == null ? null :
            const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!),
        party: _playerParty,
      );
  bool get _storyDefeated => _defeatedStoryCompanion != null;
  bool _storyRetryInProgress = false;
  String? _storyRetryError;

  Future<bool> _ensureStoryRetryCheckpoint({bool allowRuntimeInitialization = false}) async {
    if (!widget.storyFacing || widget.isEphemeralQa || _campaign == null) return true;
    try {
      var ready = await const SuroyStoryRetryService()
          .ensureCheckpoint(_campaign!, _loadedTraySignature);
      // Legacy Davao saves may reconstruct their opening runtime on load.
      // Make that already-loaded state durable before the first player action.
      if (!ready && allowRuntimeInitialization && !_storyDefeated &&
          !_canonicalBiringanRestoreUnavailable && !_canonicalDavaoBossRestoreUnavailable &&
          const SuroyStoryDefeat().hasLivingTrio(_playerParty) &&
          _canSaveCanonicalDavaoRuntime && await _saveCanonicalDavaoRuntime()) {
        ready = await const SuroyStoryRetryService()
            .ensureCheckpoint(_campaign!, _loadedTraySignature);
      }
      if (!ready && !_storyDefeated) {
        if (mounted) setState(() => _persistenceWarning =
            'Encounter checkpoint is unavailable. Reopen Story before continuing.');
      }
      return ready;
    } on Object {
      if (mounted) setState(() => _persistenceWarning =
          'The retry checkpoint could not be saved. Reopen Story to try again.');
      return false;
    }
  }

  Future<void> _retryStoryEncounter() async {
    if (_storyRetryInProgress || _canonicalDavaoPendingCommits > 0 ||
        _automaticSiegeRoundInProgress || _trioLastStandResponseInProgress ||
        _canonicalDavaoAttackCommitInProgress || _campaign == null) return;
    setState(() { _storyRetryInProgress = true; _storyRetryError = null; });
    try {
      await const SuroyStoryRetryService().retry(_campaign!, _loadedTraySignature);
      if (!mounted) return;
      await Navigator.of(context).pushReplacement<void, void>(MaterialPageRoute<void>(
        builder: (_) => SuroyAdventureHexMapScreen(
          mapId: widget.mapId, storyFacing: true,
          repository: widget.repository, campaignRepository: widget.campaignRepository,
          trayRepository: widget.trayRepository, partyRepository: widget.partyRepository,
        ),
      ));
    } on Object catch (error) {
      if (mounted) setState(() {
        _storyRetryInProgress = false;
        _storyRetryError = '$error';
      });
    }
  }

  Widget _buildStoryDefeat() {
    final busy = _storyRetryInProgress || _canonicalDavaoPendingCommits > 0 ||
        _automaticSiegeRoundInProgress || _trioLastStandResponseInProgress ||
        _canonicalDavaoAttackCommitInProgress;
    final name = _defeatedStoryCompanion!.name;
    return SuroyBattlePanel(
      title: 'DEFEAT', titleKey: const Key('suroy_story_defeat'),
      message: '${name[0].toUpperCase()}${name.substring(1)} was defeated.\n'
          'Keep Aswang, Duwende, and Tikbalang standing.',
      actions: [
        PisonetOrnateButton(key: const Key('suroy_story_retry'),
          primary: true, icon: Icons.replay_rounded,
          label: busy ? 'PLEASE WAIT…' : 'RETRY ENCOUNTER',
          onPressed: busy ? null : _retryStoryEncounter),
        PisonetOrnateButton(icon: Icons.arrow_back_rounded,
          label: 'BACK TO MENU',
          onPressed: busy ? null : () => Navigator.of(context).pop()),
      ],
      error: _storyRetryError,
    );
  }

  // M77.36K.10.15: party-authoritative Davao commit orchestration.
  // Persist the authoritative party snapshot before the encounter snapshot.
  // K.10.16 wires this helper only to completed player movement; completed
  // attack boundaries remain deferred.
  int _canonicalDavaoPendingCommits = 0;

  Future<bool> _saveCanonicalDavaoPartyAndRuntime() async {
    if (!_canSaveCanonicalDavaoRuntime) return false;

    _canonicalDavaoPendingCommits++;
    try {
      // Capture durable entry state before any damage or movement is written.
      final retryReady = await _ensureStoryRetryCheckpoint();
      if (!retryReady && !_storyDefeated) return false;
      final partySaved = await _savePlayerParty();
      if (!partySaved) return false;
      final saved = await _saveCanonicalDavaoRuntime();
      if (!saved) return false;
      if (_storyDefeated) return true;
      if (!await _tryEnterBiringanManananggal()) return false;
      if (!await _tryEnterDavaoTiyanak()) return false;
      if (!await _tryEnterSiquijorSirena()) return false;
      if (!await _tryCompleteSiquijorSirenaDefeat()) return false;
      if (!await _tryReturnFromBiringan()) return false;
      return await _tryDepartDavaoForBiringan();
    } finally {
      _canonicalDavaoPendingCommits--;
      if (mounted) setState(() {});
    }
  }
  // M77.36K.10.15 END: helper only; committed call sites remain deferred.

  // M77.36K.10.16: shared canonical Davao save eligibility.
  // Normal Story movement may commit encounter state only when the canonical
  // phase, authored map, and loaded party tray identify the same runtime.
  bool get _canSaveCanonicalDavaoRuntime {
    if (!widget.storyFacing || widget.isEphemeralQa) return false;

    final canonicalRuntimeResolution =
        const SuroyBook1EndgameRuntimeReconstructionAdapter()
            .resolve(_campaign);
    final phase = canonicalRuntimeResolution?.phase;
    if (phase == null ||
        (!_supportsCanonicalDavaoRuntimePhase(phase) &&
            !_supportsTrioLastStandRuntimePhase(phase) &&
            !_supportsCoinShineRuntimePhase(phase) &&
            !_supportsAlitaptapRuntimePhase(phase))) {
      return false;
    }

    final canonicalMapId =
        const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId;
    return _loadedTraySignature.isNotEmpty && widget.mapId == canonicalMapId;
  }
  // M77.36K.10.16 END: shared save eligibility.

  // M77.36K.10.18: completed canonical Davao player-attack commit.
  // The enclosing attack method calls this only after every durable ordinary
  // or Book 1 boss attack mutation is final.
  bool _canonicalDavaoAttackCommitInProgress = false;

  Future<void> _commitCompletedCanonicalDavaoPlayerAttack({
    required bool preserveExistingPartySave,
  }) async {
    if (widget.isEphemeralQa) {
      await _tryEnterBiringanManananggal();
      await _tryEnterDavaoTiyanak();
      await _tryEnterSiquijorSirena();
      await _tryCompleteSiquijorSirenaDefeat();
      await _tryDepartDavaoForBiringan();
      await _tryReturnFromBiringan();
      return;
    }
    final shouldCommitCanonical = _canSaveCanonicalDavaoRuntime;
    if (!shouldCommitCanonical && !preserveExistingPartySave) return;
    if (_canonicalDavaoAttackCommitInProgress) return;

    _canonicalDavaoAttackCommitInProgress = true;
    try {
      if (shouldCommitCanonical) {
        await _saveCanonicalDavaoPartyAndRuntime();
        return;
      }
      await _savePlayerParty();
    } finally {
      _canonicalDavaoAttackCommitInProgress = false;
      _openPendingSirenaDefeat();
    }
  }
  // M77.36K.10.18 END: completed player-attack commit.

  bool _tiyanakIntroductionScheduled = false;

  bool get _tiyanakIntroductionBlocksCombat {
    if (widget.freeBattle != null) return false;
    if (!_hasActiveDavaoTiyanak || _canonicalDavaoBossRestoreUnavailable ||
        _campaign == null || !_usesDavaoBossRound) return false;
    try {
      final progress = SuroyTiyanakIntroductionProgress.read(_campaign!);
      return progress != null && !progress.complete;
    } on FormatException {
      return true; // Invalid progress cannot silently skip or restart a scene.
    }
  }

  void _openTiyanakIntroduction() {
    if (!mounted || !_tiyanakIntroductionBlocksCombat || _tiyanakIntroductionScheduled) return;
    _tiyanakIntroductionScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final progress = SuroyTiyanakIntroductionProgress.read(_campaign!)!;
        await showGeneralDialog<void>(
          context: context,
          barrierDismissible: false,
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (sceneContext, animation, secondaryAnimation) => SuroyTiyanakIntroduction(
            progress: progress,
            backgroundAsset: _definition.assetPath,
            portraitBuilder: (context, line) => _Chapter16Scene1PortraitFrame(
              asset: SuroyTiyanakIntroduction.portraits[line],
              alignment: line == 3 ? Alignment.topCenter : Alignment.center,
              scale: 1,
              flipX: false,
              imageKey: ValueKey<String>('k32_portrait_$line'),
            ),
            saveProgress: (next) async {
              final campaign = next.stamp(_campaign!);
              if (!widget.isEphemeralQa) {
                await widget.campaignRepository.saveCampaign(campaign);
              }
              if (!mounted) throw StateError('Court closed during introduction save.');
              setState(() => _campaign = campaign);
            },
          ),
          transitionBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        );
      } on Object {
        if (mounted) {
          setState(() => _persistenceWarning =
              'The saved introduction is unavailable. Progress was not reset.');
        }
      } finally {
        if (mounted) setState(() => _tiyanakIntroductionScheduled = false);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  // M77.36K.10.27: one canonical Davao Hold -> Tiyanak boundary.
  bool _davaoBossTransitionInProgress = false;
  bool _canonicalDavaoBossRestoreUnavailable = false;

  SuroyBook1EndgamePhase? get _davaoPhaseForProgression {
    if (_campaign == null || !widget.storyFacing ||
        widget.mapId != SuroyBook1MapIds.davao) return null;
    final phase = const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!);
    if (phase != null) return phase;
    if (!widget.isEphemeralQa) return null;
    return switch (widget.qaPreset) {
      SuroyEndgameQaPreset.davaoOpening => SuroyBook1EndgamePhase.ch16DavaoArrival,
      SuroyEndgameQaPreset.davaoWave3 => SuroyBook1EndgamePhase.ch16DavaoHoldGround,
      SuroyEndgameQaPreset.davaoTiyanakReveal => SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss,
      _ => null,
    };
  }

  bool get _hasActiveDavaoTiyanak =>
      widget.mapId == SuroyBook1MapIds.davao &&
      _pveState.activeBook1Bosses.any((boss) => boss.boss == SuroyBook1EndgameBoss.tiyanak);

  Set<int> get _davaoTiyanakOccupiedHexes => <int>{
    if (widget.mapId == SuroyBook1MapIds.davao)
      for (final boss in _pveState.activeBook1Bosses)
        if (boss.boss == SuroyBook1EndgameBoss.tiyanak) boss.hex,
  };

  Set<int> get _biringanManananggalOccupiedHexes => <int>{
    if (widget.mapId == SuroyBook1MapIds.biringan)
      for (final boss in _pveState.activeBook1Bosses)
        if (boss.boss == SuroyBook1EndgameBoss.manananggal) boss.hex,
  };

  Set<int> get _siquijorSirenaOccupiedHexes => <int>{
    if (widget.mapId == SuroyBook1MapIds.siquijor)
      for (final boss in _pveState.activeBook1Bosses)
        if (boss.boss == SuroyBook1EndgameBoss.sirena) boss.hex,
  };

  bool get _usesDavaoBossRound =>
      _davaoPhaseForProgression == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss;

  bool get _canEnterDavaoTiyanak =>
      _campaign != null && !_davaoBossTransitionInProgress &&
      const SuroyBook1DavaoTiyanakProgression().canEnter(
        allowCasualties: widget.freeBattle != null,
        phase: _davaoPhaseForProgression, objective: _objectiveState,
        pressure: _pressureState, pve: _pveState, party: _playerParty,
      );

  SuroyPveRuntimeState _prepareDavaoTiyanakOpening(SuroyPveRuntimeState source) =>
      const SuroyBook1TiyanakOpeningRuntime().prepare(
        pve: source, party: _playerParty, difficulty: widget.encounterDifficulty,
        accessibleHexes: _currentAccessibleHexes.toSet(),
        reservedHexes: <int>{
          _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
        }, random: widget.bossSpawnRandom ?? math.Random());

  Future<bool> _tryEnterDavaoTiyanak() async {
    if (_storyDefeated) return true;
    if (!mounted || !_canEnterDavaoTiyanak) return true;
    final previousCampaign = _campaign!;
    final previousPve = _pveState;
    final previousDefinition = _resolvedObjectiveDefinition;
    final completedCampaign = previousCampaign.copyWith(storyFlags: <String>{
      ...previousCampaign.storyFlags, SuroyBook1EndgameDavaoProfile.completeFlag,
    });
    final nextCampaign = const SuroyTiyanakIntroductionProgress().stamp(
      const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: completedCampaign, phase: SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss,
      ),
    )!);
    final nextPve = _prepareDavaoTiyanakOpening(previousPve);
    if (identical(nextPve, previousPve)) {
      _blocked('The boss and its companions need room to appear. Clear space, then Pass.');
      return true;
    }
    setState(() {
      _davaoBossTransitionInProgress = true;
      _pveState = nextPve;
      _campaign = nextCampaign;
      _resolvedObjectiveDefinition = null;
    });
    try {
      // Party already committed at the enclosing action/round boundary.
      // Write destination runtime before its active checkpoint. A failed
      // campaign write leaves only an unreachable snapshot, never a pointer
      // to an absent encounter. QA performs neither write.
      if (!widget.isEphemeralQa) {
        final saved = await _captureCanonicalDavaoRuntime(
          phase: SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss,
          consumedOneShotIds: _consumedCanonicalOneShotIds,
        );
        if (!saved) throw StateError('Tiyanak encounter could not be saved.');
        await widget.campaignRepository.saveCampaign(nextCampaign);
      }
      if (!mounted) return true;
      _openTiyanakIntroduction();
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !_usesDavaoBossRound) return;
        _blocked(const SuroyBook1EndgameNanaiCues()
            .messageFor(SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss));
      });
      return true;
    } on Object catch (_) {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _pveState = previousPve;
          _resolvedObjectiveDefinition = previousDefinition;
          _persistenceWarning = 'The next encounter could not be saved. Try Pass again.';
        });
        _blocked('The next encounter could not be saved. Try Pass again.');
      }
      return false;
    } finally {
      if (mounted) setState(() => _davaoBossTransitionInProgress = false);
    }
  }
  // M77.36K.10.27 END: one canonical boundary; no teleport or next-map routing.

  // K34: shared Biringan Hold -> authored boss, preserving reached owners.
  bool _biringanBossTransitionInProgress = false;

  SuroyBook1EndgamePhase? get _biringanPhaseForProgression {
    if (_campaign == null || !widget.storyFacing || widget.mapId != SuroyBook1MapIds.biringan) return null;
    final phase = const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!);
    if (phase != null) return phase;
    if (!widget.isEphemeralQa) return null;
    return switch (widget.qaPreset) {
      SuroyEndgameQaPreset.biringanOpening => SuroyBook1EndgamePhase.ch16BiringanArrival,
      SuroyEndgameQaPreset.biringanWave3 => SuroyBook1EndgamePhase.ch16BiringanHoldGround,
      SuroyEndgameQaPreset.biringanManananggalReveal => SuroyBook1EndgamePhase.ch16BiringanManananggalBoss,
      _ => null,
    };
  }

  bool get _usesBiringanBossRound =>
      _biringanPhaseForProgression == SuroyBook1EndgamePhase.ch16BiringanManananggalBoss;

  Set<int> get _biringanPlacementVisibleHexes => <int>{
    ...const SuroyEndgamePartySight().visibleNow(party: _playerParty,
      fallbackHex: _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
      adjacency: _adjacency),
    if (_activeProfile.isEnabledBy(_activeStoryFlags)) ..._activeProfile.forcedRevealHexes,
  };

  bool get _canEnterBiringanManananggal =>
      _campaign != null && !_biringanBossTransitionInProgress &&
      const SuroyBook1BiringanManananggalProgression().canEnter(
        allowCasualties: widget.freeBattle != null,
        phase: _biringanPhaseForProgression, objective: _objectiveState,
        pressure: _pressureState, pve: _pveState, party: _playerParty,
        fallbackHex: _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
        visibleHexes: _biringanPlacementVisibleHexes,
        accessibleHexes: _currentAccessibleHexes.toSet(),
      );

  Future<bool> _tryEnterBiringanManananggal() async {
    if (_storyDefeated) return true;
    if (!mounted) return true;
    if (!_canEnterBiringanManananggal) {
      if ((_biringanPhaseForProgression == SuroyBook1EndgamePhase.ch16BiringanArrival ||
           _biringanPhaseForProgression == SuroyBook1EndgamePhase.ch16BiringanHoldGround) &&
          _objectiveState?.status == SuroyObjectiveStatus.completed &&
          _pveState.activeEnemies.isEmpty && _pveState.book1Bosses.isEmpty &&
          const SuroyBook1BiringanManananggalProgression().eligibleLowerSpawnHexes(
            _pveState, _playerParty,
            fallbackHex: _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
            visibleHexes: _biringanPlacementVisibleHexes,
            accessibleHexes: _currentAccessibleHexes.toSet()).isEmpty) {
        _blocked('Manananggal entry is waiting for a concealed, reachable location on the outskirts. Reposition your Beings.');
      }
      return true;
    }
    final previousCampaign = _campaign!;
    final previousPve = _pveState;
    final completedCampaign = previousCampaign.copyWith(storyFlags: <String>{
      ...previousCampaign.storyFlags, SuroyBook1EndgameBiringanProfile.completeFlag,
    });
    final nextCampaign = const SuroyManananggalSceneProgress(introduction: true).stamp(
      const SuroyBook1EndgameResumeProjection().projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: completedCampaign, phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss,
      ),
    )!);
    final nextPve = const SuroyBook1BiringanManananggalProgression().spawn(
      pve: previousPve, party: _playerParty,
        random: widget.bossSpawnRandom,
        fallbackHex: _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
        visibleHexes: _biringanPlacementVisibleHexes,
        accessibleHexes: _currentAccessibleHexes.toSet(),
    );
    if (identical(nextPve, previousPve)) return true;
    setState(() {
      _biringanBossTransitionInProgress = true;
      _pveState = nextPve;
      _campaign = nextCampaign;
    });
    try {
      // Party already committed at the enclosing action/round boundary.
      // Write destination runtime before its active checkpoint. A failed
      // campaign write leaves only an unreachable snapshot, never a pointer
      // to an absent encounter. QA performs neither write.
      if (!widget.isEphemeralQa) {
        final saved = await _captureCanonicalDavaoRuntime(
          phase: SuroyBook1EndgamePhase.ch16BiringanManananggalBoss,
          consumedOneShotIds: _consumedCanonicalOneShotIds,
        );
        if (!saved) throw StateError('Manananggal encounter could not be saved.');
        await widget.campaignRepository.saveCampaign(nextCampaign);
      }
      if (!mounted) return true;
      _openManananggalIntroduction(panBeforeIntro: true);
      return true;
    } on Object catch (_) {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _pveState = previousPve;
          _persistenceWarning = 'The next encounter could not be saved. Try Pass again.';
        });
        _blocked('The next encounter could not be saved. Try Pass again.');
      }
      return false;
    } finally {
      if (mounted) setState(() => _biringanBossTransitionInProgress = false);
    }
  }

  // K48: same-map, preservation-aware Chapter16 return -> Chapter17 siege.
  bool _siquijorSiegeEntryInProgress = false;
  bool get _isSiquijorSiege => widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor && _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch17SiquijorHoldGround;

  Future<void> _tryEnterSiquijorSiege() async {
    if (!mounted || !_isSiquijorReturn || _canonicalBiringanRestoreUnavailable ||
        _siquijorSiegeEntryInProgress) return;
    setState(() => _siquijorSiegeEntryInProgress = true);
    try {
      final reached = SuroyBook1EndgameDecodedRuntimeState(
        canonicalPhaseId: SuroyBook1EndgamePhase.ch16SiquijorReturn.name,
        mapId: widget.mapId, traySignature: _loadedTraySignature,
        objective: _objectiveState, pressure: _pressureState, pveRuntime: _pveState,
        combatTurn: _combatTurn, pveStatus: _pveStatusState,
        book1BossSkill: _book1BossSkillState, aswangSkill: _aswangSkillState,
        tikbalangSkill: _tikbalangSkillState, kapreSkill: _kapreSkillState,
        playerManananggalSkill: _manananggalSkillState, sirenaSkill: _sirenaSkillState,
        duwendeSkill: _duwendeSkillState, endgameActionsRemaining: _endgameActionsRemaining,
        consumedOneShotIds: _consumedCanonicalOneShotIds);
      final arrival = const SuroyBook1SiquijorSiegeFactory().prepare(
        campaign: _campaign!, party: _playerParty, exploration: _bookState,
        reached: reached, traySignature: _loadedTraySignature);
      if (!widget.isEphemeralQa) {
        await SuroyBook1SiquijorSiegeArrivalService(
          partyRepository: widget.partyRepository, campaignRepository: widget.campaignRepository,
          explorationRepository: widget.repository).commit(arrival);
      }
      if (!mounted) return;
      setState(() {
        _campaign = arrival.campaign;
        _resolvedObjectiveDefinition = _activeCombatModifiers.applyToObjective(
          SuroyBook1EndgameSiquijorProfile.objective);
        _persistenceWarning = null;
      });
      if (!_applyCanonicalDavaoRuntime(phase: SuroyBook1SiquijorSiegeFactory.phase,
          restored: arrival.runtime)) {
        throw StateError('Siquijor siege atomic apply failed.');
      }
      _blocked(const SuroyBook1EndgameNanaiCues()
          .messageFor(SuroyBook1EndgamePhase.ch17SiquijorHoldGround));
    } on Object {
      if (mounted) setState(() {
        _persistenceWarning = 'The Siquijor siege could not be saved. Try Pass again.';
      });
    } finally {
      if (mounted) setState(() => _siquijorSiegeEntryInProgress = false);
    }
  }

  // M77.36K.10.58: one reached Chapter17 hold -> Sirena boss boundary.
  bool _siquijorBossTransitionInProgress = false;
  // M77.36K.10.62.2: presentation-only breathing room after the committed
  // hold and before the existing resumable Sirena dialogue.
  bool _sirenaHoldTransitionActive = false;
  SuroySirenaHoldTransitionStage _sirenaHoldTransitionStage =
      SuroySirenaHoldTransitionStage.settling;
  // M77.36K.10.58.4: Court-native silhouette, Hex-16 water/fog reveal, and
  // Hard-only presentation Flash Flood.
  bool _sirenaIntroductionActive = false;
  bool _sirenaIntroductionSaving = false;
  bool _sirenaIntroductionRevealPlaying = false;
  bool _sirenaIntroductionRevealComplete = false;
  int _sirenaIntroductionRevealSerial = 0;
  bool _sirenaIntroductionFloodPlaying = false;
  int _sirenaIntroductionFloodSerial = 0;
  String? _sirenaIntroductionError;

  bool get _isSiquijorSirenaBoss => widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss;

  SuroyBook1EndgamePhase? get _siquijorPhaseForProgression {
    if (_campaign == null || !widget.storyFacing ||
        widget.mapId != SuroyBook1MapIds.siquijor) {
      return null;
    }
    return const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!);
  }

  bool get _usesSiquijorSirenaBossRound =>
      _siquijorPhaseForProgression ==
      SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss;

  bool get _sirenaIntroductionRevealIsVisible {
    if (!_usesSiquijorSirenaBossRound) return false;
    if (_sirenaIntroductionRevealComplete ||
        _sirenaIntroductionFloodPlaying) {
      return true;
    }
    final campaign = _campaign;
    if (campaign == null) return false;
    try {
      return SuroySirenaIntroductionProgress.read(campaign).acknowledged;
    } on FormatException {
      return false;
    }
  }

  bool get _sirenaHoldTransitionHidesChrome =>
      _sirenaHoldTransitionActive &&
      _sirenaHoldTransitionStage == SuroySirenaHoldTransitionStage.quiet;

  bool get _sirenaIntroductionBlocksCombat {
    if (widget.freeBattle != null) return false;
    if (!_usesSiquijorSirenaBossRound || _campaign == null ||
        !_pveState.activeBook1Bosses.any(
          (boss) => boss.boss == SuroyBook1EndgameBoss.sirena,
        )) {
      return false;
    }
    try {
      return !SuroySirenaIntroductionProgress.read(_campaign!).acknowledged;
    } on FormatException {
      return true;
    }
  }

  SuroySirenaIntroductionProgress get _sirenaIntroductionProgress {
    try {
      return SuroySirenaIntroductionProgress.read(_campaign!);
    } on FormatException {
      return const SuroySirenaIntroductionProgress();
    }
  }

  SuroyBook1BossCombatant? get _sirenaIntroductionBoss =>
      _pveState.book1Bosses[
        SuroyBook1SiquijorSirenaProgression.runtimeId
      ];

  List<List<int>> get _sirenaWarningAreas {
    if (!_usesSiquijorSirenaBossRound || _sirenaHoldTransitionActive ||
        _sirenaIntroductionActive) {
      return const <List<int>>[];
    }
    final boss = _pveState.book1Bosses[
      SuroyBook1SiquijorSirenaProgression.runtimeId
    ];
    if (boss == null || !boss.isActive) return const <List<int>>[];
    return _book1BossSkillState.sirenaEncounterByBoss[
          SuroyBook1SiquijorSirenaProgression.runtimeId
        ]?.pattern.areas ??
        const <List<int>>[];
  }

  int get _sirenaIntroductionAllyHex {
    for (final being in _playerParty.activeBeings) {
      if (being.kind == SuroyPlayerBeingKind.aswang) return being.hex;
    }
    return _playerParty.firstActive?.hex ??
        _bookState.forMap(widget.mapId).currentHex ??
        _definition.startHex;
  }

  int? get _sirenaIntroductionFocusHex {
    if (!_sirenaIntroductionActive) return null;
    if (_sirenaIntroductionRevealPlaying ||
        _sirenaIntroductionRevealComplete ||
        _sirenaIntroductionFloodPlaying ||
        _sirenaIntroductionProgress.line.isOdd) {
      return _sirenaIntroductionBoss?.hex;
    }
    return _sirenaIntroductionAllyHex;
  }

  bool _showBook1BossOnCourt(
    SuroyBook1BossCombatant boss,
    Set<int> visible,
  ) {
    if (boss.boss == SuroyBook1EndgameBoss.sirena &&
        (_sirenaHoldTransitionActive || _sirenaIntroductionActive)) {
      return _sirenaIntroductionRevealPlaying ||
          _sirenaIntroductionRevealComplete ||
          _sirenaIntroductionFloodPlaying;
    }
    return _bakhoCryHexByBoss.containsKey(boss.runtimeId)
        ? visible.contains(_bakhoCryHexByBoss[boss.runtimeId]!)
        : visible.contains(boss.hex);
  }

  bool get _sirenaIntroductionFlashFloodEnabled {
    final encounter = _book1BossSkillState.sirenaEncounterByBoss[
      SuroyBook1SiquijorSirenaProgression.runtimeId
    ];
    return (encounter?.pattern.difficulty ?? widget.encounterDifficulty) ==
        SuroyEncounterDifficulty.hard;
  }

  void _openSirenaIntroduction() {
    if (!mounted || !_sirenaIntroductionBlocksCombat ||
        _sirenaHoldTransitionActive || _sirenaIntroductionActive) return;
    setState(_activateSirenaIntroduction);
  }

  void _activateSirenaIntroduction() {
    _sirenaIntroductionActive = true;
    _sirenaIntroductionRevealPlaying = false;
    _sirenaIntroductionRevealComplete = false;
    _sirenaIntroductionFloodPlaying = false;
    _sirenaIntroductionError = null;
  }

  Future<void> _playSirenaHoldCompletionTransition() async {
    if (!mounted || !_sirenaHoldTransitionActive) return;

    Future<bool> advanceAfter(
      Duration delay,
      SuroySirenaHoldTransitionStage stage,
    ) async {
      await Future<void>.delayed(delay);
      if (!mounted || !_sirenaHoldTransitionActive) return false;
      setState(() => _sirenaHoldTransitionStage = stage);
      return true;
    }

    if (!await advanceAfter(
      SuroySirenaHoldTransitionTiming.settle,
      SuroySirenaHoldTransitionStage.completion,
    )) return;
    if (!await advanceAfter(
      SuroySirenaHoldTransitionTiming.completion,
      SuroySirenaHoldTransitionStage.letterbox,
    )) return;
    if (!await advanceAfter(
      SuroySirenaHoldTransitionTiming.letterbox,
      SuroySirenaHoldTransitionStage.quiet,
    )) return;
    await Future<void>.delayed(SuroySirenaHoldTransitionTiming.quiet);
    if (!mounted || !_sirenaHoldTransitionActive) return;
    setState(() {
      _sirenaHoldTransitionActive = false;
      _sirenaHoldTransitionStage =
          SuroySirenaHoldTransitionStage.settling;
      _activateSirenaIntroduction();
    });
  }

  Future<void> _advanceSirenaIntroduction() async {
    if (!mounted || !_sirenaIntroductionActive ||
        _sirenaIntroductionSaving ||
        _sirenaIntroductionRevealPlaying ||
        _sirenaIntroductionFloodPlaying ||
        _campaign == null) return;
    setState(() {
      _sirenaIntroductionSaving = true;
      _sirenaIntroductionError = null;
    });
    try {
      final current = SuroySirenaIntroductionProgress.read(_campaign!);
      final next = current.advance();
      if (next.acknowledged) {
        final boss = _sirenaIntroductionBoss;
        if (boss != null && boss.isActive) {
          setState(() {
            _sirenaIntroductionRevealPlaying = true;
            _sirenaIntroductionRevealComplete = false;
            _sirenaIntroductionRevealSerial++;
          });
          final reducedMotion =
              MediaQuery.maybeOf(context)?.disableAnimations ?? false;
          await Future<void>.delayed(
            Duration(milliseconds: reducedMotion ? 180 : 1400),
          );
          if (!mounted) return;
          setState(() {
            _sirenaIntroductionRevealPlaying = false;
            _sirenaIntroductionRevealComplete = true;
          });
          if (_sirenaIntroductionFlashFloodEnabled) {
            setState(() {
              _sirenaIntroductionFloodPlaying = true;
              _sirenaIntroductionFloodSerial++;
              _gabaAttackIdById[boss.runtimeId] = 'sirena_water_lash';
              _gabaAttackPulseById[boss.runtimeId] =
                  (_gabaAttackPulseById[boss.runtimeId] ?? 0) + 1;
            });
            await Future<void>.delayed(
              Duration(milliseconds: reducedMotion ? 180 : 1380),
            );
            if (!mounted) return;
            setState(() => _sirenaIntroductionFloodPlaying = false);
          }
        }
      }
      final campaign = next.stamp(_campaign!);
      if (!widget.isEphemeralQa) {
        await widget.campaignRepository.saveCampaign(campaign);
      }
      if (!mounted) {
        throw StateError('Court closed during Sirena introduction save.');
      }
      setState(() {
        _campaign = campaign;
        _sirenaIntroductionSaving = false;
        _sirenaIntroductionRevealPlaying = false;
        _sirenaIntroductionRevealComplete = false;
        _sirenaIntroductionFloodPlaying = false;
        _sirenaIntroductionActive = !next.acknowledged;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _sirenaIntroductionSaving = false;
        _sirenaIntroductionRevealPlaying = false;
        _sirenaIntroductionRevealComplete = false;
        _sirenaIntroductionFloodPlaying = false;
        _sirenaIntroductionError =
            'The dialogue could not be saved. Tap again to retry.';
      });
    }
  }

  bool get _canEnterSiquijorSirena =>
      _campaign != null &&
      !_siquijorBossTransitionInProgress &&
      const SuroyBook1SiquijorSirenaProgression().canEnter(
        allowCasualties: widget.freeBattle != null,
        phase: _siquijorPhaseForProgression,
        objective: _objectiveState,
        pressure: _pressureState,
        pve: _pveState,
        party: _playerParty,
        accessibleHexes: _currentAccessibleHexes.toSet(),
      );

  Future<bool> _tryEnterSiquijorSirena() async {
    if (_storyDefeated) return true;
    if (!mounted || !_canEnterSiquijorSirena) return true;
    final previousCampaign = _campaign!;
    final previousPve = _pveState;
    final previousBossSkills = _book1BossSkillState;
    final previousDefinition = _resolvedObjectiveDefinition;
    final completedCampaign = previousCampaign.copyWith(storyFlags: <String>{
      ...previousCampaign.storyFlags,
      SuroyBook1EndgameSiquijorProfile.completeFlag,
    });
    final nextCampaign = const SuroyBook1EndgameResumeProjection()
        .projectCampaignForResume(
      const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
        campaign: completedCampaign,
        phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    )!;
    final entry = const SuroyBook1SiquijorSirenaProgression().enter(
      pve: previousPve,
      bossSkills: previousBossSkills,
      party: _playerParty,
      accessibleHexes: _currentAccessibleHexes.toSet(),
      difficulty: widget.encounterDifficulty,
    );
    if (identical(entry.pve, previousPve) ||
        !entry.bossSkills.sirenaEncounterByBoss.containsKey(
          SuroyBook1SiquijorSirenaProgression.runtimeId,
        )) {
      _blocked('Sirena needs the Water hex clear before the encounter can begin.');
      return true;
    }
    setState(() {
      _siquijorBossTransitionInProgress = true;
      _sirenaHoldTransitionActive = true;
      _sirenaHoldTransitionStage =
          SuroySirenaHoldTransitionStage.settling;
      _campaign = nextCampaign;
      _pveState = entry.pve;
      _book1BossSkillState = entry.bossSkills;
      _resolvedObjectiveDefinition = null;
    });
    try {
      if (!widget.isEphemeralQa) {
        final saved = await _captureCanonicalDavaoRuntime(
          phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
          consumedOneShotIds: _consumedCanonicalOneShotIds,
        );
        if (!saved) throw StateError('Sirena encounter could not be saved.');
        await widget.campaignRepository.saveCampaign(nextCampaign);
      }
      if (!mounted) return true;
      if (widget.freeBattle != null) {
        setState(() => _sirenaHoldTransitionActive = false);
      } else {
        await _playSirenaHoldCompletionTransition();
      }
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _pveState = previousPve;
          _book1BossSkillState = previousBossSkills;
          _resolvedObjectiveDefinition = previousDefinition;
          _sirenaHoldTransitionActive = false;
          _sirenaHoldTransitionStage =
              SuroySirenaHoldTransitionStage.settling;
          _persistenceWarning =
              'The Sirena encounter could not be saved. Try Pass again.';
        });
        _blocked('The Sirena encounter could not be saved. Try Pass again.');
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _siquijorBossTransitionInProgress = false);
      }
    }
  }
  // M77.36K.10.59 consumes the persisted warning areas in the Court scene
  // layer; this transition remains the sole owner of encounter creation.

  // M77.36K.10.60: reached Sirena defeat -> resumable post-boss checkpoint.
  bool _sirenaDefeatPending = false;
  bool _sirenaDefeatTransitionInProgress = false;

  bool get _isSiquijorSirenaDefeated =>
      widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated;

  bool get _canCompleteSiquijorSirenaDefeat {
    if (!_usesSiquijorSirenaBossRound ||
        _campaign == null ||
        _sirenaDefeatTransitionInProgress) {
      return false;
    }
    return const SuroyBook1SiquijorSirenaDefeatFactory().canComplete(
      _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    );
  }

  void _applySiquijorSirenaDefeat(
    SuroyBook1SiquijorSirenaDefeat checkpoint,
  ) {
    final runtime = checkpoint.runtime;
    _campaign = checkpoint.campaign;
    _objectiveState = null;
    _resolvedObjectiveDefinition = null;
    _pressureState = runtime.pressure!;
    _pveState = runtime.pveRuntime!;
    _combatTurn = runtime.combatTurn!;
    _pveStatusState = runtime.pveStatus!;
    _book1BossSkillState = runtime.book1BossSkill!;
    _aswangSkillState = runtime.aswangSkill!;
    _tikbalangSkillState = runtime.tikbalangSkill!;
    _kapreSkillState = runtime.kapreSkill!;
    _manananggalSkillState = runtime.playerManananggalSkill!;
    _sirenaSkillState = runtime.sirenaSkill!;
    _duwendeSkillState = runtime.duwendeSkill!;
    _endgameActionsRemaining = runtime.endgameActionsRemaining!;
    _consumedCanonicalOneShotIds =
        Set<String>.unmodifiable(runtime.consumedOneShotIds);
    _selectedGabaEnemyId = null;
    _beingMoveMode = false;
    _flashFloodTargetMode = false;
    _punsoTargetMode = false;
    _usokTargetMode = false;
    _ikotIkotTargetMode = false;
  }

  Future<bool> _tryCompleteSiquijorSirenaDefeat() async {
    if (widget.freeBattle != null) return true;
    if (_storyDefeated) return true;
    if (!mounted || !_canCompleteSiquijorSirenaDefeat) return true;
    if (_book1BossDeathSnapshots.isNotEmpty ||
        _canonicalDavaoPendingCommits > 0 ||
        _canonicalDavaoAttackCommitInProgress) {
      setState(() => _sirenaDefeatPending = true);
      return true;
    }

    final previousCampaign = _campaign!;
    final previousObjective = _objectiveState;
    final previousDefinition = _resolvedObjectiveDefinition;
    final previousPve = _pveState;
    final previousStatuses = _pveStatusState;
    final previousBossSkills = _book1BossSkillState;
    final checkpoint =
        const SuroyBook1SiquijorSirenaDefeatFactory().prepare(
      campaign: previousCampaign,
      party: _playerParty,
      reached: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
      ),
    );

    setState(() {
      _sirenaDefeatPending = false;
      _sirenaDefeatTransitionInProgress = true;
      _applySiquijorSirenaDefeat(checkpoint);
    });
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1SiquijorSirenaDefeatService(
          partyRepository: widget.partyRepository,
          campaignRepository: widget.campaignRepository,
        ).commit(checkpoint);
      }
      if (!mounted) return true;
      setState(() => _persistenceWarning = null);
      await _tryEnterKapreDefeatCinematic();
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _objectiveState = previousObjective;
          _resolvedObjectiveDefinition = previousDefinition;
          _pveState = previousPve;
          _pveStatusState = previousStatuses;
          _book1BossSkillState = previousBossSkills;
          _sirenaDefeatPending = true;
          _persistenceWarning =
              'The post-Sirena checkpoint could not be saved. Try Pass again.';
        });
        _blocked(
          'The post-Sirena checkpoint could not be saved. Try Pass again.',
        );
      }
      return false;
    } finally {
      if (mounted) {
        setState(() => _sirenaDefeatTransitionInProgress = false);
      }
    }
  }

  void _openPendingSirenaDefeat() {
    if (!mounted || !_sirenaDefeatPending ||
        _book1BossDeathSnapshots.isNotEmpty ||
        _canonicalDavaoPendingCommits > 0 ||
        _canonicalDavaoAttackCommitInProgress) {
      return;
    }
    _tryCompleteSiquijorSirenaDefeat();
  }

  void _announceSirenaDefeated() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isSiquijorSirenaDefeated) return;
      _blocked(
        const SuroyBook1EndgameNanaiCues().messageFor(
          SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
        ),
      );
    });
    WidgetsBinding.instance.scheduleFrame();
  }
  // M77.36K.10.60 END.

  // M77.36K.10.61: resumable Court-native Kapre defeat one-shot.
  bool _kapreDefeatEntryInProgress = false;
  bool _kapreDefeatCinematicActive = false;
  bool _kapreDefeatSaving = false;
  bool _kapreDefeatPlaying = false;
  bool _kapreDefeatWaterBlastPlaying = false;
  int _kapreDefeatSerial = 0;
  int _kapreDefeatPanRequest = 1000000;
  int _kapreDefeatPanRestoreRequest = 0;
  Completer<void>? _kapreDefeatPanCompleter;
  String? _kapreDefeatError;

  bool get _isKapreDefeatCinematic =>
      widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch17KapreDefeatCinematic;

  SuroyKapreDefeatProgress get _kapreDefeatProgress {
    final campaign = _campaign;
    if (campaign == null) return const SuroyKapreDefeatProgress();
    try {
      return SuroyKapreDefeatProgress.read(campaign);
    } on FormatException {
      return const SuroyKapreDefeatProgress();
    }
  }

  SuroyPlayerBeing? get _kapreDefeatBeing {
    for (final being in _playerParty.beings.values) {
      if (being.kind == SuroyPlayerBeingKind.kapre) return being;
    }
    return null;
  }

  int _kapreDefeatBeingHex(SuroyPlayerBeingKind kind) {
    for (final being in _playerParty.activeBeings) {
      if (being.kind == kind) return being.hex;
    }
    return _playerParty.firstActive?.hex ??
        _bookState.forMap(widget.mapId).currentHex ??
        _definition.startHex;
  }

  int get _kapreDefeatAswangHex =>
      _kapreDefeatBeingHex(SuroyPlayerBeingKind.aswang);

  int get _kapreDefeatTikbalangHex =>
      _kapreDefeatBeingHex(SuroyPlayerBeingKind.tikbalang);

  int get _kapreDefeatDuwendeHex =>
      _kapreDefeatBeingHex(SuroyPlayerBeingKind.duwende);

  int? get _kapreDefeatFocusHex {
    if (!_kapreDefeatCinematicActive || _kapreDefeatPlaying) return null;
    final progress = _kapreDefeatProgress;
    if (!progress.showingDialogue) return _kapreDefeatBeing?.hex;
    return switch (progress.line) {
      2 => _kapreDefeatAswangHex,
      3 => _kapreDefeatTikbalangHex,
      4 => _kapreDefeatDuwendeHex,
      _ => _kapreDefeatBeing?.hex,
    };
  }

  bool get _canEnterKapreDefeatCinematic =>
      _campaign != null &&
      _isSiquijorSirenaDefeated &&
      !_kapreDefeatEntryInProgress &&
      const SuroyBook1KapreDefeatCinematicFactory().canEnter(
        party: _playerParty,
        reached: _currentCanonicalRuntime(
          phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
        ),
      );

  void _applyKapreDefeatCinematic(
    SuroyBook1KapreDefeatCinematic scene,
  ) {
    final runtime = scene.runtime;
    _campaign = scene.campaign;
    _playerParty = scene.party;
    _objectiveState = null;
    _resolvedObjectiveDefinition = null;
    _pressureState = runtime.pressure!;
    _pveState = runtime.pveRuntime!;
    _combatTurn = runtime.combatTurn!;
    _pveStatusState = runtime.pveStatus!;
    _book1BossSkillState = runtime.book1BossSkill!;
    _aswangSkillState = runtime.aswangSkill!;
    _tikbalangSkillState = runtime.tikbalangSkill!;
    _kapreSkillState = runtime.kapreSkill!;
    _manananggalSkillState = runtime.playerManananggalSkill!;
    _sirenaSkillState = runtime.sirenaSkill!;
    _duwendeSkillState = runtime.duwendeSkill!;
    _endgameActionsRemaining = runtime.endgameActionsRemaining!;
    _consumedCanonicalOneShotIds =
        Set<String>.unmodifiable(runtime.consumedOneShotIds);
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _selectedGabaEnemyId = null;
    _beingMoveMode = false;
    _flashFloodTargetMode = false;
    _punsoTargetMode = false;
    _usokTargetMode = false;
    _ikotIkotTargetMode = false;
  }

  Future<bool> _tryEnterKapreDefeatCinematic() async {
    if (!mounted || !_canEnterKapreDefeatCinematic) return true;
    final previousCampaign = _campaign!;
    final scene = const SuroyBook1KapreDefeatCinematicFactory().prepare(
      campaign: previousCampaign,
      party: _playerParty,
      reached: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
      ),
    );
    setState(() {
      _kapreDefeatEntryInProgress = true;
      _kapreDefeatError = null;
    });
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1KapreDefeatCinematicService(
          partyRepository: widget.partyRepository,
          campaignRepository: widget.campaignRepository,
        ).commitEntry(scene);
      }
      if (!mounted) return true;
      setState(() {
        _applyKapreDefeatCinematic(scene);
        _kapreDefeatEntryInProgress = false;
        _kapreDefeatCinematicActive = true;
        _persistenceWarning = null;
      });
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _kapreDefeatEntryInProgress = false;
          _persistenceWarning =
              'The Kapre defeat scene could not be saved. Tap Pass to retry.';
        });
        _announceSirenaDefeated();
      }
      return false;
    }
  }

  void _openKapreDefeatCinematic() {
    if (!mounted || !_isKapreDefeatCinematic ||
        _kapreDefeatCinematicActive) {
      return;
    }
    final progress = _kapreDefeatProgress;
    if (progress.complete) return;
    setState(() {
      _kapreDefeatCinematicActive = true;
      _kapreDefeatSaving = false;
      _kapreDefeatPlaying = false;
      _kapreDefeatWaterBlastPlaying = false;
      _kapreDefeatError = null;
    });
    if (progress.ambushArmed) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _playKapreWaterBlastAmbush();
      });
      WidgetsBinding.instance.scheduleFrame();
    }
  }

  Future<void> _advanceKapreDefeatCinematic() async {
    if (!mounted || !_kapreDefeatCinematicActive ||
        _kapreDefeatSaving || _kapreDefeatPlaying || _campaign == null) {
      return;
    }
    final current = _kapreDefeatProgress;
    if (current.complete) return;
    if (current.ambushArmed) {
      await _playKapreWaterBlastAmbush();
      return;
    }
    final next = current.advance();
    setState(() {
      _kapreDefeatSaving = true;
      _kapreDefeatError = null;
    });
    try {
      final campaign = next.stamp(_campaign!);
      if (!widget.isEphemeralQa) {
        await SuroyBook1KapreDefeatCinematicService(
          partyRepository: widget.partyRepository,
          campaignRepository: widget.campaignRepository,
        ).saveProgress(campaign);
      }
      if (!mounted) return;
      setState(() {
        _campaign = campaign;
        _kapreDefeatSaving = false;
      });
      if (next.ambushArmed) await _playKapreWaterBlastAmbush();
    } on Object {
      if (!mounted) return;
      setState(() {
        _kapreDefeatSaving = false;
        _kapreDefeatPlaying = false;
        _kapreDefeatError =
            'The scene could not be saved. Tap again to retry.';
      });
    }
  }

  void _finishKapreWaterBlastPan() {
    final completer = _kapreDefeatPanCompleter;
    if (completer != null && !completer.isCompleted) completer.complete();
  }

  Future<void> _playKapreWaterBlastAmbush() async {
    if (!mounted || !_kapreDefeatCinematicActive ||
        _kapreDefeatSaving || _kapreDefeatPlaying ||
        !_kapreDefeatProgress.ambushArmed || _campaign == null) return;
    final reducedMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    setState(() {
      _kapreDefeatSaving = true;
      _kapreDefeatError = null;
    });
    await Future<void>.delayed(
      Duration(milliseconds: reducedMotion ? 220 : 800),
    );
    if (!mounted || !_kapreDefeatProgress.ambushArmed) return;

    final panCompleter = Completer<void>();
    _kapreDefeatPanCompleter = panCompleter;
    setState(() {
      _kapreDefeatSaving = false;
      _kapreDefeatPlaying = true;
      _kapreDefeatWaterBlastPlaying = false;
      _kapreDefeatSerial++;
      _kapreDefeatPanRequest++;
    });
    await Future.any<void>(<Future<void>>[
      panCompleter.future,
      Future<void>.delayed(
        Duration(milliseconds: reducedMotion ? 100 : 1900),
      ),
    ]);
    if (!mounted || !_kapreDefeatProgress.ambushArmed) return;
    setState(() {
      _kapreDefeatWaterBlastPlaying = true;
      _kapreDefeatPanRestoreRequest = _kapreDefeatPanRequest;
    });
    await Future<void>.delayed(
      SuroyKapreImpactPresentation.blastDurationFor(reducedMotion),
    );
    if (!mounted || !_kapreDefeatProgress.ambushArmed) return;

    final previousParty = _playerParty;
    final previousRuntime = _currentCanonicalRuntime(
      phase: SuroyBook1EndgamePhase.ch17KapreDefeatCinematic,
    );
    final completed =
        const SuroyBook1KapreDefeatCinematicFactory().complete(
      campaign: _campaign!,
      party: previousParty,
      reached: previousRuntime,
    );
    try {
      setState(() => _kapreDefeatSaving = true);
      if (!widget.isEphemeralQa) {
        await SuroyBook1KapreDefeatCinematicService(
          partyRepository: widget.partyRepository,
          campaignRepository: widget.campaignRepository,
        ).commitCompletion(
          completed,
          previousParty: previousParty,
          previousRuntime: previousRuntime,
        );
      }
      if (!mounted) return;
      setState(() {
        _applyKapreDefeatCinematic(completed);
        _kapreDefeatSaving = false;
        _kapreDefeatWaterBlastPlaying = false;
      });
      await Future<void>.delayed(
        SuroyKapreImpactPresentation.aftermathDurationFor(reducedMotion),
      );
      if (!mounted) return;
      setState(() {
        _kapreDefeatPlaying = false;
        _kapreDefeatCinematicActive = false;
      });
      await _tryEnterTrioLastStand();
    } on Object {
      if (!mounted) return;
      setState(() {
        _kapreDefeatSaving = false;
        _kapreDefeatPlaying = false;
        _kapreDefeatWaterBlastPlaying = false;
        _kapreDefeatError =
            'The water-blast impact could not be saved. Tap again to retry.';
      });
    } finally {
      if (identical(_kapreDefeatPanCompleter, panCompleter)) {
        _kapreDefeatPanCompleter = null;
      }
    }
  }
  // M77.36K.10.61 END: Chapter 18 remains deferred.

  // M77.36K.10.62: playable Chapter 18 trio Last Stand.
  bool _trioLastStandEntryInProgress = false;
  bool _trioLastStandResponseInProgress = false;

  bool get _isTrioLastStand =>
      widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand;

  SuroyTrioLastStandProgress get _trioLastStandProgress {
    final campaign = _campaign;
    if (campaign == null) return const SuroyTrioLastStandProgress();
    try {
      return SuroyTrioLastStandProgress.read(campaign);
    } on FormatException {
      return const SuroyTrioLastStandProgress();
    }
  }

  SuroyTrioLastStandEnduranceProgress get _trioLastStandEndurance {
    final campaign = _campaign;
    if (campaign == null) {
      return SuroyTrioLastStandEnduranceProgress.initial;
    }
    try {
      return SuroyTrioLastStandEnduranceProgress.read(campaign);
    } on FormatException {
      return SuroyTrioLastStandEnduranceProgress.initial;
    }
  }

  bool get _trioLastStandComplete =>
      _isTrioLastStand && _trioLastStandProgress.complete;

  bool get _canEnterTrioLastStand =>
      _campaign != null &&
      !_trioLastStandEntryInProgress &&
      const SuroyBook1TrioLastStandFactory().canEnter(
        campaign: _campaign!,
        party: _playerParty,
        reached: _currentCanonicalRuntime(
          phase: SuroyBook1EndgamePhase.ch17KapreDefeatCinematic,
        ),
      );

  void _applyTrioLastStand(SuroyBook1TrioLastStand lastStand) {
    final runtime = lastStand.runtime;
    _campaign = lastStand.campaign;
    _playerParty = lastStand.party;
    _objectiveState = null;
    _resolvedObjectiveDefinition = null;
    _pressureState = runtime.pressure!;
    _pveState = runtime.pveRuntime!;
    _combatTurn = runtime.combatTurn!;
    _pveStatusState = runtime.pveStatus!;
    _book1BossSkillState = runtime.book1BossSkill!;
    _aswangSkillState = runtime.aswangSkill!;
    _tikbalangSkillState = runtime.tikbalangSkill!;
    _kapreSkillState = runtime.kapreSkill!;
    _manananggalSkillState = runtime.playerManananggalSkill!;
    _sirenaSkillState = runtime.sirenaSkill!;
    _duwendeSkillState = runtime.duwendeSkill!;
    _endgameActionsRemaining = runtime.endgameActionsRemaining!;
    _consumedCanonicalOneShotIds =
        Set<String>.unmodifiable(runtime.consumedOneShotIds);
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _selectedGabaEnemyId = _pveState.activeEnemies.isEmpty
        ? null
        : _pveState.activeEnemies.first.runtimeId;
    _beingMoveMode = false;
    _flashFloodTargetMode = false;
    _punsoTargetMode = false;
    _usokTargetMode = false;
    _ikotIkotTargetMode = false;
  }

  Future<bool> _tryEnterTrioLastStand() async {
    if (!mounted || !_canEnterTrioLastStand) return true;
    final previousCampaign = _campaign!;
    final lastStand = const SuroyBook1TrioLastStandFactory().prepare(
      campaign: previousCampaign,
      party: _playerParty,
      reached: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch17KapreDefeatCinematic,
      ),
      seed: widget.objectiveSeed,
    );
    setState(() => _trioLastStandEntryInProgress = true);
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1TrioLastStandService(
          partyRepository: widget.partyRepository,
          campaignRepository: widget.campaignRepository,
        ).commitEntry(lastStand);
      }
      if (!mounted) return true;
      setState(() {
        _applyTrioLastStand(lastStand);
        _trioLastStandEntryInProgress = false;
        _persistenceWarning = null;
      });
      _announceTrioLastStand();
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _trioLastStandEntryInProgress = false;
          _persistenceWarning =
              'The trio Last Stand could not be saved. Tap Pass to retry.';
        });
        _blocked('The trio Last Stand could not be saved. Tap Pass to retry.');
      }
      return false;
    }
  }

  // M77.36K.10.62 END: baseline entry and Court owners.
  // M77.36K.10.64: two pressure beats per response and three Nanai hints.
  Future<void> _completeTrioLastStandResponse() async {
    if (_storyDefeated) return;
    if (!mounted || !_isTrioLastStand || _trioLastStandComplete ||
        _trioLastStandResponseInProgress || _automaticSiegeRoundInProgress ||
        _campaign == null) return;
    final previousCampaign = _campaign!;
    final previousParty = _playerParty;
    final previousRuntime = _currentCanonicalRuntime(
      phase: SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
    );
    setState(() {
      _trioLastStandResponseInProgress = true;
      _automaticSiegeRoundInProgress = true;
    });
    try {
      if (!await _ensureStoryRetryCheckpoint() || !mounted) return;
      final beforeEndurance =
          SuroyTrioLastStandEnduranceProgress.read(previousCampaign);
      final enemiesWereActive = _pveState.activeEnemies.isNotEmpty;
      if (enemiesWereActive) _runGabaTurn();

      final partyWasOverwhelmed = _playerParty.activeBeings.isEmpty;
      final pressureCanAdvance =
          !_storyDefeated && (!enemiesWereActive || partyWasOverwhelmed);
      final advanced = pressureCanAdvance
          ? const SuroyBook1TrioLastStandFactory().completePressureBeat(
              campaign: previousCampaign,
              party: _playerParty,
              reached: _currentCanonicalRuntime(
                phase: SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
              ),
              seed: widget.objectiveSeed,
            )
          : SuroyBook1TrioLastStand(
              campaign: previousCampaign,
              party: _playerParty,
              runtime: _currentCanonicalRuntime(
                phase: SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
              ),
            );
      if (!widget.isEphemeralQa) {
        final service = SuroyBook1TrioLastStandService(
          partyRepository: widget.partyRepository,
          campaignRepository: widget.campaignRepository,
        );
        if (pressureCanAdvance) {
          await service.commitPressureBeat(
            advanced,
            previousParty: previousParty,
            previousRuntime: previousRuntime,
          );
        } else {
          await service.commitCombatRound(
            advanced,
            previousParty: previousParty,
            previousRuntime: previousRuntime,
          );
        }
      }
      if (!mounted) return;
      setState(() {
        _applyTrioLastStand(advanced);
        _trioLastStandResponseInProgress = false;
        _persistenceWarning = null;
      });
      if (_storyDefeated) return;
      if (_trioLastStandComplete) {
        _blocked(
          'LAST STAND COMPLETE — Hold together. '
          'Nanai is tearing the fog away.',
        );
        final reduceMotion =
            MediaQuery.maybeOf(context)?.disableAnimations ?? false;
        await Future<void>.delayed(
          Duration(milliseconds: reduceMotion ? 350 : 1200),
        );
        if (mounted) await _tryEnterAlitaptapBattlefieldReveal();
      } else if (pressureCanAdvance) {
        final afterEndurance = _trioLastStandEndurance;
        if (afterEndurance.activeResponse >
            beforeEndurance.activeResponse) {
          _announceTrioLastStand(
            response: afterEndurance.activeResponse,
          );
        } else {
          _blocked(
            'LAST STAND — RESPONSE '
            '${afterEndurance.activeResponse}/'
            '${SuroyTrioLastStandProgress.requiredResponses} · PRESSURE '
            '${afterEndurance.activePressureBeat}/'
            '${SuroyTrioLastStandEnduranceProgress.requiredPressureBeatsPerResponse}',
          );
        }
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _campaign = previousCampaign;
        _applyTrioLastStand(
          SuroyBook1TrioLastStand(
            campaign: previousCampaign,
            party: previousParty,
            runtime: previousRuntime,
          ),
        );
        _trioLastStandResponseInProgress = false;
        _persistenceWarning =
            'The Last Stand response could not be saved. Tap Pass to retry.';
      });
      _blocked('The Last Stand response could not be saved. Tap Pass to retry.');
    } finally {
      if (mounted) {
        setState(() {
          _automaticSiegeRoundInProgress = false;
          _trioLastStandResponseInProgress = false;
        });
      } else {
        _trioLastStandResponseInProgress = false;
        _automaticSiegeRoundInProgress = false;
      }
    }
  }

  void _announceTrioLastStand({int? response}) {
    if (!_isTrioLastStand || _trioLastStandComplete) return;
    final boundary =
        response ?? _trioLastStandEndurance.activeResponse;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_isTrioLastStand || _trioLastStandComplete) return;
      _blocked(SuroyTrioLastStandNanaiHints.forResponse(boundary));
    });
    WidgetsBinding.instance.scheduleFrame();
  }
  // M77.36K.10.64 END: reveal, Coin, panels and Tribute remain deferred.

  // M77.36K.10.68: Nanai Alitaptap battlefield reveal.
  bool _alitaptapEntryInProgress = false;
  bool _alitaptapCinematicActive = false;
  bool _alitaptapSaving = false;
  bool _alitaptapArmyVisible = false;
  int _alitaptapSerial = 0;
  String? _alitaptapError;

  bool get _isLegacyCoinShineFogClear =>
      widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic;

  bool get _isAlitaptapBattlefieldReveal =>
      widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal;

  bool get _isKaptanTributePhase =>
      widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor &&
      _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch19KaptanTributeCinematic;

  bool get _alitaptapComplete =>
      _isAlitaptapBattlefieldReveal &&
      _consumedCanonicalOneShotIds.contains(
        SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
      );

  bool get _showRevealedGabaBattlefield =>
      _alitaptapArmyVisible || _alitaptapComplete ||
      (_isKaptanTributePhase && !_canonicalBiringanRestoreUnavailable &&
          (widget.isEphemeralQa || _consumedCanonicalOneShotIds.contains(
            SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
          )));

  bool get _canEnterAlitaptapBattlefieldReveal {
    final campaign = _campaign;
    if (campaign == null || _alitaptapEntryInProgress) return false;
    final phase = const SuroyBook1EndgamePhaseCatalog()
        .phaseForCampaign(campaign);
    if (phase != SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand &&
        phase != SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic) {
      return false;
    }
    return const SuroyBook1AlitaptapBattlefieldRevealFactory().canEnter(
      campaign: campaign,
      party: _playerParty,
      reached: _currentCanonicalRuntime(phase: phase!),
    );
  }

  void _applyAlitaptapBattlefieldReveal(
    SuroyBook1AlitaptapBattlefieldReveal reveal,
  ) {
    final runtime = reveal.runtime;
    _campaign = reveal.campaign;
    _playerParty = reveal.party;
    _bookState = reveal.exploration;
    _objectiveState = null;
    _resolvedObjectiveDefinition = null;
    _pressureState = runtime.pressure!;
    _pveState = runtime.pveRuntime!;
    _combatTurn = runtime.combatTurn!;
    _pveStatusState = runtime.pveStatus!;
    _book1BossSkillState = runtime.book1BossSkill!;
    _aswangSkillState = runtime.aswangSkill!;
    _tikbalangSkillState = runtime.tikbalangSkill!;
    _kapreSkillState = runtime.kapreSkill!;
    _manananggalSkillState = runtime.playerManananggalSkill!;
    _sirenaSkillState = runtime.sirenaSkill!;
    _duwendeSkillState = runtime.duwendeSkill!;
    _endgameActionsRemaining = runtime.endgameActionsRemaining!;
    _consumedCanonicalOneShotIds =
        Set<String>.unmodifiable(runtime.consumedOneShotIds);
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _selectedGabaEnemyId = null;
    _beingMoveMode = false;
    _flashFloodTargetMode = false;
    _punsoTargetMode = false;
    _usokTargetMode = false;
    _ikotIkotTargetMode = false;
  }

  Future<bool> _tryEnterAlitaptapBattlefieldReveal() async {
    if (_storyDefeated) return true;
    if (!mounted || !_canEnterAlitaptapBattlefieldReveal) return true;
    final previousCampaign = _campaign!;
    final previousPhase = const SuroyBook1EndgamePhaseCatalog()
        .phaseForCampaign(previousCampaign)!;
    final reveal =
        const SuroyBook1AlitaptapBattlefieldRevealFactory().prepare(
      campaign: previousCampaign,
      party: _playerParty,
      reached: _currentCanonicalRuntime(
        phase: previousPhase,
      ),
      exploration: _bookState,
    );
    setState(() => _alitaptapEntryInProgress = true);
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1AlitaptapBattlefieldRevealService(
          partyRepository: widget.partyRepository,
          explorationRepository: widget.repository,
          campaignRepository: widget.campaignRepository,
        ).commitEntry(reveal);
      }
      if (!mounted) return true;
      setState(() {
        _applyAlitaptapBattlefieldReveal(reveal);
        _alitaptapEntryInProgress = false;
        _persistenceWarning = null;
      });
      _openAlitaptapBattlefieldReveal();
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          _campaign = previousCampaign;
          _alitaptapEntryInProgress = false;
          _persistenceWarning =
              'Nanai’s Alitaptap reveal could not be saved. Tap Pass to retry.';
        });
        _blocked(
          'Nanai’s Alitaptap reveal could not be saved. Tap Pass to retry.',
        );
      }
      return false;
    }
  }

  void _openAlitaptapBattlefieldReveal() {
    if (!mounted || !_isAlitaptapBattlefieldReveal || _alitaptapComplete ||
        _alitaptapCinematicActive || _canonicalBiringanRestoreUnavailable) {
      return;
    }
    setState(() {
      _alitaptapCinematicActive = true;
      _alitaptapSaving = false;
      _alitaptapArmyVisible = false;
      _alitaptapError = null;
      _alitaptapSerial++;
    });
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _playAlitaptapBattlefieldReveal();
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<void> _playAlitaptapBattlefieldReveal() async {
    if (!mounted || !_alitaptapCinematicActive || _alitaptapSaving ||
        _alitaptapComplete || _campaign == null) {
      return;
    }
    setState(() {
      _alitaptapSaving = true;
      _alitaptapArmyVisible = false;
      _alitaptapError = null;
      _alitaptapSerial++;
    });
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    await Future<void>.delayed(
      SuroyNanaiAlitaptapRevealTiming.armyReveal(reduceMotion),
    );
    if (!mounted || !_alitaptapCinematicActive || _alitaptapComplete) return;
    setState(() => _alitaptapArmyVisible = true);
    final remaining = SuroyNanaiAlitaptapRevealTiming.total(reduceMotion) -
        SuroyNanaiAlitaptapRevealTiming.armyReveal(reduceMotion);
    await Future<void>.delayed(remaining);
    if (!mounted || !_alitaptapCinematicActive || _alitaptapComplete) return;

    final previousParty = _playerParty;
    final previousRuntime = _currentCanonicalRuntime(
      phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
    );
    final previousExploration = _bookState;
    final completed =
        const SuroyBook1AlitaptapBattlefieldRevealFactory().complete(
      campaign: _campaign!,
      party: previousParty,
      reached: previousRuntime,
      exploration: previousExploration,
    );
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1AlitaptapBattlefieldRevealService(
          partyRepository: widget.partyRepository,
          explorationRepository: widget.repository,
          campaignRepository: widget.campaignRepository,
        ).commitCompletion(
          completed,
          previousParty: previousParty,
          previousRuntime: previousRuntime,
          previousExploration: previousExploration,
        );
      }
      if (!mounted) return;
      setState(() {
        _applyAlitaptapBattlefieldReveal(completed);
        _alitaptapSaving = false;
        _alitaptapCinematicActive = false;
        _alitaptapArmyVisible = true;
        _alitaptapError = null;
      });
      _blocked(
        const SuroyBook1EndgameNanaiCues().messageFor(
          SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
        ),
      );
      _openBaleteCoinDiscovery();
    } on Object {
      if (!mounted) return;
      setState(() {
        _alitaptapSaving = false;
        _alitaptapError =
            'The Alitaptap battlefield checkpoint could not be saved.';
      });
    }
  }
  // M77.36K.10.68 END: Balete panels and Tribute remain deferred.

  // M77.36K.10.69: four resumable Balete Gold Coin discovery panels.
  bool _baleteCoinCinematicActive = false;
  bool _baleteCoinSaving = false;
  String? _baleteCoinError;

  SuroyBaleteCoinDiscoveryProgress get _baleteCoinProgress {
    final campaign = _campaign;
    if (campaign == null) return const SuroyBaleteCoinDiscoveryProgress();
    try {
      return SuroyBaleteCoinDiscoveryProgress.read(campaign);
    } on FormatException {
      return const SuroyBaleteCoinDiscoveryProgress();
    }
  }

  bool get _baleteCoinComplete {
    final campaign = _campaign;
    if (campaign == null || !_isAlitaptapBattlefieldReveal) return false;
    return const SuroyBook1BaleteCoinDiscoveryFactory().isComplete(
      campaign: campaign,
      runtime: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ),
      exploration: _bookState,
    );
  }

  bool get _canPresentBaleteCoinDiscovery {
    final campaign = _campaign;
    if (campaign == null || _baleteCoinSaving) return false;
    return const SuroyBook1BaleteCoinDiscoveryFactory().canPresent(
      campaign: campaign,
      runtime: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ),
      exploration: _bookState,
    );
  }

  void _openBaleteCoinDiscovery() {
    if (!mounted || !_canPresentBaleteCoinDiscovery ||
        _baleteCoinCinematicActive || _canonicalBiringanRestoreUnavailable) {
      return;
    }
    setState(() {
      _baleteCoinCinematicActive = true;
      _baleteCoinSaving = false;
      _baleteCoinError = null;
    });
  }

  Future<void> _advanceBaleteCoinDiscovery() async {
    if (!mounted || !_baleteCoinCinematicActive || _baleteCoinSaving ||
        !_canPresentBaleteCoinDiscovery || _campaign == null) return;
    final previousCampaign = _campaign!;
    final previousRuntime = _currentCanonicalRuntime(
      phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
    );
    final next = const SuroyBook1BaleteCoinDiscoveryFactory().advance(
      campaign: previousCampaign,
      party: _playerParty,
      runtime: previousRuntime,
      exploration: _bookState,
    );
    setState(() {
      _baleteCoinSaving = true;
      _baleteCoinError = null;
    });
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1BaleteCoinDiscoveryService(
          campaignRepository: widget.campaignRepository,
        ).commitAdvance(next, previousRuntime: previousRuntime);
      }
      if (!mounted) return;
      setState(() {
        _campaign = next.campaign;
        _consumedCanonicalOneShotIds =
            Set<String>.unmodifiable(next.runtime.consumedOneShotIds);
        _baleteCoinSaving = false;
        _baleteCoinCinematicActive = !SuroyBaleteCoinDiscoveryProgress
            .read(next.campaign)
            .complete;
        _baleteCoinError = null;
        _persistenceWarning = null;
      });
      if (_baleteCoinComplete) {
        _openRevealedCourtRefusalDialogue();
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _campaign = previousCampaign;
        _consumedCanonicalOneShotIds =
            Set<String>.unmodifiable(previousRuntime.consumedOneShotIds);
        _baleteCoinSaving = false;
        _baleteCoinError =
            'The discovery panel could not be saved. Try Continue again.';
      });
    }
  }
  // M77.36K.10.69 END: Coin grant and Tribute remain deferred.

  // M77.36K.10.70: resumable Court-only dialogue and the Boy's refusal.
  bool _revealedCourtRefusalActive = false;
  bool _revealedCourtRefusalSaving = false;
  bool _revealedCourtRefusalOpening = false;
  String? _revealedCourtRefusalError;

  SuroyRevealedCourtRefusalProgress get _revealedCourtRefusalProgress {
    final campaign = _campaign;
    if (campaign == null) return const SuroyRevealedCourtRefusalProgress();
    try {
      return SuroyRevealedCourtRefusalProgress.read(campaign);
    } on FormatException {
      return const SuroyRevealedCourtRefusalProgress();
    }
  }

  bool get _revealedCourtRefusalComplete {
    final campaign = _campaign;
    if (campaign == null || !_isAlitaptapBattlefieldReveal) return false;
    return const SuroyBook1RevealedCourtRefusalFactory().isComplete(
      campaign: campaign,
      runtime: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ),
      exploration: _bookState,
    );
  }

  bool get _canPresentRevealedCourtRefusal {
    final campaign = _campaign;
    if (campaign == null || _revealedCourtRefusalSaving) return false;
    return const SuroyBook1RevealedCourtRefusalFactory().canPresent(
      campaign: campaign,
      runtime: _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      ),
      exploration: _bookState,
    );
  }

  int? get _revealedCourtRefusalFocusHex {
    if (!_revealedCourtRefusalActive) return null;
    return switch (_revealedCourtRefusalProgress.line) {
      0 || 2 || 4 => 24,
      6 => _kapreDefeatAswangHex,
      7 => _kapreDefeatTikbalangHex,
      8 => _kapreDefeatDuwendeHex,
      _ => null,
    };
  }

  Future<void> _openRevealedCourtRefusalDialogue() async {
    if (!mounted || !_canPresentRevealedCourtRefusal ||
        _revealedCourtRefusalActive || _baleteCoinCinematicActive ||
        _canonicalBiringanRestoreUnavailable ||
        _revealedCourtRefusalOpening) return;
    _revealedCourtRefusalOpening = true;
    try {
      // The found Coin belongs in the real Court tray before the conversation
      // resumes. A failed grant leaves the dialogue unopened for safe retry.
      if (_battleTray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) != 1 &&
          !await _grantKaptanCoin()) return;
      await Future.wait<void>(<Future<void>>[
        precacheImage(
          const AssetImage(SuroyRevealedCourtRefusalOverlay.nanaiPortraitAsset),
          context,
        ),
        precacheImage(
          const AssetImage(SuroyRevealedCourtRefusalOverlay.boyPortraitAsset),
          context,
        ),
      ]);
      if (!mounted || !_canPresentRevealedCourtRefusal ||
          _revealedCourtRefusalActive || _baleteCoinCinematicActive ||
          _canonicalBiringanRestoreUnavailable) return;
      setState(() {
        _revealedCourtRefusalActive = true;
        _revealedCourtRefusalSaving = false;
        _revealedCourtRefusalError = null;
      });
    } finally {
      _revealedCourtRefusalOpening = false;
    }
  }

  Future<void> _advanceRevealedCourtRefusalDialogue() async {
    if (!mounted || !_revealedCourtRefusalActive ||
        _revealedCourtRefusalSaving || !_canPresentRevealedCourtRefusal ||
        _campaign == null) return;
    final previousCampaign = _campaign!;
    final previousRuntime = _currentCanonicalRuntime(
      phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
    );
    final next = const SuroyBook1RevealedCourtRefusalFactory().advance(
      campaign: previousCampaign,
      party: _playerParty,
      runtime: previousRuntime,
      exploration: _bookState,
    );
    setState(() {
      _revealedCourtRefusalSaving = true;
      _revealedCourtRefusalError = null;
    });
    try {
      if (!widget.isEphemeralQa) {
        await SuroyBook1RevealedCourtRefusalService(
          campaignRepository: widget.campaignRepository,
        ).commitAdvance(next, previousRuntime: previousRuntime);
      }
      if (!mounted) return;
      setState(() {
        _campaign = next.campaign;
        _consumedCanonicalOneShotIds =
            Set<String>.unmodifiable(next.runtime.consumedOneShotIds);
        _revealedCourtRefusalSaving = false;
        _revealedCourtRefusalActive = !SuroyRevealedCourtRefusalProgress
            .read(next.campaign)
            .complete;
        _revealedCourtRefusalError = null;
        _persistenceWarning = null;
      });
      if (_revealedCourtRefusalComplete) {
        _openKaptanCoinTutorial();
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _campaign = previousCampaign;
        _consumedCanonicalOneShotIds =
            Set<String>.unmodifiable(previousRuntime.consumedOneShotIds);
        _revealedCourtRefusalSaving = false;
        _revealedCourtRefusalError =
            'The Court dialogue could not be saved. Tap again to retry.';
      });
    }
  }
  // M77.36K.10.70 END: Coin grant, tray tutorial and Tribute are deferred.

  bool _kaptanTutorialActive = false;
  bool _kaptanTutorialSaving = false;
  String? _kaptanTutorialError;
  bool _kaptanTributeSelectionActive = false;
  SuroyBakunawaRuntimeState? _kaptanBattle;
  bool _kaptanBattleSaving = false;
  String? _kaptanBattleError;
  bool _kaptanKidlatTargeting = false;
  bool _kaptanMoveTargeting = false;
  int? _kaptanMoveFromHex;
  bool _kaptanActionRingOpen = false;
  bool _kaptanAttackChoicesOpen = false;
  String? _kaptanAttackEffect;
  int? _kaptanAttackTargetHex;
  int _kaptanAttackSerial = 0;
  bool _kaptanVictorySceneSaving = false;
  String? _kaptanVictorySceneError;
  bool _chapter20FarewellSaving = false;
  String? _chapter20FarewellError;

  SuroyChapter20EndingProgress get _chapter20EndingProgress =>
      SuroyChapter20EndingProgress.read(_campaign!);

  bool get _showChapter20Farewell => _campaign != null &&
      _kaptanBattle?.battle.phase == SuroyBakunawaBattlePhase.victory &&
      _kaptanAttackEffect == null && _kaptanVictoryProgress.complete &&
      _chapter20EndingProgress.inFarewell;

  bool get _showChapter20Fade => _campaign != null &&
      _kaptanBattle?.battle.phase == SuroyBakunawaBattlePhase.victory &&
      _kaptanVictoryProgress.complete && !_chapter20EndingProgress.inFarewell;

  SuroyKaptanVictorySceneProgress get _kaptanVictoryProgress =>
      SuroyKaptanVictorySceneProgress.read(_campaign!);

  bool get _showKaptanVictoryScene => _campaign != null &&
      _kaptanBattle?.battle.phase == SuroyBakunawaBattlePhase.victory &&
      _kaptanAttackEffect == null && !_kaptanVictoryProgress.complete;

  Future<void> _advanceKaptanVictoryScene() async {
    if (!mounted || !_showKaptanVictoryScene ||
        _kaptanVictorySceneSaving) return;
    final campaign = _campaign!;
    final progress = _kaptanVictoryProgress;
    setState(() {
      _kaptanVictorySceneSaving = true;
      _kaptanVictorySceneError = null;
    });
    try {
      if (!widget.isEphemeralQa) {
        final stored = (await widget.campaignRepository.loadCampaign()).value;
        if (stored == null ||
            stored.activeCheckpointId != campaign.activeCheckpointId ||
            stored.currentChapterId != campaign.currentChapterId ||
            SuroyKaptanVictorySceneProgress.read(stored).step != progress.step) {
          throw StateError('The saved victory scene changed.');
        }
      }
      final next = progress.advance(campaign);
      if (!widget.isEphemeralQa) {
        await widget.campaignRepository.saveCampaign(next);
      }
      if (!mounted) return;
      setState(() {
        _campaign = next;
        _kaptanVictorySceneSaving = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanVictorySceneSaving = false;
        _kaptanVictorySceneError =
            'The victory scene could not be saved. Tap to retry.';
      });
    }
  }

  Future<void> _advanceChapter20Farewell() async {
    if (!mounted || !_showChapter20Farewell || _chapter20FarewellSaving) return;
    final campaign = _campaign!;
    final progress = _chapter20EndingProgress;
    setState(() {
      _chapter20FarewellSaving = true;
      _chapter20FarewellError = null;
    });
    try {
      if (!widget.isEphemeralQa) {
        final stored = (await widget.campaignRepository.loadCampaign()).value;
        if (stored == null ||
            stored.activeCheckpointId != campaign.activeCheckpointId ||
            stored.currentChapterId != campaign.currentChapterId ||
            SuroyChapter20EndingProgress.read(stored).step != progress.step) {
          throw StateError('The saved Court farewell changed.');
        }
      }
      final next = progress.advance(campaign);
      if (!widget.isEphemeralQa) {
        await widget.campaignRepository.saveCampaign(next);
      }
      if (!mounted) return;
      setState(() {
        _campaign = next;
        _chapter20FarewellSaving = false;
      });
      if (!SuroyChapter20EndingProgress.read(next).inFarewell) {
        await _finishKaptanBattle();
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _chapter20FarewellSaving = false;
        _chapter20FarewellError =
            'The Court farewell could not be saved. Tap to retry.';
      });
    }
  }

  Future<void> _restoreOrBeginKaptanBattle() async {
    if (!mounted || !_isKaptanTributePhase || _campaign == null ||
        _kaptanFarewellProgress.pending || _kaptanBattleSaving ||
        _kaptanBattle != null) return;
    setState(() { _kaptanBattleSaving = true; _kaptanBattleError = null; });
    try {
      final battle = widget.isEphemeralQa
          ? const SuroyBakunawaFinalBattleRuntime().begin(
              const SuroyBakunawaFinalBattleRuntime().create())
          : await const SuroyBook1KaptanClimaxHandoffService().begin(
              campaign: _campaign!, tray: _battleTray);
      if (!mounted) return;
      setState(() { _kaptanBattle = battle; _kaptanBattleSaving = false; });
      if (battle.pendingBakunawaTurn) await _resolveBakunawaTurn();
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanBattleSaving = false;
        _kaptanBattleError = 'Kaptan’s battle could not be saved. Retry here.';
      });
    }
  }

  Future<void> _kaptanBattleAction(SuroyBakunawaActionKind action,
      {int? targetHex, String? unitId}) async {
    final before = _kaptanBattle;
    if (!mounted || before == null || before.battle.finished ||
        _kaptanBattleSaving || _kaptanAttackEffect != null ||
        _campaign == null) return;
    setState(() { _kaptanBattleSaving = true; _kaptanBattleError = null; });
    try {
      const runtime = SuroyBakunawaFinalBattleRuntime();
      final SuroyBakunawaRuntimeState next;
      if (unitId != null) {
        next = widget.isEphemeralQa
            ? runtime.kidlatSuntok(before, unitId: unitId,
                visibleHexes: <int>{for (var i = 0; i < 30; i++) i})
            : await const SuroyBook1KaptanClimaxHandoffService().kidlatSuntok(
                campaign: _campaign!, tray: _battleTray, unitId: unitId,
                visibleHexes: <int>{for (var i = 0; i < 30; i++) i});
      } else {
        next = widget.isEphemeralQa
            ? switch (action) {
                SuroyBakunawaActionKind.reachInvocationHex =>
                  runtime.moveKaptan(before, targetHex!),
                SuroyBakunawaActionKind.clearGabaAnchor =>
                  runtime.clearAnchor(before, targetHex!),
                SuroyBakunawaActionKind.castHolyRain =>
                  runtime.castHolyRain(before),
                SuroyBakunawaActionKind.surviveRound =>
                  runtime.applyPressure(runtime.surviveRound(before)),
                _ => before,
              }
            : await const SuroyBook1KaptanClimaxHandoffService().act(
                campaign: _campaign!, tray: _battleTray,
                action: action, targetHex: targetHex);
      }
      if (!mounted) return;
      final wasAttack = unitId != null &&
          (next.lastKidlatRound != before.lastKidlatRound ||
              next.kidlatStrikeCount != before.kidlatStrikeCount);
      final finishedBakunawa = unitId == 'gaba_bakunawa' &&
          next.battle.phase == SuroyBakunawaBattlePhase.victory &&
          before.battle.phase != SuroyBakunawaBattlePhase.victory;
      final wasRain = action == SuroyBakunawaActionKind.castHolyRain &&
          next.holyRainStrikeCount != before.holyRainStrikeCount;
      final wasMove = action == SuroyBakunawaActionKind.reachInvocationHex &&
          next.kaptanHex != before.kaptanHex;
      setState(() {
        _kaptanBattle = next;
        _kaptanBattleSaving = false;
        _kaptanActionRingOpen = false;
        _kaptanAttackChoicesOpen = false;
        _kaptanKidlatTargeting = false;
        _kaptanMoveTargeting = false;
        if (wasAttack || wasRain || finishedBakunawa || wasMove) {
          _kaptanAttackEffect = wasRain ? 'rain'
              : wasMove ? 'move' : 'kidlat';
          _kaptanAttackTargetHex = targetHex;
          if (wasMove || finishedBakunawa || wasAttack) {
            _kaptanMoveFromHex = before.kaptanHex;
          }
          _kaptanAttackSerial++;
        }
      });
      if (wasAttack || wasRain || finishedBakunawa || wasMove) {
        final serial = _kaptanAttackSerial;
        await Future<void>.delayed(MediaQuery.maybeOf(context)?.disableAnimations == true
            ? Duration.zero : wasMove
                ? const Duration(milliseconds: 700) : wasRain
                ? SuroyKaptanHolyRainAttack.duration
                : SuroyKaptanKidlatSuntokAttack.duration);
        if (mounted && serial == _kaptanAttackSerial) {
          setState(() => _kaptanAttackEffect = null);
          if (wasRain) await _resolveBakunawaTurn();
        }
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanBattleSaving = false;
        _kaptanBattleError = 'The battle action could not be saved. Try again.';
      });
    }
  }

  Future<void> _resolveBakunawaTurn() async {
    final before = _kaptanBattle;
    if (!mounted || before == null || !before.pendingBakunawaTurn ||
        _kaptanBattleSaving || _campaign == null) return;
    setState(() { _kaptanBattleSaving = true; _kaptanBattleError = null; });
    try {
      final next = widget.isEphemeralQa
          ? const SuroyBakunawaFinalBattleRuntime().fullWaterBlast(before)
          : await const SuroyBook1KaptanClimaxHandoffService().act(
              campaign: _campaign!, tray: _battleTray,
              action: SuroyBakunawaActionKind.fullWaterBlast);
      if (!mounted) return;
      setState(() {
        _kaptanBattle = next;
        _kaptanBattleSaving = false;
        _kaptanAttackEffect = 'water';
        _kaptanAttackSerial++;
      });
      final serial = _kaptanAttackSerial;
      await Future<void>.delayed(
          SuroyKapreImpactPresentation.blastDurationFor(
              MediaQuery.maybeOf(context)?.disableAnimations == true));
      if (mounted && serial == _kaptanAttackSerial) {
        setState(() => _kaptanAttackEffect = null);
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanBattleSaving = false;
        _kaptanBattleError = 'Bakunawa’s turn could not be saved. Tap to retry.';
      });
    }
  }

  Future<void> _finishKaptanBattle() async {
    final battle = _kaptanBattle;
    if (battle == null || !battle.battle.finished || _kaptanBattleSaving ||
        _campaign == null ||
        (battle.battle.phase == SuroyBakunawaBattlePhase.victory &&
            (!_kaptanVictoryProgress.complete ||
                _chapter20EndingProgress.inFarewell))) return;
    if (widget.isEphemeralQa) {
      await openSuroyChapter20FromCourt(context,
        campaign: _campaign!, repository: widget.campaignRepository,
        ephemeralQa: true);
      return;
    }
    setState(() { _kaptanBattleSaving = true; _kaptanBattleError = null; });
    try {
      if (battle.battle.phase == SuroyBakunawaBattlePhase.victory) {
        // A completed campaign write may outlive a failed route transition.
        // Resume that exact saved ending instead of attempting a second commit.
        final saved = (await widget.campaignRepository.loadCampaign()).value;
        if (saved?.currentChapterId == 'chapter_20' &&
            saved?.campaignId == _campaign!.campaignId &&
            saved!.storyFlags.contains('chapter_20_ready')) {
          if (!mounted) return;
          await openSuroyChapter20FromCourt(context,
            campaign: saved, repository: widget.campaignRepository);
          return;
        }
        final aftermath = await const SuroyBook1ClimaxStoryResultService().commitVictory(
            campaign: _campaign!, tray: _battleTray);
        if (!mounted) return;
        await openSuroyChapter20FromCourt(context,
          campaign: aftermath, repository: widget.campaignRepository);
      } else {
        final retry = await const SuroyBook1KaptanClimaxHandoffService()
            .retry(campaign: _campaign!, tray: _battleTray);
        if (!mounted) return;
        setState(() { _kaptanBattle = retry; _kaptanBattleSaving = false; });
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanBattleSaving = false;
        _kaptanBattleError = 'The Court result could not be saved. Retry here.';
      });
    }
  }

  Set<int> get _kaptanMoveCandidates {
    final battle = _kaptanBattle;
    if (battle == null) return const <int>{};
    return <int>{
      for (var hex = 0; hex < SuroyCourt3x10Foundation.hexCount; hex++)
        if (!identical(const SuroyBakunawaFinalBattleRuntime()
            .moveKaptan(battle, hex), battle)) hex,
    };
  }

  Widget _buildKaptanBattleCourtInput(SuroyPixelCourtOverlayGeometry geometry) {
    final battle = _kaptanBattle;
    if (battle == null || geometry.centers.length <= 26 ||
        _kaptanAttackEffect != null || _kaptanBattleSaving ||
        _showChapter20Farewell || _showChapter20Fade) {
      return const SizedBox.shrink();
    }
    final origin = geometry.centers[battle.kaptanHex];
    // Match the ordinary Being Court ring (size, centered placement, and
    // inverse camera scale); the attack choice ring uses its normal bounds.
    final ringWidth = _kaptanAttackChoicesOpen ? 248.0 : 216.0;
    final ringHeight = _kaptanAttackChoicesOpen ? 142.0 : 136.0;
    return Stack(fit: StackFit.expand, children: <Widget>[
      if (_kaptanMoveTargeting)
        for (final hex in _kaptanMoveCandidates)
          if (hex < geometry.centers.length)
            Positioned(left: geometry.centers[hex].dx - 27,
              top: geometry.centers[hex].dy - 27, width: 54, height: 54,
              child: Semantics(label: 'Move Kaptan to hex ${SuroyHexRules.displayNumber(hex)}',
                button: true,
                child: GestureDetector(
                  key: Key('ch19_kaptan_move_hex_$hex'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () => _kaptanBattleAction(
                      SuroyBakunawaActionKind.reachInvocationHex,
                      targetHex: hex),
                  child: const SizedBox.expand(),
                ),
              ),
            ),
      if (battle.pendingBakunawaTurn && _kaptanBattleError != null)
        Positioned(left: origin.dx + 22, top: origin.dy - 42,
          width: 205, height: 54,
          child: FilledButton(
            style: SuroyUi.primaryButton(context, compact: true),
            key: const Key('ch19_retry_bakunawa_turn'),
            onPressed: _resolveBakunawaTurn,
            child: const Text('RETRY WATER BLAST'),
          ),
        ),
      if (!battle.battle.finished && !battle.pendingBakunawaTurn &&
          !_kaptanKidlatTargeting)
        Positioned(left: origin.dx - 32, top: origin.dy - 82,
          width: 64, height: 90,
          child: Semantics(label: 'Kaptan, open Court actions', button: true,
            child: GestureDetector(
              key: const Key('ch19_kaptan_select_court'),
              behavior: HitTestBehavior.opaque,
              onTap: () => setState(() {
                _kaptanActionRingOpen = !_kaptanActionRingOpen;
                _kaptanAttackChoicesOpen = false;
              }),
            ),
          ),
        ),
      if (_kaptanActionRingOpen && !battle.battle.finished &&
          !battle.pendingBakunawaTurn)
        Positioned(left: (origin.dx - ringWidth / 2)
              .clamp(0.0, 1028.0 - ringWidth),
          top: (origin.dy - 104).clamp(48.0, 430.0 - ringHeight),
          width: ringWidth, height: ringHeight,
          child: Transform.scale(
            scale: geometry.actionOverlayScale,
            alignment: Alignment.center,
            child: SuroyPixelCourtBossActionRing(
            key: const Key('ch19_kaptan_court_action_ring'),
            choosingAttack: _kaptanAttackChoicesOpen,
            canMove: _kaptanMoveCandidates.isNotEmpty,
            onMove: () => setState(() {
              _kaptanMoveTargeting = true;
              _kaptanActionRingOpen = false;
              _kaptanAttackChoicesOpen = false;
            }),
            attacks: <BeingAttack>[
              if (battle.holyRainReady) _kaptanHolyRainAttack,
              if (battle.canKidlatBakunawa) _kaptanKidlatAttack,
            ],
            onAttack: () => setState(() => _kaptanAttackChoicesOpen = true),
            onChoose: (attack) {
              if (attack.id == _kaptanHolyRainAttack.id &&
                  battle.holyRainReady) {
                _kaptanBattleAction(SuroyBakunawaActionKind.castHolyRain);
              } else if (attack.id == _kaptanKidlatAttack.id &&
                  battle.canKidlatBakunawa) {
                setState(() {
                  _kaptanActionRingOpen = false;
                  _kaptanAttackChoicesOpen = false;
                  _kaptanKidlatTargeting = true;
                });
              }
            },
            onDetails: () => _blocked(
                'KAPTAN · GUARD ${battle.battle.kaptanGuard}/3'),
            onClose: () => setState(() {
              _kaptanActionRingOpen = false;
              _kaptanAttackChoicesOpen = false;
            }),
            ),
          ),
        ),
      if (_kaptanKidlatTargeting && battle.canKidlatBakunawa)
        Positioned.fill(child: Align(
          alignment: Alignment.centerRight,
          child: SizedBox(
            width: SuroyGabaBakunawaVisualIdentity.courtWidth,
            height: SuroyGabaBakunawaVisualIdentity.courtHeight,
            child: Semantics(label: 'Kidlat Suntok GABA Bakunawa', button: true,
            child: GestureDetector(
              key: const Key('ch19_kaptan_kidlat_bakunawa'),
              behavior: HitTestBehavior.opaque,
              onTap: () => _kaptanBattleAction(
                  SuroyBakunawaActionKind.kidlatSuntok,
                  targetHex: 26, unitId: 'gaba_bakunawa'),
              child: const SizedBox.expand(),
            ),
          ),
        ))),
      if (_kaptanKidlatTargeting && battle.canKidlatBakunawa &&
          battle.lastKidlatRound < battle.battle.round)
        for (final unit in battle.activeUnits)
          Positioned(
            left: geometry.centers[unit.hex].dx - 25,
            top: geometry.centers[unit.hex].dy - 65,
            width: 50, height: 75,
            child: Semantics(label: 'Kidlat Suntok GABA ${unit.beingId}',
              button: true,
              child: GestureDetector(
                key: Key('ch19_kaptan_kidlat_${unit.id}'),
                behavior: HitTestBehavior.opaque,
                onTap: () => _kaptanBattleAction(
                    SuroyBakunawaActionKind.kidlatSuntok,
                    targetHex: unit.hex, unitId: unit.id),
                child: const SizedBox.expand(),
              ),
            ),
          ),
    ]);
  }

  Widget _buildKaptanBattleResult() {
    final battle = _kaptanBattle;
    if (battle == null || !battle.battle.finished || !_isKaptanTributePhase ||
        (battle.battle.phase == SuroyBakunawaBattlePhase.victory &&
            (!_kaptanVictoryProgress.complete ||
                _chapter20EndingProgress.inFarewell))) {
      return const SizedBox.shrink();
    }
    return Positioned(left: 12, right: 12, bottom: 96,
      child: FilledButton(
        style: SuroyUi.primaryButton(context, compact: true),
        key: const Key('ch19_kaptan_battle_result'),
        onPressed: _kaptanBattleSaving
            ? null : _finishKaptanBattle,
        child: Text(battle.battle.phase == SuroyBakunawaBattlePhase.victory
            ? 'CONTINUE STORY' : 'RETRY BATTLE'),
      ),
    );
  }
  final Set<String> _kaptanTributeSelectedIds = <String>{};
  List<int> _kaptanTributeAnimationHexes = const <int>[];
  bool _kaptanTributeAnimationActive = false;
  bool _kaptanFarewellActive = false;
  bool _kaptanFarewellSaving = false;
  String? _kaptanFarewellError;
  bool _kaptanTributeSaving = false;
  String? _kaptanTributeError;

  SuroyKaptanTributeFarewellProgress get _kaptanFarewellProgress =>
      SuroyKaptanTributeFarewellProgress.read(_campaign!);

  int? get _kaptanFarewellFocusHex {
    if (!_kaptanFarewellActive) return null;
    final progress = _kaptanFarewellProgress;
    return switch (progress.line) {
      0 => progress.duwendeHex,
      1 => progress.tikbalangHex,
      2 => progress.aswangHex,
      _ => null,
    };
  }

  Future<void> _advanceKaptanFarewell() async {
    if (!mounted || !_kaptanFarewellActive || _kaptanFarewellSaving ||
        !_isKaptanTributePhase || _campaign == null) return;
    final before = _kaptanFarewellProgress;
    if (!before.pending) return;
    final next = before.advance(_campaign!);
    setState(() { _kaptanFarewellSaving = true; _kaptanFarewellError = null; });
    try {
      if (!widget.isEphemeralQa) {
        final current = (await widget.campaignRepository.loadCampaign()).value;
        if (current == null ||
            const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(current) !=
                SuroyBook1EndgamePhase.ch19KaptanTributeCinematic ||
            SuroyKaptanTributeFarewellProgress.read(current).line != before.line) {
          throw StateError('The saved Tribute dialogue changed.');
        }
        await widget.campaignRepository.saveCampaign(next);
      }
      if (!mounted) return;
      setState(() {
        _campaign = next;
        _kaptanFarewellSaving = false;
        _kaptanFarewellActive = SuroyKaptanTributeFarewellProgress.read(next).pending;
        _kaptanFarewellError = null;
      });
      if (!_kaptanFarewellActive) {
        _kaptanTributeAnimationHexes = <int>[
          before.duwendeHex, before.tikbalangHex, before.aswangHex,
        ];
        setState(() => _kaptanTributeAnimationActive = true);
        await Future<void>.delayed(
          MediaQuery.maybeOf(context)?.disableAnimations == true
              ? Duration.zero : SuroyKaptanTributeSummonEffect.duration,
        );
        if (mounted) {
          setState(() => _kaptanTributeAnimationActive = false);
          await _restoreOrBeginKaptanBattle();
        }
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanFarewellSaving = false;
        _kaptanFarewellError = 'The dialogue could not be saved. Tap to retry.';
      });
    }
  }
  void _openKaptanTributeSelection() {
    final progress = _kaptanTutorialProgress;
    if (!mounted || !_revealedCourtRefusalComplete ||
        progress == null || progress.step < 3 ||
        _canonicalBiringanRestoreUnavailable ||
        _kaptanTutorialActive || _kaptanTutorialSaving ||
        _kaptanTributeSaving || _kaptanTributeSelectionActive) return;
    setState(() {
      _kaptanTributeSelectionActive = true;
      _kaptanTributeSelectedIds.clear();
      _kaptanTributeError = null;
    });
  }

  void _selectKaptanTributeBeing(String runtimeId) {
    if (!_kaptanTributeSelectionActive || _kaptanTributeSaving ||
        _kaptanTutorialSaving) return;
    if (_kaptanTributeSelectedIds.contains(runtimeId)) {
      if (_kaptanTributeSelectedIds.length == 3 && _kaptanTributeError != null) {
        _confirmKaptanTribute();
      }
      return;
    }
    final being = _playerParty.beings[runtimeId];
    if (being == null || !being.isActive || being.hp <= 0 ||
        !const <SuroyPlayerBeingKind>{
          SuroyPlayerBeingKind.aswang,
          SuroyPlayerBeingKind.duwende,
          SuroyPlayerBeingKind.tikbalang,
        }.contains(being.kind)) return;
    setState(() {
      _kaptanTributeSelectedIds.add(runtimeId);
      _kaptanTributeError = null;
    });
    if (_kaptanTributeSelectedIds.length == 3) _confirmKaptanTribute();
  }

  Future<void> _commitKaptanTribute() async {
    if (!mounted || !_kaptanTributeSelectionActive || _kaptanTributeSaving ||
        _campaign == null) return;
    setState(() {
      _kaptanTributeSaving = true;
      _kaptanTributeError = null;
    });
    try {
      final reached = _currentCanonicalRuntime(
        phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      );
      final result = widget.isEphemeralQa
          ? const SuroyBook1TributeCommitFactory().commit(
              campaign: _campaign!, tray: _battleTray,
              party: _playerParty, runtime: reached,
            )
          : await const SuroyBook1TributeCommitService().commit(
              campaign: _campaign!, tray: _battleTray,
              party: _playerParty, runtime: reached,
            );
      if (!mounted) return;
      _automaticTurnHandoff.cancel();
      final animationHexes = <int>[
        for (final id in _kaptanTributeSelectedIds) _playerParty.beings[id]!.hex,
      ];
      setState(() {
        _campaign = result.campaign;
        _battleTray = result.tray;
        _loadedTraySignature = result.tray.signature;
        _playerParty = result.party;
        _selectedPlayerBeingId = null;
        _kaptanTributeSelectionActive = false;
        _kaptanTributeSelectedIds.clear();
        _kaptanTributeAnimationHexes = animationHexes;
        _kaptanTributeAnimationActive = false;
        _kaptanFarewellActive = true;
        _kaptanFarewellError = null;
        _kaptanTributeSaving = false;
      });
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanTributeSaving = false;
        _kaptanTributeError =
            'Tribute could not be saved. The Coin and trio are still here. Tap to retry.';
      });
    }
  }

  Future<void> _confirmKaptanTribute() async {
    if (!_kaptanTributeSelectionActive || _kaptanTutorialSaving ||
        _kaptanTributeSaving || _campaign == null ||
        _kaptanTributeSelectedIds.length != 3) return;
    try {
      final plan = const SuroyBook1TributePrecommitFactory().prepare(
        campaign: const SuroyKaptanCoinTutorialProgress(4).stamp(_campaign!),
        tray: _battleTray, party: _playerParty,
        runtime: _currentCanonicalRuntime(
          phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
        ),
      );
      if (plan.participantIds.toSet().difference(_kaptanTributeSelectedIds).isNotEmpty ||
          _kaptanTributeSelectedIds.difference(plan.participantIds.toSet()).isNotEmpty) {
        throw StateError('The three selected Beings must carry the Tribute.');
      }
    } on Object {
      setState(() => _kaptanTributeError =
          'The three selected Beings are unavailable. The Tribute has not begun.');
      return;
    }
    if (_kaptanTutorialProgress?.step == 3) {
      await _advanceKaptanCoinTutorial(expectedStep: 3);
      if (!mounted || _kaptanTutorialProgress?.armed != true) {
        if (mounted) setState(() => _kaptanTributeError =
            _kaptanTutorialError ?? 'Tribute could not be prepared. Tap to retry.');
        return;
      }
    }
    if (_kaptanTutorialProgress?.armed == true) {
      await _commitKaptanTribute();
    }
  }

  SuroyKaptanCoinTutorialProgress? get _kaptanTutorialProgress {
    final campaign = _campaign;
    if (campaign == null) return null;
    try {
      return SuroyKaptanCoinTutorialProgress.read(campaign);
    } on FormatException {
      return null;
    }
  }

  Future<void> _openKaptanCoinTutorial() async {
    if (!mounted || !_revealedCourtRefusalComplete ||
        _canonicalBiringanRestoreUnavailable ||
        _revealedCourtRefusalActive || _kaptanTutorialActive ||
        _kaptanTutorialSaving ||
        (_kaptanTutorialProgress?.step ?? 0) >= 3) return;
    if (_kaptanTutorialProgress == null && !await _grantKaptanCoin()) return;
    if (!mounted || _kaptanTributeSelectionActive) return;
    setState(() {
      _kaptanTutorialActive = true;
      _kaptanTutorialError = null;
    });
  }

  Future<bool> _grantKaptanCoin() async {
    if (!mounted || _campaign == null || _kaptanTutorialSaving ||
        !_baleteCoinComplete) return false;
    if (_battleTray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey) == 1 &&
        _kaptanTutorialProgress != null) {
      return true;
    }
    setState(() {
      _kaptanTutorialSaving = true;
      _kaptanTutorialError = null;
    });
    try {
      final tray = widget.isEphemeralQa
          ? _battleTray.withQuantity(SuroyKaptanCoinTutorialProgress.coinKey, 1)
          : await const SuroyKaptanCoinTutorialService().grant(
              campaign: _campaign!, tray: _battleTray, party: _playerParty,
              runtime: _currentCanonicalRuntime(
                phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
              ),
            );
      if (!tray.isWithinCapacity) {
        throw StateError('The QA Battle Tray has no room for the Coin.');
      }
      if (!mounted) return false;
      setState(() {
        _battleTray = tray;
        _loadedTraySignature = tray.signature;
        _campaign = const SuroyKaptanCoinTutorialProgress(0).stamp(_campaign!);
        _kaptanTutorialSaving = false;
      });
      return true;
    } on Object {
      if (!mounted) return false;
      setState(() {
        _kaptanTutorialSaving = false;
        _kaptanTutorialError =
            'The Coin could not be saved. Restart the Court to retry.';
        _persistenceWarning = _kaptanTutorialError;
      });
      return false;
    }
  }

  Future<void> _advanceKaptanCoinTutorial({required int expectedStep}) async {
    if (!mounted || (!_kaptanTutorialActive && !_kaptanTributeSelectionActive) ||
        _kaptanTutorialSaving || _campaign == null ||
        _kaptanTutorialProgress?.step != expectedStep) return;
    if (_kaptanTutorialProgress!.step == 3) {
      try {
        const SuroyBook1TributePrecommitFactory().prepare(
          campaign: const SuroyKaptanCoinTutorialProgress(4).stamp(_campaign!),
          tray: _battleTray,
          party: _playerParty,
          runtime: _currentCanonicalRuntime(
            phase: SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
          ),
        );
      } on Object {
        setState(() => _kaptanTutorialError =
            'The trio or saved Court is unavailable. Tribute was not armed.');
        return;
      }
    }
    setState(() {
      _kaptanTutorialSaving = true;
      _kaptanTutorialError = null;
    });
    try {
      final next = widget.isEphemeralQa
          ? _kaptanTutorialProgress!.advance().stamp(_campaign!)
          : await const SuroyKaptanCoinTutorialService().advance(
              campaign: _campaign!, tray: _battleTray,
            );
      if (!mounted) return;
      setState(() {
        _campaign = next;
        _kaptanTutorialSaving = false;
        if (expectedStep == 2) _kaptanTutorialActive = false;
      });
      if (expectedStep == 2) _openKaptanTributeSelection();
    } on Object {
      if (!mounted) return;
      setState(() {
        _kaptanTutorialSaving = false;
        _kaptanTutorialError = 'The choice could not be saved. Tap again.';
      });
    }
  }

  // K37: existing Suroy manual panels and phase-scoped destination persistence.
  bool _manananggalSceneScheduled = false;
  bool _manananggalPanActive = false;
  int _manananggalPanRequest = 0;
  int _manananggalPanRestoreRequest = 0;
  Animation<double>? _manananggalIntroRouteAnimation;

  void _manananggalIntroRouteStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    WidgetsBinding.instance.addPostFrameCallback((_) => _restoreManananggalCamera());
  }

  void _restoreManananggalCamera() {
    _manananggalIntroRouteAnimation?.removeStatusListener(_manananggalIntroRouteStatus);
    if (!mounted || _manananggalPanRestoreRequest == _manananggalPanRequest) return;
    setState(() => _manananggalPanRestoreRequest = _manananggalPanRequest);
  }
  bool _siquijorDepartureInProgress = false;
  bool _manananggalDefeatPending = false;
  bool _manananggalTransitionBlackout = false;
  bool _siquijorRouteScheduled = false;

  bool get _isSiquijorReturn => widget.storyFacing &&
      widget.mapId == SuroyBook1MapIds.siquijor && _campaign != null &&
      const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!) ==
          SuroyBook1EndgamePhase.ch16SiquijorReturn;

  bool get _manananggalIntroductionBlocksCombat {
    if (widget.freeBattle != null) return false;
    if (!_usesBiringanBossRound || _campaign == null || _canonicalBiringanRestoreUnavailable ||
        !_pveState.activeBook1Bosses.any((b) => b.boss == SuroyBook1EndgameBoss.manananggal)) return false;
    try {
      final progress = SuroyManananggalSceneProgress.read(_campaign!, introduction: true);
      return progress != null && !progress.complete;
    } on FormatException { return true; }
  }

  bool get _canReturnFromBiringan {
    if (!_usesBiringanBossRound || _campaign == null || _canonicalBiringanRestoreUnavailable ||
        _siquijorDepartureInProgress || _siquijorRouteScheduled ||
        _consumedCanonicalOneShotIds.contains(SuroyBook1SiquijorReturnFactory.oneShotId)) return false;
    final boss = _pveState.book1Bosses[SuroyBook1BiringanManananggalProgression.runtimeId];
    return boss != null && boss.boss == SuroyBook1EndgameBoss.manananggal &&
        boss.isDefeated &&
        (!boss.isUpperBody || (_pveState.book1Bosses[
          SuroyBook1BiringanManananggalProgression.lowerRuntimeId]?.isDefeated ?? false)) &&
        _pveState.activeEnemies.isEmpty && _pveState.activeBook1Bosses.isEmpty;
  }

  void _openManananggalIntroduction({bool panBeforeIntro = false}) {
    if (!mounted || !_manananggalIntroductionBlocksCombat ||
        _manananggalSceneScheduled || _manananggalPanActive) return;
    if (panBeforeIntro) {
      setState(() {
        _manananggalPanActive = true;
        _manananggalPanRequest++;
      });
      return;
    }
    _scheduleManananggalScene(introduction: true);
  }

  void _finishManananggalIntroductionPan() {
    if (!mounted || !_manananggalPanActive) return;
    setState(() => _manananggalPanActive = false);
    _openManananggalIntroduction();
  }

  Future<bool> _tryReturnFromBiringan() async {
    if (widget.freeBattle != null) return true;
    if (_storyDefeated) return true;
    if (!mounted || !_canReturnFromBiringan) return true;
    setState(() => _siquijorDepartureInProgress = true);
    try {
      final progress = SuroyManananggalSceneProgress.read(_campaign!, introduction: false)!;
      if (progress.complete) return await _commitSiquijorReturn();
      _manananggalDefeatPending = true;
      _openPendingManananggalDefeat();
      return true;
    } on Object {
      if (mounted) setState(() {
        _siquijorDepartureInProgress = false;
        _persistenceWarning = 'The saved defeat scene is unavailable. Progress was not reset.';
      });
      return false;
    }
  }

  void _openPendingManananggalDefeat() {
    if (!mounted || !_manananggalDefeatPending || _manananggalSceneScheduled ||
        _book1BossDeathSnapshots.isNotEmpty) return;
    _scheduleManananggalScene(introduction: false);
  }

  void _scheduleManananggalScene({required bool introduction}) {
    _manananggalSceneScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final progress = SuroyManananggalSceneProgress.read(_campaign!, introduction: introduction);
        if (progress == null) throw const FormatException('Missing scene progress.');
        ModalRoute<dynamic>? cinematicRoute;
        final scene = showGeneralDialog<bool>(
          context: context, barrierDismissible: false,
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (sceneContext, animation, secondaryAnimation) {
            cinematicRoute = ModalRoute.of(sceneContext);
            if (introduction && _manananggalPanRequest > _manananggalPanRestoreRequest) {
              _manananggalIntroRouteAnimation?.removeStatusListener(_manananggalIntroRouteStatus);
              _manananggalIntroRouteAnimation = animation;
              animation.addStatusListener(_manananggalIntroRouteStatus);
              if (animation.status == AnimationStatus.completed) {
                _manananggalIntroRouteStatus(AnimationStatus.completed);
              }
            }
            return SuroyManananggalCinematic(
            progress: progress,
            saveProgress: (next) async {
              final campaign = next.stamp(_campaign!);
              if (!widget.isEphemeralQa) await widget.campaignRepository.saveCampaign(campaign);
              if (!mounted) throw StateError('Court closed during scene save.');
              setState(() {
                _campaign = campaign;
                if (!introduction) _manananggalTransitionBlackout = next.complete;
              });
            },
          );
          },
          transitionBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        );
        final completed = await scene;
        // Route result precedes its reverse fade. Let the Court become visible
        // before opening the existing Nanai HUD prompt.
        if (introduction) await cinematicRoute?.completed;
        if (!mounted) return;
        if (introduction && completed == true &&
            (_pveState.book1Bosses[SuroyBook1BiringanManananggalProgression.runtimeId]
                ?.isUpperBody ?? false)) {
          _blocked(const SuroyBook1EndgameNanaiCues()
              .messageFor(SuroyBook1EndgamePhase.ch16BiringanManananggalBoss));
        }
        if (!introduction) {
          _manananggalDefeatPending = false;
          if (completed == true) { await _commitSiquijorReturn(); }
          else { setState(() => _siquijorDepartureInProgress = false); }
        }
      } on Object {
        if (mounted) setState(() {
          _siquijorDepartureInProgress = false;
          _manananggalDefeatPending = false;
          _manananggalTransitionBlackout = false;
          _persistenceWarning = 'The scene is unavailable. Try Pass again. Progress was not reset.';
        });
      } finally {
        if (introduction) _restoreManananggalCamera();
        if (mounted) setState(() => _manananggalSceneScheduled = false);
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<bool> _commitSiquijorReturn() async {
    try {
      final arrival = const SuroyBook1SiquijorReturnFactory().prepare(
        campaign: _campaign!, party: _playerParty, exploration: _bookState,
        traySignature: _loadedTraySignature, consumedOneShotIds: _consumedCanonicalOneShotIds);
      if (!widget.isEphemeralQa) {
        await SuroyBook1SiquijorReturnService(
          partyRepository: widget.partyRepository, explorationRepository: widget.repository,
          campaignRepository: widget.campaignRepository).commit(arrival);
      }
      if (!mounted || _siquijorRouteScheduled) return true;
      _siquijorRouteScheduled = true;
      Navigator.of(context).pushReplacement<void, void>(PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => SuroyAdventureHexMapScreen(
          mapId: SuroyBook1MapIds.siquijor, storyFacing: true,
          objectiveSeed: widget.objectiveSeed, encounterDifficulty: widget.encounterDifficulty,
          encounterModifiers: widget.encounterModifiers,
          repository: widget.repository, campaignRepository: widget.campaignRepository,
          trayRepository: widget.trayRepository, partyRepository: widget.partyRepository,
          qaPreset: widget.isEphemeralQa ? SuroyEndgameQaPreset.canonicalPhase : null,
          qaCanonicalPhase: widget.isEphemeralQa ? SuroyBook1EndgamePhase.ch16SiquijorReturn : null,
          siquijorReturn: arrival),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child)));
      return true;
    } on Object {
      if (mounted) setState(() {
        _siquijorDepartureInProgress = false;
        _manananggalTransitionBlackout = false;
        _persistenceWarning = 'The return could not be saved. Try Pass again.';
      });
      return false;
    }
  }

  void _loadSiquijorQaHandoff(SuroyBook1SiquijorReturn arrival) {
    if (widget.mapId != SuroyBook1MapIds.siquijor ||
        (widget.qaCanonicalPhase != SuroyBook1EndgamePhase.ch16SiquijorReturn &&
         widget.qaCanonicalPhase != SuroyBook1EndgamePhase.ch17SiquijorHoldGround)) {
      throw StateError('Siquijor handoff identity does not match the Court.');
    }
    _campaign = arrival.campaign;
    _playerParty = arrival.party;
    _bookState = arrival.exploration;
    _loadedTraySignature = arrival.runtime.traySignature;
    _battleTray = const SuroyTraySnapshot();
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _resolvedObjectiveDefinition = null;
    if (!_applyCanonicalDavaoRuntime(phase: SuroyBook1EndgamePhase.ch16SiquijorReturn,
        restored: arrival.runtime)) throw StateError('Siquijor return failed atomic apply.');
    setState(() => _loading = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _tryEnterSiquijorSiege();
    });
  }
  // K37 END.

  // M77.36K.10.28: automatic Tiyanak defeat -> authored Biringan arrival.
  bool _biringanDepartureInProgress = false;
  bool _canonicalBiringanRestoreUnavailable = false;
  bool _biringanRouteScheduled = false;
  SuroyBook1BiringanArrival? _pendingBiringanArrival;

  bool _isCanonicalBiringanPhase(SuroyBook1EndgamePhase? phase) =>
      phase == SuroyBook1EndgamePhase.ch16BiringanArrival ||
      phase == SuroyBook1EndgamePhase.ch16BiringanHoldGround ||
        phase == SuroyBook1EndgamePhase.ch16BiringanManananggalBoss;

  bool get _canDepartDavaoForBiringan =>
      !_biringanDepartureInProgress && !_canonicalDavaoBossRestoreUnavailable &&
      const SuroyBook1BiringanArrivalFactory().canDepart(
        sourcePhase: _davaoPhaseForProgression, pve: _pveState,
        consumedOneShotIds: _consumedCanonicalOneShotIds,
      );

  Future<bool> _tryDepartDavaoForBiringan() async {
    if (widget.freeBattle != null) return true;
    if (_storyDefeated) return true;
    if (!mounted || !_canDepartDavaoForBiringan) return true;
    setState(() => _biringanDepartureInProgress = true);
    try {
      final progress = SuroyTiyanakDefeatProgress.read(_campaign!);
      if (!progress.complete) {
        _tiyanakCinematicPending = true;
        _openPendingTiyanakCinematic();
        return true;
      }
      return await _commitBiringanDeparture();
    } on Object {
      if (mounted) {
        setState(() {
          _biringanDepartureInProgress = false;
          _persistenceWarning = 'The defeat scene could not be resumed. Progress was not reset.';
        });
      }
      return false;
    }
  }

  // Presentation only: live death arms the impact; snapshot restoration never does.
  bool _tiyanakDefeatImpactPending = false;
  bool _tiyanakDefeatImpactActive = false;

  void _finishTiyanakDefeatImpact() {
    if (!mounted || !_tiyanakDefeatImpactActive) return;
    setState(() => _tiyanakDefeatImpactActive = false);
    _openPendingTiyanakCinematic();
  }

  bool _tiyanakTransitionBlackout = false;
  bool _tiyanakCinematicPending = false;
  bool _tiyanakCinematicScheduled = false;

  // The reached defeat is already committed. Wait for its existing death
  // presentation, then pause Court input while the manual panels are visible.
  void _openPendingTiyanakCinematic() {
    if (!mounted || !_tiyanakCinematicPending || _tiyanakCinematicScheduled ||
        _book1BossDeathSnapshots.isNotEmpty || _tiyanakDefeatImpactActive) return;
    if (_tiyanakDefeatImpactPending) {
      _tiyanakDefeatImpactPending = false;
      // Resuming an already reached panel must not replay the live impact.
      if (SuroyTiyanakDefeatProgress.read(_campaign!).panel == 0 &&
          !(MediaQuery.maybeOf(context)?.disableAnimations ?? false)) {
        setState(() => _tiyanakDefeatImpactActive = true);
        return;
      }
    }
    _tiyanakCinematicScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      if (!mounted) return;
      try {
        final completed = await showGeneralDialog<bool>(
          context: context,
          barrierDismissible: false,
          transitionDuration: const Duration(milliseconds: 300),
          pageBuilder: (sceneContext, animation, secondaryAnimation) =>
              SuroyTiyanakDefeatCinematic(
            progress: SuroyTiyanakDefeatProgress.read(_campaign!),
            saveProgress: (progress) async {
              final next = progress.stamp(_campaign!);
              if (!widget.isEphemeralQa) {
                await widget.campaignRepository.saveCampaign(next);
              }
              if (!mounted) throw StateError('Court closed during scene save.');
              setState(() {
                _campaign = next;
                _tiyanakTransitionBlackout = progress.complete;
              });
            },
          ),
          transitionBuilder: (context, animation, secondaryAnimation, child) =>
              FadeTransition(opacity: animation, child: child),
        );
        if (!mounted) return;
        _tiyanakCinematicPending = false;
        _tiyanakCinematicScheduled = false;
        if (completed == true) {
          await _commitBiringanDeparture();
        } else {
          setState(() => _biringanDepartureInProgress = false);
        }
      } on Object {
        if (!mounted) return;
        setState(() {
          _tiyanakCinematicPending = false;
          _tiyanakCinematicScheduled = false;
          _biringanDepartureInProgress = false;
          _persistenceWarning = 'The defeat scene could not be opened. Try Pass again.';
        });
      }
    });
    WidgetsBinding.instance.scheduleFrame();
  }

  Future<bool> _commitBiringanDeparture() async {
    try {
      if (!SuroyTiyanakDefeatProgress.read(_campaign!).complete) {
        throw StateError('The defeat scene has not completed.');
      }
      final arrival = const SuroyBook1BiringanArrivalFactory().prepare(
        campaign: _campaign!, party: _playerParty, exploration: _bookState,
        traySignature: _loadedTraySignature,
        objective: _activeCombatModifiers.applyToObjective(SuroyBook1EndgameBiringanProfile.objective),
        objectiveSeed: widget.objectiveSeed,
        consumedOneShotIds: _consumedCanonicalOneShotIds,
      );
      // The enclosing normal Story commit already saved the reached Davao
      // party and defeated boss. QA uses only this detached in-memory bundle.
      if (!widget.isEphemeralQa) {
        await SuroyBook1BiringanArrivalService(
          partyRepository: widget.partyRepository,
          explorationRepository: widget.repository,
          campaignRepository: widget.campaignRepository,
        ).commit(arrival);
      }
      if (!mounted) return true;
      _pendingBiringanArrival = arrival;
      _openPendingBiringanCourt();
      return true;
    } on Object {
      if (mounted) {
        setState(() {
          _biringanDepartureInProgress = false;
          _tiyanakTransitionBlackout = false;
          _persistenceWarning = 'The journey could not be saved. Try Pass again.';
        });
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _blocked('The journey could not be saved. Try Pass again.');
        });
      }
      return false;
    }
  }

  void _openPendingBiringanCourt() {
    final arrival = _pendingBiringanArrival;
    if (!mounted || arrival == null || _biringanRouteScheduled ||
        _book1BossDeathSnapshots.isNotEmpty) return;
    _biringanRouteScheduled = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      Navigator.of(context).pushReplacement<void, void>(PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => SuroyAdventureHexMapScreen(
          mapId: SuroyBook1MapIds.biringan, storyFacing: true,
          objectiveSeed: widget.objectiveSeed,
          encounterDifficulty: widget.encounterDifficulty,
          encounterModifiers: widget.encounterModifiers,
          repository: widget.repository, campaignRepository: widget.campaignRepository,
          trayRepository: widget.trayRepository, partyRepository: widget.partyRepository,
          qaPreset: widget.isEphemeralQa ? SuroyEndgameQaPreset.canonicalPhase : null,
          qaCanonicalPhase: widget.isEphemeralQa ? SuroyBook1BiringanArrivalFactory.phase : null,
          biringanArrival: arrival,
        ),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child),
      ));
    });
    // A restored defeat has no death animation to request another frame.
    WidgetsBinding.instance.scheduleFrame();
  }

  void _loadBiringanQaHandoff(SuroyBook1BiringanArrival arrival) {
    if (widget.mapId != SuroyBook1MapIds.biringan ||
        widget.qaCanonicalPhase != SuroyBook1BiringanArrivalFactory.phase) {
      throw StateError('Biringan handoff identity does not match the Court.');
    }
    _campaign = arrival.campaign;
    _playerParty = arrival.party;
    _bookState = arrival.exploration;
    _loadedTraySignature = arrival.runtime.traySignature;
    _battleTray = const SuroyTraySnapshot(coinQuantities: <String, int>{
      'being:aswang': 1, 'being:duwende': 1, 'being:kapre': 1, 'being:tikbalang': 1,
    });
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _resolvedObjectiveDefinition = _activeCombatModifiers.applyToObjective(
      SuroyBook1EndgameBiringanProfile.objective,
    );
    if (!_applyCanonicalDavaoRuntime(
      phase: SuroyBook1BiringanArrivalFactory.phase, restored: arrival.runtime,
    )) throw StateError('Biringan handoff failed atomic runtime apply.');
    setState(() => _loading = false);
    _announceBiringanArrival();
  }

  void _announceBiringanArrival() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || widget.mapId != SuroyBook1MapIds.biringan) return;
      OrientationPolicy.applyCourtPolicy();
      _blocked(const SuroyBook1EndgameNanaiCues()
          .messageFor(SuroyBook1EndgamePhase.ch16BiringanArrival));
    });
  }
  // M77.36K.10.28 END: shared Court, no phase menu or second encounter engine.

  // M77.36K.10.10.1: Davao identity-checked load and atomic apply.
  bool _supportsCanonicalDavaoRuntimePhase(SuroyBook1EndgamePhase phase) {
    return phase == SuroyBook1EndgamePhase.ch16DavaoArrival ||
        phase == SuroyBook1EndgamePhase.ch16DavaoHoldGround ||
        phase == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss ||
        phase == SuroyBook1EndgamePhase.ch16BiringanArrival ||
        phase == SuroyBook1EndgamePhase.ch16BiringanHoldGround ||
        phase == SuroyBook1EndgamePhase.ch16BiringanManananggalBoss ||
        phase == SuroyBook1EndgamePhase.ch16SiquijorReturn ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorHoldGround ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss ||
        phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated ||
        phase == SuroyBook1EndgamePhase.ch17KapreDefeatCinematic;
  }

  bool _matchesCanonicalDavaoRuntimeIdentity({
    required SuroyBook1EndgamePhase phase,
    required SuroyBook1EndgameDecodedRuntimeState restored,
  }) {
    if (!_supportsCanonicalStoryRuntimePhase(phase)) return false;
    final canonicalMapId =
        const SuroyBook1EndgamePhaseCatalog().definitionFor(phase).mapId;
    return restored.canonicalPhaseId == phase.name &&
        restored.mapId == canonicalMapId &&
        restored.traySignature == _loadedTraySignature &&
        widget.mapId == canonicalMapId;
  }

  bool _hasCompleteCanonicalDavaoRuntime({
    required SuroyBook1EndgamePhase phase,
    required SuroyBook1EndgameDecodedRuntimeState restored,
  }) {
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorHoldGround) {
      return const SuroyBook1SiquijorSiegeFactory().acceptsResume(restored,
          traySignature: _loadedTraySignature);
    }
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss) {
      final boss = restored.pveRuntime?.book1Bosses[
        SuroyBook1SiquijorSirenaProgression.runtimeId
      ];
      final encounter = restored.book1BossSkill?.sirenaEncounterByBoss[
        SuroyBook1SiquijorSirenaProgression.runtimeId
      ];
      if (boss == null || boss.boss != SuroyBook1EndgameBoss.sirena ||
          encounter == null ||
          restored.pveRuntime!.enemies.containsKey(boss.runtimeId)) {
        return false;
      }
    }
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated) {
      return const SuroyBook1SiquijorSirenaDefeatFactory().acceptsResume(
        restored,
        traySignature: _loadedTraySignature,
      );
    }
    if (phase == SuroyBook1EndgamePhase.ch17KapreDefeatCinematic) {
      return const SuroyBook1KapreDefeatCinematicFactory().acceptsResume(
        restored,
        traySignature: _loadedTraySignature,
      );
    }
    if (_supportsTrioLastStandRuntimePhase(phase)) {
      return const SuroyBook1TrioLastStandFactory().acceptsResume(
        restored,
        traySignature: _loadedTraySignature,
      );
    }
    if (_supportsCoinShineRuntimePhase(phase)) {
      return const SuroyBook1CoinShineFogClearFactory().acceptsResume(
        restored,
        traySignature: _loadedTraySignature,
      );
    }
    if (_supportsAlitaptapRuntimePhase(phase)) {
      return const SuroyBook1AlitaptapBattlefieldRevealFactory()
          .acceptsResume(
        restored,
        traySignature: _loadedTraySignature,
      );
    }
    if (phase == SuroyBook1EndgamePhase.ch19KaptanTributeCinematic &&
        (restored.objective != null ||
            restored.pveRuntime?.enemies.isNotEmpty != false ||
            restored.pveRuntime?.book1Bosses.isNotEmpty != false ||
            !restored.consumedOneShotIds.contains(
              SuroyBook1AlitaptapBattlefieldRevealFactory.oneShotId,
            ) ||
            !restored.consumedOneShotIds.contains(
              SuroyBook1BaleteCoinDiscoveryFactory.oneShotId,
            ) ||
            !restored.consumedOneShotIds.contains(
              SuroyBook1RevealedCourtRefusalFactory.oneShotId,
            ))) return false;
    if (phase == SuroyBook1EndgamePhase.ch16SiquijorReturn &&
        (restored.objective != null || restored.duwendeSkill == null ||
         restored.pveRuntime == null || restored.pveRuntime!.enemies.isNotEmpty ||
         restored.pveRuntime!.book1Bosses.isNotEmpty ||
         !restored.consumedOneShotIds.contains(SuroyBook1SiquijorReturnFactory.oneShotId))) return false;
    if (_isCanonicalBiringanPhase(phase) &&
        (restored.duwendeSkill == null ||
         restored.objective?.definitionId != SuroyBook1EndgameBiringanProfile.objectiveId)) return false;
    if (phase == SuroyBook1EndgamePhase.ch16DavaoHoldGround &&
        restored.objective == null) {
      return false;
    }
    if (phase == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss) {
      final boss = restored.pveRuntime?.book1Bosses[SuroyBook1DavaoTiyanakProgression.runtimeId];
      if (boss == null || boss.boss != SuroyBook1EndgameBoss.tiyanak ||
          restored.pveRuntime!.enemies.containsKey(boss.runtimeId)) return false;
    }
    if (phase == SuroyBook1EndgamePhase.ch16BiringanManananggalBoss) {
      final boss = restored.pveRuntime?.book1Bosses[SuroyBook1BiringanManananggalProgression.runtimeId];
      if (boss == null || boss.boss != SuroyBook1EndgameBoss.manananggal ||
          restored.pveRuntime!.enemies.containsKey(boss.runtimeId)) return false;
    }
    return restored.pressure != null &&
        restored.pveRuntime != null &&
        restored.combatTurn != null &&
        restored.pveStatus != null &&
        restored.book1BossSkill != null &&
        restored.aswangSkill != null &&
        restored.tikbalangSkill != null &&
        restored.kapreSkill != null &&
        restored.playerManananggalSkill != null &&
        restored.sirenaSkill != null &&
        restored.endgameActionsRemaining != null;
  }

  // Keep the declaration on one line so the analyzer suppression is attached
  // to the method-name line on Windows as well as on LF-only systems.
  // ignore: unused_element
  Future<SuroyBook1EndgameDecodedRuntimeState?> _loadCanonicalDavaoRuntime(
    SuroyBook1EndgamePhase phase,
  ) async {
    if (!widget.storyFacing || widget.isEphemeralQa ||
        _loadedTraySignature.isEmpty ||
        !_supportsCanonicalStoryRuntimePhase(phase)) {
      return null;
    }
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorHoldGround) {
      return const SuroyBook1SiquijorSiegeArrivalService().load(
        traySignature: _loadedTraySignature, isEphemeralQa: widget.isEphemeralQa);
    }
    if (phase == SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated) {
      return const SuroyBook1SiquijorSirenaDefeatService().load(
        traySignature: _loadedTraySignature,
        isEphemeralQa: widget.isEphemeralQa,
      );
    }
    if (phase == SuroyBook1EndgamePhase.ch17KapreDefeatCinematic) {
      return const SuroyBook1KapreDefeatCinematicService().load(
        traySignature: _loadedTraySignature,
        isEphemeralQa: widget.isEphemeralQa,
      );
    }
    if (_supportsTrioLastStandRuntimePhase(phase)) {
      return const SuroyBook1TrioLastStandService().load(
        traySignature: _loadedTraySignature,
        isEphemeralQa: widget.isEphemeralQa,
      );
    }
    if (_supportsCoinShineRuntimePhase(phase)) {
      return const SuroyBook1CoinShineFogClearService().load(
        traySignature: _loadedTraySignature,
        isEphemeralQa: widget.isEphemeralQa,
      );
    }
    if (_supportsAlitaptapRuntimePhase(phase)) {
      return const SuroyBook1AlitaptapBattlefieldRevealService().load(
        traySignature: _loadedTraySignature,
        isEphemeralQa: widget.isEphemeralQa,
      );
    }
    final restored =
        await const SuroyBook1EndgameRuntimeStateRepository()
            .loadForPhase(phase.name);
    if (restored == null ||
        !_matchesCanonicalDavaoRuntimeIdentity(
          phase: phase,
          restored: restored,
        ) ||
        !_hasCompleteCanonicalDavaoRuntime(
          phase: phase,
          restored: restored,
        )) {
      return null;
    }
    return restored;
  }

  SuroyPveRuntimeState _normalizeLegacySirenaEntry(
    SuroyBook1EndgamePhase phase,
    SuroyPveRuntimeState restored,
    SuroyBook1BossSkillState bossSkills,
  ) {
    if (phase != SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss) {
      return restored;
    }
    const legacyEntryHex = 18;
    const runtimeId = SuroyBook1SiquijorSirenaProgression.runtimeId;
    final boss = restored.book1Bosses[runtimeId];
    final encounter = bossSkills.sirenaEncounterByBoss[runtimeId];
    final target = SuroyBook1EndgameSiquijorProfile.sirenaBossHex;
    if (boss == null ||
        boss.hex != legacyEntryHex ||
        encounter == null ||
        encounter.completedPlayerTurns != 0 ||
        _playerParty.activeBeings.any(
          (being) => being.occupiedHexes.contains(target),
        ) ||
        restored.activeEnemies.any((enemy) => enemy.hex == target) ||
        restored.activeBook1Bosses.any(
          (other) => other.runtimeId != runtimeId && other.hex == target,
        )) {
      return restored;
    }
    return SuroyPveRuntimeState(
      enemies: restored.enemies,
      book1Bosses: <String, SuroyBook1BossCombatant>{
        ...restored.book1Bosses,
        runtimeId: boss.copyWith(hex: target),
      },
      waves: restored.waves,
      completedWaveIds: restored.completedWaveIds,
      nextRuntimeOrdinal: restored.nextRuntimeOrdinal,
    );
  }

  // ignore: unused_element
  bool _applyCanonicalDavaoRuntime({
    required SuroyBook1EndgamePhase phase,
    required SuroyBook1EndgameDecodedRuntimeState restored,
  }) {
    if (!mounted ||
        !_matchesCanonicalDavaoRuntimeIdentity(
          phase: phase,
          restored: restored,
        ) ||
        !_hasCompleteCanonicalDavaoRuntime(
          phase: phase,
          restored: restored,
        )) {
      return false;
    }
    final restoredPve = _normalizeLegacySirenaEntry(
      phase,
      restored.pveRuntime!,
      restored.book1BossSkill!,
    );
    setState(() {
      _objectiveState = restored.objective;
      _pressureState = restored.pressure!;
      // Preserve the canonical atomic owner assignment, then apply the
      // position-only Hex-16 compatibility migration in the same transaction.
      _pveState = restored.pveRuntime!;
      if (!identical(restoredPve, restored.pveRuntime)) {
        _pveState = restoredPve;
      }
      _combatTurn = restored.combatTurn!;
      _pveStatusState = restored.pveStatus!;
      _book1BossSkillState = restored.book1BossSkill!;
      _aswangSkillState = restored.aswangSkill!;
      _tikbalangSkillState = restored.tikbalangSkill!;
      _kapreSkillState = restored.kapreSkill!;
      _manananggalSkillState = restored.playerManananggalSkill!;
      _sirenaSkillState = restored.sirenaSkill!;
      _duwendeSkillState = restored.duwendeSkill ?? const SuroyDuwendeSkillState();
      _endgameActionsRemaining = restored.endgameActionsRemaining!;
      _consumedCanonicalOneShotIds = Set<String>.unmodifiable(
        restored.consumedOneShotIds,
      );
    });
    assert(
      _consumedCanonicalOneShotIds.length ==
          restored.consumedOneShotIds.length,
    );
    return true;
  }
  // M77.36K.10.10.1 END: helpers only; no live restore call site.
  Future<bool> _savePlayerParty() async {
    if (widget.isEphemeralQa) return false;
    if (_loadedTraySignature.isEmpty && _playerParty.beings.isEmpty) {
      return false;
    }

    final saved = await widget.partyRepository.saveForMap(
      mapId: widget.mapId,
      traySignature: _loadedTraySignature,
      party: _playerParty,
    );

    if (!saved && mounted) {
      _blocked('Allied Being state could not be saved.');
    }
    return saved;
  }
  Future<void> _moveSelectedBeingTo(int targetHex) async {
    final selectedId = _selectedActiveBeingId;
    if (selectedId == null) {
      _blocked('Select an allied Being first.');
      return;
    }

    if (_selectedIsEndgameAlliedAi) {
      _blocked('KAPRE is allied AI and cannot receive player commands.');
      return;
    }

    if (_aswangSkillState.isBalatKayoActive(selectedId)) {
      _blocked('BALAT-KAYO prevents voluntary movement.');
      return;
    }

    if (!_canPlayerMoveAction(selectedId)) {
      _blocked(_playerActionUnavailableMessage('This Being already moved this round.'));
      return;
    }

    final selectedBeing = _playerParty.beings[selectedId];
    if (selectedBeing?.kind == SuroyPlayerBeingKind.sirena &&
        _activeSirenaWaterHexes.contains(selectedBeing!.hex)) {
      final blocked = <int>{
        for (final being in _playerParty.activeBeings)
          if (being.runtimeId != selectedId) ...being.occupiedHexes,
        for (final enemy in _pveState.activeEnemies) enemy.hex,
        ..._davaoTiyanakOccupiedHexes,
        ..._biringanManananggalOccupiedHexes,
        ..._siquijorSirenaOccupiedHexes,
      };
      final waterTravel =
          _activeSirenaSkillRuntime.validateWaterTravel(
        originHex: selectedBeing.hex,
        destinationHex: targetHex,
        adjacency: _adjacency,
        waterHexes: _activeSirenaWaterHexes,
        blockedHexes: blocked,
      );

      if (waterTravel.allowed) {
        final nextBeing = selectedBeing.copyWith(hex: targetHex);
        setState(() {
          _playerParty = SuroyPlayerPartyState(
            beings: <String, SuroyPlayerBeing>{
              ..._playerParty.beings,
              selectedId: nextBeing,
            },
            nextOrdinal: _playerParty.nextOrdinal,
          );
          // M77.25: MOVE is newer presentation truth than any previous
          // controlled ATTACK. Clear stale parent-owned attack history in the
          // same state commit that changes hex so a destination remount cannot
          // replay the previous attack after travel finishes.
          _controlledAttackIdByBeingId.remove(selectedId);
          _controlledAttackPulseByBeingId.remove(selectedId);
          _consumePlayerMoveAction(selectedId);
          _beingMoveMode = false;
          _bakhoMobilityHexes = const <int>{};
        });
        if (_canSaveCanonicalDavaoRuntime) {
          await _saveCanonicalDavaoPartyAndRuntime();
        } else {
          await _savePlayerParty();
        }
        await _commitEndgameBeingDiscovery(selectedId, targetHex);
        _traceQaRuntime('movementComplete');
        // Routine successful movement is visible on court and does not summon
        // Nanai. Nanai is reserved for significant feedback and exceptions.
        return;
      }
    }
    final alliedOccupied = <int>{
      for (final other in _playerParty.activeBeings)
        if (other.runtimeId != selectedId) ...other.occupiedHexes,
    };
    final hostileOccupied = <int>{
      ..._pveState.activeEnemies.map((enemy) => enemy.hex),
      ..._davaoTiyanakOccupiedHexes,
      ..._biringanManananggalOccupiedHexes,
      ..._siquijorSirenaOccupiedHexes,
    };
    final occupied = <int>{...alliedOccupied, ...hostileOccupied};

    final legal = SuroyDulaGameplayParity.legalMovementHexes(
      being: selectedBeing!,
      adjacency: _adjacency,
      occupiedHexes: occupied,
      enemyHexes: hostileOccupied,
      additionalLegalHexes: _bakhoMobilityHexes,
    );

    if (!_activeProfile.canEnter(targetHex, _activeStoryFlags)) {
      _blocked('That hex is not accessible in the current story.');
      return;
    }
    if (!legal.contains(targetHex)) {
      _blocked(
        '${selectedBeing.kind.name.toUpperCase()} has '
        'MOVE +${SuroyDulaGameplayParity.moveAllowance(selectedBeing)}.',
      );
      return;
    }

    final nextBeing = selectedBeing.copyWith(hex: targetHex);
    setState(() {
      _playerParty = SuroyPlayerPartyState(
        beings: <String, SuroyPlayerBeing>{
          ..._playerParty.beings,
          selectedId: nextBeing,
        },
        nextOrdinal: _playerParty.nextOrdinal,
      );
      // M77.25: clear stale controlled ATTACK presentation atomically with
      // the successful MOVE so a destination figure cannot replay it.
      _controlledAttackIdByBeingId.remove(selectedId);
      _controlledAttackPulseByBeingId.remove(selectedId);
      _consumePlayerMoveAction(selectedId);
      _beingMoveMode = false;
      _bakhoMobilityHexes = const <int>{};
    });

    if (_canSaveCanonicalDavaoRuntime) {
      await _saveCanonicalDavaoPartyAndRuntime();
    } else {
      await _savePlayerParty();
    }
    await _commitEndgameBeingDiscovery(selectedId, targetHex);
        _traceQaRuntime('movementComplete');
    // Successful MOVE is already communicated by Dula's court presentation.
    // Do not open Nanai for routine motion.
  }


  String? get _selectedActiveGabaEnemyId {
    final selected = _selectedGabaEnemyId;
    if (selected == null) return null;
    if (_pveState.enemies[selected]?.isActive ?? false) return selected;
    if (_pveState.book1Bosses[selected]?.isActive ?? false) return selected;
    return null;
  }

  String get _selectedGabaLabel {
    final selectedId = _selectedActiveGabaEnemyId;
    if (selectedId == null) return 'NO TARGET';
    final enemy = _pveState.enemies[selectedId];
    if (enemy != null) return 'TARGET: ${enemy.being.name.toUpperCase()}';
    final boss = _pveState.book1Bosses[selectedId];
    if (boss != null) return 'BOSS: ${boss.boss.name.toUpperCase()} ${boss.hp}/${boss.maxHp}';
    return 'NO TARGET';
  }

  bool get _selectedIsAswang {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.aswang;
  }

  bool get _selectedAswangAmoyDugoActive {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    if (being == null || being.kind != SuroyPlayerBeingKind.aswang) {
      return false;
    }
    return SuroyBook1HexAffinityRegistry.hasVillageOrForest(
      mapId: widget.mapId,
      hex: being.hex,
    );
  }

  bool get _selectedBalatKayoActive {
    final selectedId = _selectedActiveBeingId;
    return selectedId != null &&
        _aswangSkillState.isBalatKayoActive(selectedId);
  }

  bool get _selectedIsDuwende {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.duwende;
  }


  bool get _selectedGabaMoveDisabled {
    final targetId = _selectedActiveGabaEnemyId;
    return targetId != null &&
        _pveStatusState.movementDisabled(targetId);
  }

  bool get _selectedIsSirena {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.sirena;
  }

  Set<int> get _activeSirenaWaterHexes => <int>{
        ...SuroySirenaNaturalWaterRegistry.forMap(widget.mapId),
        ..._sirenaSkillState.waterHexes,
      };

  bool get _selectedSirenaInWater {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being != null &&
        being.kind == SuroyPlayerBeingKind.sirena &&
        _activeSirenaWaterHexes.contains(being.hex);
  }

  bool get _selectedIsManananggal {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.manananggal;
  }

  bool get _selectedIsKapre {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.kapre;
  }

  bool get _selectedKapreNakaugatActive {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    if (being == null) return false;
    return const SuroyKapreNakaugat().isActive(
      being: being,
      mapId: widget.mapId,
    );
  }

  bool get _selectedCanStartUsok =>
      _selectedIsKapre &&
      _selectedCanAttack &&
      !_kapreSkillState.hasActiveUsok;

  bool get _selectedIsTikbalang {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.tikbalang;
  }

  bool get _selectedTikbalangForestAffinity {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    if (being == null || being.kind != SuroyPlayerBeingKind.tikbalang) {
      return false;
    }
    return SuroyBook1HexAffinityRegistry.hasForest(
      mapId: widget.mapId,
      hex: being.hex,
    );
  }

  bool get _selectedGabaHasPaikotIkot {
    final targetId = _selectedActiveGabaEnemyId;
    return targetId != null &&
        _tikbalangSkillState.hasPaikotIkot(targetId);
  }

  bool get _selectedIsTiyanak {
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.tiyanak;
  }

  void _beginUsokTargeting() {
    final selectedId = _selectedActiveBeingId;
    final kapre =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (kapre == null || kapre.kind != SuroyPlayerBeingKind.kapre) {
      _blocked('Select Kapre to use Usok.');
      return;
    }

    if (!_canPlayerAttackAction(kapre.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('KAPRE already used its ATTACK action this round.'));
      return;
    }

    if (_kapreSkillState.hasActiveUsok) {
      _blocked('USOK - an active cloud already exists.');
      return;
    }

    setState(() {
      _usokTargetMode = !_usokTargetMode;
      _ikotIkotTargetMode = false;
      _beingMoveMode = false;
    });
  }

  Future<void> _placeUsokAt(int targetHex) async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final kapre =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (kapre == null || kapre.kind != SuroyPlayerBeingKind.kapre) {
      _blocked('Select Kapre to use Usok.');
      return;
    }

    if (!_canPlayerAttackAction(kapre.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('KAPRE already used its ATTACK action this round.'));
      return;
    }

    final result = _activeKapreSkillRuntime.useUsok(
      attacker: kapre,
      skillState: _kapreSkillState,
      targetHex: targetHex,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _kapreSkillState = result.skillState;
      _consumePlayerAttackAction(kapre.runtimeId);
      _usokTargetMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('KAPRE - USOK: ${result.message}');
  }

  List<int> get _currentAccessibleHexes => <int>[
        for (var hex = 0; hex < _hexCount; hex++)
          if (_activeProfile.canEnter(hex, _activeStoryFlags)) hex,
      ];

  Set<int> get _activeAlliedHexes => <int>{
        for (final being in _playerParty.activeBeings)
          ...being.occupiedHexes,
      };

  void _beginIkotIkotTargeting() {
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang) {
      _blocked('Select Tikbalang to use Ikot-Ikot.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage(
        'TIKBALANG already used its ATTACK action this round.',
      ));
      return;
    }

    if (_tikbalangSkillState.isIkotIkotOnCooldown(
      attacker.runtimeId,
      _combatTurn.round,
    )) {
      _blocked(
        'IKOT-IKOT unavailable until ROUND '
        '${_tikbalangSkillState.ikotIkotReadyRound(attacker.runtimeId)}.',
      );
      return;
    }

    setState(() {
      _ikotIkotTargetMode = !_ikotIkotTargetMode;
      _flashFloodTargetMode = false;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _beingMoveMode = false;
    });
  }

  Future<void> _useIkotIkotAtHex(int targetHex) async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang) {
      _blocked('Select Tikbalang to use Ikot-Ikot.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage(
        'TIKBALANG already used its ATTACK action this round.',
      ));
      return;
    }

    final result = _activeTikbalangSkillRuntime.useIkotIkotAtHex(
      attacker: attacker,
      pveState: _pveState,
      skillState: _tikbalangSkillState,
      targetHex: targetHex,
      round: _combatTurn.round,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _tikbalangSkillState = result.skillState;
      _consumePlayerAttackAction(attacker.runtimeId);
      _ikotIkotTargetMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('TIKBALANG - IKOT-IKOT: ${result.message}');
  }

  Future<void> _useHagisSanga() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang) {
      _blocked('Select Tikbalang to use Hagis-Sanga.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('TIKBALANG already used its ATTACK action this round.'));
      return;
    }

    final targetId = _selectedActiveGabaEnemyId;
    if (targetId == null) {
      _blocked('Select a GABA Being target first.');
      return;
    }

    final result = _activeTikbalangSkillRuntime.useHagisSanga(
      attacker: attacker,
      pveState: _pveState,
      skillState: _tikbalangSkillState,
      targetId: targetId,
    );

    _traceQaRuntime(
      'attackResult',
      attackId: 'tikbalang_branch_throw',
      attacker: attacker,
      targetId: targetId,
      range: SuroyTikbalangSkillContract.hagisSangaRange,
      resultKind: result.kind.name,
      message: result.message,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveState = result.pveState;
      _consumePlayerAttackAction(attacker.runtimeId);
      if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
        _selectedGabaEnemyId = null;
      }
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('TIKBALANG - HAGIS-SANGA: ${result.message}');
  }

  void _beginFlashFloodTargeting() {
    final selectedId = _selectedActiveBeingId;
    final sirena =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (sirena == null || sirena.kind != SuroyPlayerBeingKind.sirena) {
      _blocked('Select Sirena to use Flash Flood.');
      return;
    }
    if (!_canPlayerAttackAction(sirena.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('SIRENA already used its ATTACK action this round.'));
      return;
    }
    if (_sirenaSkillState.hasActiveFlashFlood(sirena.runtimeId)) {
      _blocked('FLASH FLOOD - Sirena already has an active field.');
      return;
    }

    setState(() {
      _flashFloodTargetMode = !_flashFloodTargetMode;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
      _beingMoveMode = false;
    });
  }

  Future<void> _placeFlashFloodAt(int targetHex) async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final sirena =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (sirena == null || sirena.kind != SuroyPlayerBeingKind.sirena) {
      _blocked('Select Sirena to use Flash Flood.');
      return;
    }
    if (!_canPlayerAttackAction(sirena.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('SIRENA already used its ATTACK action this round.'));
      return;
    }

    final result = _activeSirenaSkillRuntime.useFlashFlood(
      attacker: sirena,
      skillState: _sirenaSkillState,
      targetHex: targetHex,
      accessibleHexes: _currentAccessibleHexes,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    final reveal =
        const SuroyCrossBeingInteractionRuntime().resolveFlashFloodReveal(
      partyState: _playerParty,
      aswangState: _aswangSkillState,
      floodHexes: result.affectedHexes,
    );

    setState(() {
      _sirenaSkillState = result.skillState;
      _aswangSkillState = reveal.aswangState;
      _consumePlayerAttackAction(sirena.runtimeId);
      _flashFloodTargetMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked(
      'SIRENA - FLASH FLOOD: ${result.message}'
      '${reveal.revealedBeingIds.isNotEmpty ? " BALAT-KAYO revealed." : ""}',
    );
  }

  Future<void> _useLuringSong() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final sirena =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (sirena == null || sirena.kind != SuroyPlayerBeingKind.sirena) {
      _blocked('Select Sirena to use Luring Song.');
      return;
    }
    if (!_canPlayerAttackAction(sirena.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('SIRENA already used its ATTACK action this round.'));
      return;
    }

    final targetId = _selectedActiveGabaEnemyId;
    if (targetId == null) {
      _blocked('Select a GABA Being target first.');
      return;
    }

    final result = _activeSirenaSkillRuntime.useLuringSong(
      attacker: sirena,
      pveState: _pveState,
      skillState: _sirenaSkillState,
      targetId: targetId,
      round: _combatTurn.round,
      accessibleHexes: _currentAccessibleHexes,
      alliedOccupiedHexes: _activeAlliedHexes,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveState = result.pveState;
      _sirenaSkillState = result.skillState;
      _consumePlayerAttackAction(sirena.runtimeId);
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('SIRENA - LURING SONG: ${result.message}');
  }
  void _beginPunsoTargeting() {
    final selectedId = _selectedActiveBeingId;
    final duwende =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (duwende == null ||
        duwende.kind != SuroyPlayerBeingKind.duwende) {
      _blocked('Select Duwende to use Punso.');
      return;
    }
    if (!_canPlayerAttackAction(duwende.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('DUWENDE already used its ATTACK action this round.'));
      return;
    }
    if (_duwendeSkillState.isPunsoOnCooldown(
      duwende.runtimeId,
      _combatTurn.round,
    )) {
      _blocked(
        'PUNSO unavailable until ROUND '
        '${_duwendeSkillState.punsoReadyRound(duwende.runtimeId)}.',
      );
      return;
    }

    setState(() {
      _punsoTargetMode = !_punsoTargetMode;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
      _beingMoveMode = false;
    });
  }

  Future<void> _placePunsoAt(int targetHex) async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final duwende =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (duwende == null ||
        duwende.kind != SuroyPlayerBeingKind.duwende) {
      _blocked('Select Duwende to use Punso.');
      return;
    }
    if (!_canPlayerAttackAction(duwende.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('DUWENDE already used its ATTACK action this round.'));
      return;
    }

    final result = _activeDuwendeSkillRuntime.usePunso(
      attacker: duwende,
      pveState: _pveState,
      statusState: _pveStatusState,
      skillState: _duwendeSkillState,
      targetHex: targetHex,
      round: _combatTurn.round,
      accessibleHexes: _currentAccessibleHexes,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveStatusState = result.statusState;

      _duwendeSkillState = result.skillState;
      _consumePlayerAttackAction(duwende.runtimeId);
      _punsoTargetMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('DUWENDE - PUNSO: ${result.message}');
  }

  Future<void> _useTabiTabiPo() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final duwende =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (duwende == null ||
        duwende.kind != SuroyPlayerBeingKind.duwende) {
      _blocked('Select Duwende to use Tabi-Tabi Po.');
      return;
    }
    if (!_canPlayerAttackAction(duwende.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('DUWENDE already used its ATTACK action this round.'));
      return;
    }

    final result = _activeDuwendeSkillRuntime.useTabiTabiPo(
      attacker: duwende,
      partyState: _playerParty,
      skillState: _duwendeSkillState,
      round: _combatTurn.round,
      adjacency: _adjacency,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _duwendeSkillState = result.skillState;
      _consumePlayerAttackAction(duwende.runtimeId);
      _beingMoveMode = false;
      _punsoTargetMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('DUWENDE - TABI-TABI PO: ${result.message}');
  }
  Future<void> _usePagaspas() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null ||
        attacker.kind != SuroyPlayerBeingKind.manananggal) {
      _blocked('Select Manananggal to use Pagaspas.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('MANANANGGAL already used its ATTACK action this round.'));
      return;
    }

    final result =
        _activeManananggalSkillRuntime.usePagaspas(
      attacker: attacker,
      pveState: _pveState,
      skillState: _manananggalSkillState,
      round: _combatTurn.round,
      accessibleHexes: _currentAccessibleHexes,
      alliedOccupiedHexes: _activeAlliedHexes,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    final terrain =
        const SuroyCrossBeingInteractionRuntime().resolvePagaspasTerrain(
      kapreState: _kapreSkillState,
      sirenaState: _sirenaSkillState,
      dispersion: result.dispersion,
    );

    setState(() {
      _pveState = result.pveState;
      _manananggalSkillState = result.skillState;
      _kapreSkillState = terrain.kapreState;
      _sirenaSkillState = terrain.sirenaState;
      _consumePlayerAttackAction(attacker.runtimeId);
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );

    _blocked(
      'MANANANGGAL - PAGASPAS: ${result.message}'
      '${terrain.usokDispersed ? " USOK dispersed." : ""}'
      '${terrain.flashFloodDispersed ? " FLASH FLOOD dispersed." : ""}',
    );
  }
  Future<void> _useHagupit() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null ||
        attacker.kind != SuroyPlayerBeingKind.manananggal) {
      _blocked('Select Manananggal to use Hagupit.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('MANANANGGAL already used its ATTACK action this round.'));
      return;
    }

    final targetId = _selectedActiveGabaEnemyId;
    if (targetId == null) {
      _blocked('Select a GABA Being target first.');
      return;
    }

    final result =
        _activeManananggalSkillRuntime.useHagupit(
      attacker: attacker,
      pveState: _pveState,
      targetId: targetId,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveState = result.pveState;
      _consumePlayerAttackAction(attacker.runtimeId);
      if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
        _selectedGabaEnemyId = null;
      }
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('MANANANGGAL - HAGUPIT: ${result.message}');
  }
  Future<void> _useTikTik() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null || attacker.kind != SuroyPlayerBeingKind.aswang) {
      _blocked('Select Aswang to use Tik-tik.');
      return;
    }

    if (_aswangSkillState.isBalatKayoActive(attacker.runtimeId)) {
      _blocked('BALAT-KAYO prevents voluntary attacks.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('ASWANG already used its ATTACK action this round.'));
      return;
    }

    final targetId = _selectedActiveGabaEnemyId;
    if (targetId == null) {
      _blocked('Select a GABA Being target first.');
      return;
    }

    final result = _activeAswangSkillRuntime.useTikTik(
      attacker: attacker,
      partyState: _playerParty,
      pveState: _pveState,
      targetId: targetId,
      amoyDugoAffinityActive:
          _selectedAswangAmoyDugoActive,
    );

    _traceQaRuntime(
      'attackResult',
      attackId: 'aswang_pounce',
      attacker: attacker,
      targetId: targetId,
      range: SuroyAswangSkillContract.tikTikRange,
      resultKind: result.kind.name,
      message: result.message,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveState = result.pveState;
      _playerParty = result.partyState;
      _consumePlayerAttackAction(attacker.runtimeId);
      if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
        _selectedGabaEnemyId = null;
      }
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: true,
    );
    _blocked('ASWANG - TIK-TIK: ${result.message}');
  }

  Future<void> _useBalatKayo() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final aswang =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (aswang == null || aswang.kind != SuroyPlayerBeingKind.aswang) {
      _blocked('Select Aswang to use Balat-Kayo.');
      return;
    }

    if (!_canPlayerAttackAction(aswang.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('ASWANG already used its ATTACK action this round.'));
      return;
    }

    final result = _activeAswangSkillRuntime.useBalatKayo(
      aswang: aswang,
      skillState: _aswangSkillState,
      round: _combatTurn.round,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _aswangSkillState = result.skillState;
      _consumePlayerAttackAction(aswang.runtimeId);
      _beingMoveMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('ASWANG - BALAT-KAYO: ${result.message}');
  }

  Future<void> _useTaeThrow() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null || attacker.kind != SuroyPlayerBeingKind.tiyanak) {
      _blocked('Select Tiyanak to use Tae Throw.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('TIYANAK already used its ATTACK action this round.'));
      return;
    }

    final targetId = _selectedActiveGabaEnemyId;
    if (targetId == null) {
      _blocked('Select a GABA Being target first.');
      return;
    }

    final result = const SuroyTiyanakSkillRuntime().useTaeThrow(
      attacker: attacker,
      pveState: _pveState,
      statusState: _pveStatusState,
      targetId: targetId,
    );

    if (!result.applied) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveStatusState = result.statusState;
      _consumePlayerAttackAction(attacker.runtimeId);
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked('TIYANAK - TAE THROW: ${result.message}');
  }


  Future<void> _useBakho() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    final selectedId = _selectedActiveBeingId;
    final tiyanak =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (tiyanak == null || tiyanak.kind != SuroyPlayerBeingKind.tiyanak) {
      _blocked('Select Tiyanak to use Bakho.');
      return;
    }

    if (!_canPlayerAttackAction(tiyanak.runtimeId)) {
      _blocked(_playerActionUnavailableMessage('TIYANAK already used its ATTACK action this round.'));
      return;
    }

    final zone = const SuroyTiyanakSkillRuntime().bakhoZone(
      tiyanak: tiyanak,
      adjacency: _adjacency,
    );

    if (zone.isEmpty) {
      _blocked('Bakho could not establish a mobility zone.');
      return;
    }

    setState(() {
      _bakhoMobilityHexes = Set<int>.unmodifiable(zone);
      _consumePlayerAttackAction(tiyanak.runtimeId);
      _beingMoveMode = false;
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );

    _blocked(
      'TIYANAK - BAKHO: allied Beings may MOVE within Tiyanak radius-1 zone this round.',
    );
  }

  Future<void> _attackNearestGaba() async {
    if (_canonicalDavaoAttackCommitInProgress) {
      _blocked('Finishing the previous attack save.');
      return;
    }
    if (_pveState.activeEnemies.isEmpty) {
      _blocked('No active GABA Being to attack.');
      return;
    }

    final selectedId = _selectedActiveBeingId;
    final attacker =
        selectedId == null ? null : _playerParty.beings[selectedId];

    if (attacker == null || !attacker.isActive) {
      _blocked('No active allied Being can attack.');
      return;
    }

    if (_isEndgameCombat && attacker.kind == SuroyPlayerBeingKind.kapre) {
      _blocked('KAPRE is allied AI and cannot receive player commands.');
      return;
    }

    if (_aswangSkillState.isBalatKayoActive(attacker.runtimeId)) {
      _blocked('BALAT-KAYO prevents voluntary attacks.');
      return;
    }

    if (!_canPlayerAttackAction(attacker.runtimeId)) {
      _blocked('${attacker.kind.name.toUpperCase()} already attacked this round.');
      return;
    }

    final targetId = _selectedActiveGabaEnemyId;
    if (targetId == null) {
      _blocked('Select a GABA Being target first.');
      return;
    }

    if (attacker.kind == SuroyPlayerBeingKind.tiyanak) {
      final result = const SuroyTiyanakSkillRuntime().useKagat(
        attacker: attacker,
        pveState: _pveState,
        targetId: targetId,
      );

      if (!result.applied) {
        _blocked(result.message);
        return;
      }

      setState(() {
        _pveState = result.pveState;
        _consumePlayerAttackAction(attacker.runtimeId);
        if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
          _selectedGabaEnemyId = null;
        }
      });
      await _commitCompletedCanonicalDavaoPlayerAttack(
        preserveExistingPartySave: false,
      );
      _blocked('TIYANAK - KAGAT: ${result.message}');
      return;
    }
    if (attacker.kind == SuroyPlayerBeingKind.sirena) {
      final result = _activeSirenaSkillRuntime.useBuntotHampas(
        attacker: attacker,
        pveState: _pveState,
        targetId: targetId,
      );

      if (!result.applied) {
        _blocked(result.message);
        return;
      }

      setState(() {
        _pveState = result.pveState;
        _consumePlayerAttackAction(attacker.runtimeId);
        if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
          _selectedGabaEnemyId = null;
        }
      });
      await _commitCompletedCanonicalDavaoPlayerAttack(
        preserveExistingPartySave: false,
      );
      _blocked('SIRENA - BUNTOT-HAMPAS: ${result.message}');
      return;
    }
    if (attacker.kind == SuroyPlayerBeingKind.duwende) {
      final result = _activeDuwendeSkillRuntime.usePitikBato(
        attacker: attacker,
        pveState: _pveState,
        targetId: targetId,
        villageOrForestAffinityActive:
            SuroyBook1HexAffinityRegistry.hasVillageOrForest(
          mapId: widget.mapId,
          hex: attacker.hex,
        ),
      );

      if (!result.applied) {
        _blocked(result.message);
        return;
      }

      setState(() {
        _pveState = result.pveState;
        _consumePlayerAttackAction(attacker.runtimeId);
        if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
          _selectedGabaEnemyId = null;
        }
      });
      await _commitCompletedCanonicalDavaoPlayerAttack(
        preserveExistingPartySave: false,
      );
      _blocked('DUWENDE - PITIK-BATO: ${result.message}');
      return;
    }
    if (attacker.kind == SuroyPlayerBeingKind.manananggal) {
      final result =
          _activeManananggalSkillRuntime.useDagit(
        attacker: attacker,
        pveState: _pveState,
        targetId: targetId,
      );

      if (!result.applied) {
        _blocked(result.message);
        return;
      }

      setState(() {
        _pveState = result.pveState;
        _consumePlayerAttackAction(attacker.runtimeId);
        if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
          _selectedGabaEnemyId = null;
        }
      });
      await _commitCompletedCanonicalDavaoPlayerAttack(
        preserveExistingPartySave: false,
      );
      _blocked('MANANANGGAL - DAGIT: ${result.message}');
      return;
    }
    if (attacker.kind == SuroyPlayerBeingKind.kapre) {
      final result = _activeKapreSkillRuntime.useHampas(
        attacker: attacker,
        pveState: _pveState,
        targetId: targetId,
      );

      if (!result.applied) {
        _blocked(result.message);
        return;
      }

      setState(() {
        _pveState = result.pveState;
        _consumePlayerAttackAction(attacker.runtimeId);
        if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
          _selectedGabaEnemyId = null;
        }
      });
      await _commitCompletedCanonicalDavaoPlayerAttack(
        preserveExistingPartySave: false,
      );
      _blocked('KAPRE - HAMPAS: ${result.message}');
      return;
    }

    if (attacker.kind == SuroyPlayerBeingKind.tikbalang) {
      final targetBeforeSipa = _pveState.enemies[targetId]!;
      final result = _activeTikbalangSkillRuntime.useSipa(
        attacker: attacker,
        pveState: _pveState,
        skillState: _tikbalangSkillState,
        targetId: targetId,
        accessibleHexes: _currentAccessibleHexes,
        alliedOccupiedHexes: _activeAlliedHexes,
        forestAffinityActive:
            SuroyBook1HexAffinityRegistry.hasForest(
          mapId: widget.mapId,
          hex: attacker.hex,
        ),
        targetForcedMovementImmune:
            targetBeforeSipa.being == SuroyGabaBeingKind.kapre &&
                SuroyBook1HexAffinityRegistry.hasForest(
                  mapId: widget.mapId,
                  hex: targetBeforeSipa.hex,
                ),
        round: _combatTurn.round,
      );

      if (!result.applied) {
        _blocked(result.message);
        return;
      }

      setState(() {
        if (result.pushDestination != null) {
          _gabaMoveFromHexById[targetId] = targetBeforeSipa.hex;
          _gabaMoveSerialById[targetId] = ++_gabaVisualEventSerial;
        }
        _pveState = result.pveState;
        _consumePlayerAttackAction(attacker.runtimeId);
        if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
          _selectedGabaEnemyId = null;
        }
      });
      await _commitCompletedCanonicalDavaoPlayerAttack(
        preserveExistingPartySave: false,
      );
      _blocked('TIKBALANG - SIPA: ${result.message}');
      return;
    }

    final result = _activePlayerBeingCombatRuntime.attack(
      attacker: attacker,
      pveState: _pveState,
      targetId: targetId,
      aswangAmoyDugoAffinityActive:
          attacker.kind == SuroyPlayerBeingKind.aswang &&
              SuroyBook1HexAffinityRegistry.hasVillageOrForest(
                mapId: widget.mapId,
                hex: attacker.hex,
              ),
    );

    if (result.kind == SuroyPveCombatActionKind.invalidTarget) {
      _blocked(result.message);
      return;
    }

    setState(() {
      _pveState = result.pveState;
      _consumePlayerAttackAction(attacker.runtimeId);
      if (!(_pveState.enemies[targetId]?.isActive ?? false)) {
        _selectedGabaEnemyId = null;
      }
    });
    await _commitCompletedCanonicalDavaoPlayerAttack(
      preserveExistingPartySave: false,
    );
    _blocked(
      '${attacker.kind.name.toUpperCase()} - ${result.attackName}: ${result.message}',
    );
  }


  void _showTransientAlliedDamageFeedback(
    Map<String, int> damageByBeingId,
  ) {
    if (damageByBeingId.isEmpty || !mounted) return;

    setState(() {
      for (final entry in damageByBeingId.entries) {
        final serial =
            (_alliedDamageFeedbackSerialByBeingId[entry.key] ?? 0) + 1;
        _alliedDamageFeedbackSerialByBeingId[entry.key] = serial;
        _alliedReceivedDamageByBeingId[entry.key] = entry.value;
        _alliedRecoilPulseByBeingId[entry.key] =
            (_alliedRecoilPulseByBeingId[entry.key] ?? 0) + 1;

        Future<void>.delayed(const Duration(milliseconds: 850), () {
          if (!mounted) return;
          if (_alliedDamageFeedbackSerialByBeingId[entry.key] != serial) {
            return;
          }
          setState(() {
            if (_alliedDamageFeedbackSerialByBeingId[entry.key] != serial) {
              return;
            }
            _alliedReceivedDamageByBeingId.remove(entry.key);
            _alliedDamageFeedbackSerialByBeingId.remove(entry.key);
          });
        });
      }
    });
  }

  Set<String> _bakhoConcealedSpawnIds = const <String>{};
  Map<String, int> _bakhoCryHexByBoss = const <String, int>{};

  // K50: presentation only. Reached summons/once-only state are already part
  // of the completed round; reopening never replays this local visual delay.
  void _revealBakhoAfterCry() {
    if (_bakhoConcealedSpawnIds.isEmpty) return;
    if (MediaQuery.maybeOf(context)?.disableAnimations ?? false) {
      setState(() {
        _bakhoConcealedSpawnIds = const <String>{};
        _bakhoCryHexByBoss = const <String, int>{};
      });
      return;
    }
    final pending = _bakhoConcealedSpawnIds;
    final duration = bossTiyanakAnimation.tiyanakAnimationContracts[
        bossTiyanakAnimation.TiyanakAnimationState.cry]!.duration;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Future<void>.delayed(duration, () {
        if (!mounted || !identical(pending, _bakhoConcealedSpawnIds)) return;
        setState(() {
        _bakhoConcealedSpawnIds = const <String>{};
        _bakhoCryHexByBoss = const <String, int>{};
      });
      });
    });
  }

  void _runGabaTurn() {
    if (_bakhoConcealedSpawnIds.isNotEmpty) return;
    if (_pveState.activeEnemies.isEmpty && _pveState.activeBook1Bosses.isEmpty) {
      _blocked('No active GABA Being.');
      return;
    }

    if (_playerParty.activeBeings.isEmpty) {
      _blocked('No active allied Being remains.');
      return;
    }

    if (_combatTurn.phase != SuroyPveTurnPhase.player) {
      _blocked('GABA turn is already resolving.');
      return;
    }

    _combatTurn = _combatTurn.beginGabaPhase();

    // M76.24: an allied-AI Kapre makes one tactical choice before the hostile
    // phase. It first tries the existing Usok skill when a legal 7-hex cloud
    // can suppress at least one ranged GABA that can currently attack Kapre.
    // Otherwise it falls back to the existing automatic Hampas behavior.
    // Outside endgame Kapre remains player-controlled. No player action is
    // consumed by either allied-AI choice.
    var pveForGabaTurn = _pveState;
    var partyForGabaTurn = _playerParty;
    var kapreSkillForGabaTurn = _kapreSkillState;
    var bossSkillForGabaTurn = _book1BossSkillState;
    String? bossPagaspasRuntimeId;
    SuroyBook1BossPagaspasResult? bossPagaspasResult;
    String? bossNormalAttackRuntimeId;
    String? bossMoveRuntimeId;
    int? bossMoveFromHex;
    SuroyBook1BossNormalAttackResult? bossNormalAttackResult;
    String? bossSirenaRuntimeId;
    SuroySirenaBossAction? bossSirenaAction;
    String? alliedAiKapreId;
    String? alliedAiKapreAttackId;
    var alliedAiKapreMoved = false;
    if (_isEndgameCombat) {
      final alliedKapres = partyForGabaTurn.activeBeings
          .where((being) => being.kind == SuroyPlayerBeingKind.kapre)
          .toList()
        ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));
      if (alliedKapres.isNotEmpty) {
        var kapre = alliedKapres.first;

        // M76.26: allied-AI Kapre may reposition once using only Kapre's
        // established basic Dula-parity MOVE legality. No special mobility,
        // forced movement or player action is consumed. Evaluate the current
        // hex first, so exact strategic ties keep Kapre in place.
        final enemyHexes = <int>{
          ...pveForGabaTurn.activeEnemies.map((enemy) => enemy.hex),
          ..._davaoTiyanakOccupiedHexes,
          ..._biringanManananggalOccupiedHexes,
          ..._siquijorSirenaOccupiedHexes,
        };
        final alliedOccupied = <int>{
          for (final being in partyForGabaTurn.activeBeings)
            if (being.runtimeId != kapre.runtimeId) ...being.occupiedHexes,
        };
        final occupied = <int>{...alliedOccupied, ...enemyHexes};
        final legalKapreMoves = SuroyDulaGameplayParity.legalMovementHexes(
          being: kapre,
          adjacency: _adjacency,
          occupiedHexes: occupied,
          enemyHexes: enemyHexes,
        )
            .where((hex) => _activeProfile.canEnter(hex, _activeStoryFlags))
            .toList()
          ..sort();
        final candidateHexes = <int>[
          kapre.hex,
          for (final hex in legalKapreMoves)
            if (hex != kapre.hex) hex,
        ];

        var bestMoveHex = kapre.hex;
        var bestUnsuppressedRangedThreats = 1 << 20;
        var bestHealingCoverage = -1;
        var bestUsokCoverage = -1;
        var bestHampasTargets = -1;

        for (final candidateHex in candidateHexes) {
          final candidateKapre = candidateHex == kapre.hex
              ? kapre
              : kapre.copyWith(hex: candidateHex);
          final rangedThreats = pveForGabaTurn.activeEnemies.where((enemy) {
            final stats = SuroyPveBeingStatsCatalog.forBeing(enemy.being);
            return stats.attackBand != SuroyPveAttackBand.melee &&
                _activePveCombatRules.hexDistance3x10(
                      enemy.hex,
                      candidateHex,
                    ) <=
                    stats.attackRange;
          }).toList();

          var usokCoverage = 0;
          if (!kapreSkillForGabaTurn.hasActiveUsok && rangedThreats.isNotEmpty) {
            for (var centerHex = 0; centerHex < _hexCount; centerHex++) {
              final candidateUsok = _activeKapreSkillRuntime.useUsok(
                attacker: candidateKapre,
                skillState: kapreSkillForGabaTurn,
                targetHex: centerHex,
              );
              if (!candidateUsok.applied) continue;
              final covered = rangedThreats
                  .where((enemy) => candidateUsok.hexes.contains(enemy.hex))
                  .length;
              if (covered > usokCoverage) usokCoverage = covered;
            }
          }

          final unsuppressedRangedThreats =
              rangedThreats.length - usokCoverage;
          final healingHexes = <int>{
            candidateHex,
            ...(_adjacency[candidateHex] ?? const <int>{}),
          };
          final healingCoverage = partyForGabaTurn.activeBeings
              .where(
                (being) =>
                    being.runtimeId != kapre.runtimeId &&
                    being.occupiedHexes.any(healingHexes.contains),
              )
              .length;
          final hampasTargets = pveForGabaTurn.activeEnemies
              .where(
                (enemy) =>
                    _activePveCombatRules.hexDistance3x10(
                      candidateHex,
                      enemy.hex,
                    ) <=
                    1,
              )
              .length;

          final better =
              unsuppressedRangedThreats < bestUnsuppressedRangedThreats ||
                  (unsuppressedRangedThreats ==
                          bestUnsuppressedRangedThreats &&
                      (healingCoverage > bestHealingCoverage ||
                          (healingCoverage == bestHealingCoverage &&
                              (usokCoverage > bestUsokCoverage ||
                                  (usokCoverage == bestUsokCoverage &&
                                      hampasTargets > bestHampasTargets)))));
          if (!better) continue;
          bestMoveHex = candidateHex;
          bestUnsuppressedRangedThreats = unsuppressedRangedThreats;
          bestHealingCoverage = healingCoverage;
          bestUsokCoverage = usokCoverage;
          bestHampasTargets = hampasTargets;
        }

        if (bestMoveHex != kapre.hex) {
          kapre = kapre.copyWith(hex: bestMoveHex);
          partyForGabaTurn = SuroyPlayerPartyState(
            beings: <String, SuroyPlayerBeing>{
              ...partyForGabaTurn.beings,
              kapre.runtimeId: kapre,
            },
          );
          alliedAiKapreMoved = true;
        }

        var usedUsok = false;

        if (!kapreSkillForGabaTurn.hasActiveUsok) {
          final rangedThreats = pveForGabaTurn.activeEnemies.where((enemy) {
            final stats = SuroyPveBeingStatsCatalog.forBeing(enemy.being);
            return stats.attackBand != SuroyPveAttackBand.melee &&
                _activePveCombatRules.hexDistance3x10(
                      enemy.hex,
                      kapre.hex,
                    ) <=
                    stats.attackRange;
          }).toList()
            ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));

          SuroyKapreUsokResult? bestUsok;
          var bestCoveredThreats = 0;
          for (var centerHex = 0; centerHex < _hexCount; centerHex++) {
            final candidate = _activeKapreSkillRuntime.useUsok(
              attacker: kapre,
              skillState: kapreSkillForGabaTurn,
              targetHex: centerHex,
            );
            if (!candidate.applied) continue;
            final coveredThreats = rangedThreats
                .where((enemy) => candidate.hexes.contains(enemy.hex))
                .length;
            if (coveredThreats > bestCoveredThreats) {
              bestCoveredThreats = coveredThreats;
              bestUsok = candidate;
            }
          }

          if (bestUsok != null && bestCoveredThreats > 0) {
            kapreSkillForGabaTurn = bestUsok.skillState;
            alliedAiKapreId = kapre.runtimeId;
            alliedAiKapreAttackId = 'kapre_smoke_burst';
            usedUsok = true;
          }
        }

        if (!usedUsok) {
          final legalTargets = pveForGabaTurn.activeEnemies
              .where(
                (enemy) =>
                    _activePveCombatRules.hexDistance3x10(
                      kapre.hex,
                      enemy.hex,
                    ) <=
                    1,
              )
              .toList()
            ..sort((a, b) {
              final distanceCompare = _activePveCombatRules
                  .hexDistance3x10(kapre.hex, a.hex)
                  .compareTo(
                    _activePveCombatRules.hexDistance3x10(
                      kapre.hex,
                      b.hex,
                    ),
                  );
              if (distanceCompare != 0) return distanceCompare;
              return a.runtimeId.compareTo(b.runtimeId);
            });
          if (legalTargets.isNotEmpty) {
            final kapreAttack = _activeKapreSkillRuntime.useHampas(
              attacker: kapre,
              pveState: pveForGabaTurn,
              targetId: legalTargets.first.runtimeId,
            );
            if (kapreAttack.applied &&
                kapreAttack.damageByEnemyId.values
                    .any((damage) => damage > 0)) {
              pveForGabaTurn = kapreAttack.pveState;
              alliedAiKapreId = kapre.runtimeId;
              alliedAiKapreAttackId = 'kapre_heavy_strike';
            }
          }
        }
      }
    }

    // K49: five shared actions, not five full enemy sweeps. Ordinary and
    // separate boss identities share one fair queue. Replay/default engine calls
    // retain their existing single sweep; this Court owns the endgame budget.
    var nextParty = partyForGabaTurn;
    var nextDuwendeSkillState = _duwendeSkillState;
    var tikbalangForGabaTurn = _tikbalangSkillState;
    var actualPlayerDamage = 0;
    var shieldBlockedDamage = 0;
    final actuallyDamagedBeingIds = <String>{};
    final actualDamageByBeingId = <String, int>{};
    final allGabaActions = <SuroyPveEnemyTurnAction>[];
    final allMovedEnemyIds = <String>{};
    final allSuppressedEnemyIds = <String>{};
    final phaseActors = <String>{
      for (final enemy in pveForGabaTurn.activeEnemies) enemy.runtimeId,
      for (final boss in pveForGabaTurn.activeBook1Bosses)
        if (!boss.isLowerBody &&
            (boss.boss == SuroyBook1EndgameBoss.tiyanak ||
             boss.boss == SuroyBook1EndgameBoss.manananggal ||
             boss.boss == SuroyBook1EndgameBoss.sirena)) boss.runtimeId,
    };
    final budget = SuroyGabaActionBudget(phaseActors, round: _combatTurn.round);
    final bossPhaseUsage = SuroyBook1BossPhaseUsage();
    var phaseStatus = _pveStatusState;
    if (_usesSiquijorSirenaBossRound) {
      final encounter = bossSkillForGabaTurn.sirenaEncounterByBoss[
        SuroyBook1SiquijorSirenaProgression.runtimeId
      ];
      if (encounter != null) {
        bossSkillForGabaTurn = bossSkillForGabaTurn.withSirenaEncounter(
          SuroyBook1SiquijorSirenaProgression.runtimeId,
          SuroySirenaBossEncounterState(
            pattern: encounter.pattern,
            completedPlayerTurns: encounter.completedPlayerTurns + 1,
            balanceRevision: encounter.balanceRevision,
          ),
        );
      }
    }
    var legacySweepDone = false;
    String? bakhoBossId;
    int? bakhoOriginHex;
    var bakhoSpawnedIds = const <String>{};
    while (partyForGabaTurn.activeBeings.isNotEmpty) {
      final actingId = _isEndgameCombat ? budget.nextActor() : null;
      if (_isEndgameCombat && actingId == null) break;
      if (!_isEndgameCombat && legacySweepDone) break;
      legacySweepDone = true;
      var bossActed = false;
      final actingBoss = pveForGabaTurn.book1Bosses[actingId];
      if (_isEndgameCombat &&
          actingBoss != null &&
          bossPhaseUsage.activationComplete(actingBoss.runtimeId)) {
        // An authored boss may move once and then attack/skill once. Once its
        // attack slot is spent, it cannot recycle through the shared five
        // hostile actions. Ordinary GABA continue using the remaining pool.
        budget.complete(acted: false);
        continue;
      }
      if (_isEndgameCombat && actingBoss != null &&
          actingBoss.boss == SuroyBook1EndgameBoss.tiyanak &&
          bossPhaseUsage.canAttack(actingBoss.runtimeId)) {
        final bakho = const SuroyBook1TiyanakBakhoRuntime().resolve(
          boss: actingBoss, state: pveForGabaTurn, party: partyForGabaTurn,
          skills: bossSkillForGabaTurn, statuses: _pveStatusState,
          difficulty: widget.encounterDifficulty,
          accessibleHexes: _currentAccessibleHexes.toSet(),
          reservedHexes: <int>{
            _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
          }, random: widget.bossSpawnRandom ?? math.Random());
        if (bakho.applied) {
          pveForGabaTurn = bakho.state;
          bossSkillForGabaTurn = bakho.skills;
          bakhoBossId = actingBoss.runtimeId;
          bakhoOriginHex = actingBoss.hex;
          bakhoSpawnedIds = bakho.spawnedIds;
          // phaseActors was captured before summoning: reinforcements cannot
          // spend actions until next hostile phase. The boss spends one here.
          bossPhaseUsage.recordAttack(actingBoss.runtimeId);
          budget.complete(acted: true);
          continue;
        }
      }
      if (_isEndgameCombat && actingBoss != null &&
          actingBoss.boss == SuroyBook1EndgameBoss.sirena) {
        final encounter = bossSkillForGabaTurn.sirenaEncounterByBoss[
          actingBoss.runtimeId
        ];
        if (encounter != null) {
          final shieldBefore = nextDuwendeSkillState
              .tabiTabiShieldByBeingId.values
              .fold<int>(0, (sum, value) => sum + value);
          final sirena = const SuroySirenaBossCombat().resolve(
            boss: actingBoss,
            pattern: encounter.pattern,
            party: partyForGabaTurn,
            shields: nextDuwendeSkillState,
            statuses: phaseStatus,
            accessibleHexes: _currentAccessibleHexes.toSet(),
            waterHexes: bossPhaseUsage.canMove(actingBoss.runtimeId)
                ? _activeSirenaWaterHexes
                : const <int>{},
            otherOccupiedHexes: <int>{
              _bookState.forMap(widget.mapId).currentHex ??
                  _definition.startHex,
              for (final enemy in pveForGabaTurn.activeEnemies) enemy.hex,
              for (final otherBoss in pveForGabaTurn.activeBook1Bosses)
                if (otherBoss.runtimeId != actingBoss.runtimeId) otherBoss.hex,
            },
            targetableBeingIds: <String>{
              for (final being in partyForGabaTurn.activeBeings)
                if (!_aswangSkillState.isBalatKayoActive(being.runtimeId))
                  being.runtimeId,
            },
            round: _combatTurn.round,
            completedPlayerTurns: encounter.completedPlayerTurns,
            difficulty: encounter.pattern.difficulty,
          );
          bossSkillForGabaTurn = bossSkillForGabaTurn.withSirenaEncounter(
            actingBoss.runtimeId,
            SuroySirenaBossEncounterState(
              pattern: sirena.pattern,
              completedPlayerTurns: encounter.completedPlayerTurns,
              balanceRevision: encounter.balanceRevision,
            ),
          );
          if (sirena.actionCost > 0) {
            pveForGabaTurn = SuroyPveRuntimeState(
              enemies: pveForGabaTurn.enemies,
              book1Bosses: Map.unmodifiable({
                ...pveForGabaTurn.book1Bosses,
                actingBoss.runtimeId: sirena.boss,
              }),
              waves: pveForGabaTurn.waves,
              completedWaveIds: pveForGabaTurn.completedWaveIds,
              nextRuntimeOrdinal: pveForGabaTurn.nextRuntimeOrdinal,
            );
            partyForGabaTurn = sirena.party;
            // Sirena commits through the early-continue path below. Keep the
            // final round/healing snapshot in sync even when no ordinary GABA
            // acts afterward to copy the working party into nextParty.
            nextParty = partyForGabaTurn;
            nextDuwendeSkillState = sirena.shields;
            final shieldAfter = nextDuwendeSkillState
                .tabiTabiShieldByBeingId.values
                .fold<int>(0, (sum, value) => sum + value);
            if (shieldBefore > shieldAfter) {
              shieldBlockedDamage += shieldBefore - shieldAfter;
            }
            for (final entry in sirena.damage.entries) {
              if (entry.value <= 0) continue;
              actualPlayerDamage += entry.value;
              actuallyDamagedBeingIds.add(entry.key);
              actualDamageByBeingId[entry.key] =
                  (actualDamageByBeingId[entry.key] ?? 0) + entry.value;
            }
            bossSirenaRuntimeId = actingBoss.runtimeId;
            bossSirenaAction = sirena.action;
            if (sirena.action == SuroySirenaBossAction.waterTravel &&
                sirena.boss.hex != actingBoss.hex) {
              bossPhaseUsage.recordMove(actingBoss.runtimeId);
              bossMoveRuntimeId = actingBoss.runtimeId;
              bossMoveFromHex ??= actingBoss.hex;
            } else {
              bossPhaseUsage.recordAttack(actingBoss.runtimeId);
            }
            budget.complete(acted: true);
            continue;
          }
        }
      }
    // M77.36D: authored Biringan Manananggal resolves Pagaspas on its real
    // Book 1 boss identity before ordinary GABA turns.
    if (_isEndgameCombat) {
      final bosses = pveForGabaTurn.activeBook1Bosses.toList()
        ..sort((a, b) => a.runtimeId.compareTo(b.runtimeId));
      for (final boss in bosses) {
        if (actingId != null && boss.runtimeId != actingId) continue;
        if (boss.boss != SuroyBook1EndgameBiringanProfile.boss || boss.isLowerBody) continue;
        final decision = _pveStatusState.attackDisabled(boss.runtimeId)
            ? const SuroyBook1BossActionDecision(kind: SuroyBook1BossActionKind.none)
            :
            const SuroyBook1BiringanBossActionPolicy().choose(
          boss: boss,
          skillState: bossSkillForGabaTurn,
          round: _combatTurn.round,
          partyState: partyForGabaTurn,
        );

        if (decision.kind == SuroyBook1BossActionKind.pagaspas) {
          final pagaspas =
              const SuroyBook1BossPagaspasRuntime().resolve(
            boss: boss,
            partyState: partyForGabaTurn,
            skillState: bossSkillForGabaTurn,
            round: _combatTurn.round,
            mapId: widget.mapId,
            accessibleHexes: _currentAccessibleHexes.toSet(),
            hostileOccupiedHexes: <int>{
              for (final enemy in pveForGabaTurn.activeEnemies) enemy.hex,
              for (final otherBoss in pveForGabaTurn.activeBook1Bosses)
                otherBoss.hex,
            },
          );
          if (pagaspas.applied) {
            partyForGabaTurn = pagaspas.partyState;
            bossSkillForGabaTurn = pagaspas.skillState;
            bossPhaseUsage.recordAttack(boss.runtimeId);
            bossActed = true;
            bossPagaspasRuntimeId = boss.runtimeId;
            bossPagaspasResult = pagaspas;
            break;
          }
        }

        final normalAttack =
            const SuroyBook1BossNormalAttackRuntime().resolve(
          decision: decision,
          partyState: partyForGabaTurn,
          shields: nextDuwendeSkillState,
          usokState: kapreSkillForGabaTurn,
          attackerHex: boss.hex,
        );
        if (normalAttack.suppressedByUsok) {
          allSuppressedEnemyIds.add(boss.runtimeId);
        }
        if (!normalAttack.applied) {
          if (_pveStatusState.movementDisabled(boss.runtimeId) ||
              !bossPhaseUsage.canMove(boss.runtimeId)) continue;
          final pursuit =
              const SuroyBook1BiringanBossPursuitRuntime().resolve(
            boss: boss,
            partyState: partyForGabaTurn,
            accessibleHexes: _currentAccessibleHexes.toSet(),
            occupiedHexes: <int>{
              for (final being in partyForGabaTurn.activeBeings)
                ...being.occupiedHexes,
              for (final enemy in pveForGabaTurn.activeEnemies) enemy.hex,
              for (final otherBoss in pveForGabaTurn.activeBook1Bosses)
                if (otherBoss.runtimeId != boss.runtimeId) otherBoss.hex,
            },
          );
          if (!pursuit.moved) continue;
          pveForGabaTurn =
              const SuroyBook1BiringanBossPursuitRuntime().applyMove(
            state: pveForGabaTurn,
            runtimeId: boss.runtimeId,
            destinationHex: pursuit.toHex,
          );
          bossPhaseUsage.recordMove(boss.runtimeId);
          bossActed = true;
          bossMoveRuntimeId = boss.runtimeId;
          bossMoveFromHex ??= pursuit.fromHex;
          break;
        }
        partyForGabaTurn = normalAttack.partyState;
        nextDuwendeSkillState = normalAttack.shields;
        shieldBlockedDamage += normalAttack.blockedDamage;
        bossPhaseUsage.recordAttack(boss.runtimeId);
        final bossTargetId = normalAttack.targetBeingId;
        if (bossTargetId != null && normalAttack.damageApplied > 0) {
          actualPlayerDamage += normalAttack.damageApplied;
          actuallyDamagedBeingIds.add(bossTargetId);
          actualDamageByBeingId[bossTargetId] =
              (actualDamageByBeingId[bossTargetId] ?? 0) + normalAttack.damageApplied;
        }
        bossActed = true;
        bossNormalAttackRuntimeId = boss.runtimeId;
        bossNormalAttackResult = normalAttack;
        break;
      }
    }
    // Use the same active Suroy combat-distance rules in both directions.
    // Endgame therefore uses the copied exact-hex Dula parity rules, while
    // ordinary Suroy keeps its existing SuroyPveCombatRules behavior.
    final stepResult = SuroyPveEnemyTurnEngine(
      rules: _activePveCombatRules,
    ).resolveAgainstTargets(
      state: pveForGabaTurn,
      resolveDavaoTiyanakBoss: _hasActiveDavaoTiyanak,
      actingEnemyId: actingId,
      advanceStatus: !_isEndgameCombat,
      targets: <SuroyPveEnemyTarget>[
        for (final being in partyForGabaTurn.activeBeings)
          if (!_aswangSkillState.isBalatKayoActive(being.runtimeId)) ...[
            SuroyPveEnemyTarget(
              runtimeId: '${being.runtimeId}::upper',
              damageRecipientId: being.runtimeId,
              hex: being.hex,
              hp: being.hp,
              rangedAttackPriority:
                  being.kind == SuroyPlayerBeingKind.kapre,
            ),
            if (being.hasSplitBody)
              SuroyPveEnemyTarget(
                runtimeId: '${being.runtimeId}::lower',
                damageRecipientId: being.runtimeId,
                hex: being.secondaryHex!,
                hp: being.hp,
                damageMultiplierPercent: 150,
              ),
          ],
      ],
      reservedHexes: <int>{
        for (final being in partyForGabaTurn.activeBeings)
          ...being.occupiedHexes,
        for (final boss in pveForGabaTurn.activeBook1Bosses) boss.hex,
      },
      accessibleHexes: actingBoss != null &&
              actingBoss.boss == SuroyBook1EndgameBoss.tiyanak &&
              !bossPhaseUsage.canMove(actingBoss.runtimeId)
          ? <int>[actingBoss.hex]
          : <int>[
              for (var hex = 0; hex < _hexCount; hex++)
                if (_activeProfile.canEnter(hex, _activeStoryFlags)) hex,
            ],
      statusState: _pveStatusState,
      randomizedMoveEnemyIds:
          tikbalangForGabaTurn.activePaikotEnemyIds,
      usokState: kapreSkillForGabaTurn,
      damagePercent: _activeCombatModifiers.gabaDamagePercent,
    );

    nextParty = partyForGabaTurn;

    for (final action in stepResult.actions) {
      final targetId = action.targetBeingId;
      if (targetId == null || action.damage <= 0) continue;

      final target = nextParty.beings[targetId];
      if (target == null || !target.isActive) continue;

      final absorption = nextDuwendeSkillState.absorbDamage(
        runtimeId: targetId,
        damage: action.damage,
      );
      nextDuwendeSkillState = absorption.state;
      shieldBlockedDamage += absorption.blockedDamage;

      if (absorption.damageAfterShield <= 0) continue;

      nextParty = const SuroyPlayerPartyRuntime().applyDamage(
        state: nextParty,
        runtimeId: targetId,
        damage: absorption.damageAfterShield,
      );
      actualPlayerDamage += absorption.damageAfterShield;
      actuallyDamagedBeingIds.add(targetId);
      actualDamageByBeingId[targetId] =
          (actualDamageByBeingId[targetId] ?? 0) + absorption.damageAfterShield;
    }

      pveForGabaTurn = stepResult.state;
      partyForGabaTurn = nextParty;
      phaseStatus = stepResult.statusState;
      allGabaActions.addAll(stepResult.actions);
      allMovedEnemyIds.addAll(stepResult.movedEnemyIds);
      allSuppressedEnemyIds.addAll(stepResult.usokSuppressedEnemyIds);
      if (_isEndgameCombat &&
          actingBoss != null &&
          actingBoss.boss == SuroyBook1EndgameBoss.tiyanak) {
        if (stepResult.actions.any(
          (action) => action.kind == SuroyPveEnemyTurnKind.attack,
        )) {
          bossPhaseUsage.recordAttack(actingBoss.runtimeId);
        } else if (stepResult.actions.any(
          (action) => action.kind == SuroyPveEnemyTurnKind.move,
        )) {
          bossPhaseUsage.recordMove(actingBoss.runtimeId);
        }
      }
      tikbalangForGabaTurn = tikbalangForGabaTurn
          .consumePaikotForMoves(stepResult.movedEnemyIds);
      if (_isEndgameCombat) {
        budget.complete(acted: bossActed || stepResult.actions.any(
          (action) => action.kind != SuroyPveEnemyTurnKind.none));
      }
      if (const SuroyStoryDefeat().defeatedCompanion(
        storyMode: widget.storyFacing && !widget.isEphemeralQa,
        phase: _campaign == null ? null :
            const SuroyBook1EndgamePhaseCatalog().phaseForCampaign(_campaign!),
        party: nextParty,
      ) != null) break;
    }
    if (_isEndgameCombat) {
      for (final actorId in phaseActors) {
        phaseStatus = phaseStatus.afterEnemyTurn(actorId);
      }
    }
    final result = SuroyPveEnemyTurnResult(
      state: pveForGabaTurn, actions: allGabaActions,
      totalPlayerDamage: actualPlayerDamage, statusState: phaseStatus,
      damageByBeingId: actualDamageByBeingId, movedEnemyIds: allMovedEnemyIds,
      usokSuppressedEnemyIds: allSuppressedEnemyIds);

    final healingResult = _isEndgameCombat
        ? const SuroyBook1EndgameKapreHealingRuntime().applyNewRound(
            partyState: nextParty,
          )
        : const SuroyKapreNakaugat().applyNewRound(
            partyState: nextParty,
            mapId: widget.mapId,
            healPerRound: _activeCombatModifiers.nakaugatHealPerRound,
          );
    nextParty = healingResult.partyState;
    var manananggalReturned = false;

    setState(() {
      if (alliedAiKapreId != null && alliedAiKapreAttackId != null) {
        _alliedAiAttackIdByBeingId[alliedAiKapreId] = alliedAiKapreAttackId;
        _alliedAiAttackPulseByBeingId[alliedAiKapreId] =
            (_alliedAiAttackPulseByBeingId[alliedAiKapreId] ?? 0) + 1;
      }
      for (final entry in healingResult.healingByBeingId.entries) {
        _affinityHealAmountByBeingId[entry.key] = entry.value;
        _affinityHealPulseByBeingId[entry.key] =
            (_affinityHealPulseByBeingId[entry.key] ?? 0) + 1;
      }
      for (final action in result.actions) {
        if (action.kind == SuroyPveEnemyTurnKind.move &&
            action.fromHex != action.toHex) {
          _gabaMoveFromHexById[action.enemyId] = allGabaActions.firstWhere(
              (step) => step.enemyId == action.enemyId &&
                  step.kind == SuroyPveEnemyTurnKind.move).fromHex;
          _gabaMoveSerialById[action.enemyId] = ++_gabaVisualEventSerial;
        } else if (action.kind == SuroyPveEnemyTurnKind.attack) {
          final enemy = result.state.enemies[action.enemyId];
          final boss = result.state.book1Bosses[action.enemyId];
          final kindName = enemy?.being.name ??
              (boss != null && boss.boss == SuroyBook1EndgameBoss.tiyanak ? boss.boss.name : null);
          if (kindName != null) {
            final attackId = action.attackId ??
                _normalAttackAnimationIdForGaba(kindName);
            if (attackId.isNotEmpty) {
              _gabaAttackIdById[action.enemyId] = attackId;
              _gabaAttackPulseById[action.enemyId] =
                  ++_gabaVisualEventSerial;
            }
          }
        }
      }

      if (bossMoveRuntimeId != null && bossMoveFromHex != null) {
        _gabaMoveFromHexById[bossMoveRuntimeId] = bossMoveFromHex;
        _gabaMoveSerialById[bossMoveRuntimeId] = ++_gabaVisualEventSerial;
      }
      _pveState = result.state;
      _pveStatusState = result.statusState;
      _book1BossSkillState = bossSkillForGabaTurn;
      final resolvedSirenaAction = bossSirenaAction;
      if (bossSirenaRuntimeId != null && resolvedSirenaAction != null &&
          resolvedSirenaAction != SuroySirenaBossAction.waterTravel) {
        _gabaAttackIdById[bossSirenaRuntimeId] = switch (resolvedSirenaAction) {
          SuroySirenaBossAction.song => 'sirena_luring_song',
          SuroySirenaBossAction.surge => 'sirena_water_lash',
          SuroySirenaBossAction.buntotHampas => 'sirena_claw',
          _ => 'sirena_claw',
        };
        _gabaAttackPulseById[bossSirenaRuntimeId] = ++_gabaVisualEventSerial;
      }
      if (bossPagaspasRuntimeId != null && bossPagaspasResult != null) {
        _gabaAttackIdById[bossPagaspasRuntimeId] =
            'manananggal_pagaspas';
        _gabaAttackPulseById[bossPagaspasRuntimeId] =
            ++_gabaVisualEventSerial;

        // M77.36E: route only actually pushed allied visuals through the
        // proven moveSerial + moveFromHex court movement presentation.
        for (final entry
            in bossPagaspasResult.movedFromHexByBeingId.entries) {
          final beingId = entry.key;
          final fromHex = entry.value;
          final toHex = bossPagaspasResult.movedToHexByBeingId[beingId];
          final movedBeing = bossPagaspasResult.partyState.beings[beingId];
          if (toHex == null || movedBeing == null) continue;

          final visualId = movedBeing.hex == toHex
              ? beingId
              : '${beingId}:lower';
          _pagaspasForcedMoveFromHexByVisualId[visualId] = fromHex;
          _pagaspasForcedMoveSerialByVisualId[visualId] =
              ++_gabaVisualEventSerial;
        }
      }
      // M77.36F.2: present authored boss Dagit/Hagupit fallback without
      // entering ordinary GABA identity or turn resolution.
      if (bossNormalAttackRuntimeId != null &&
          bossNormalAttackResult != null &&
          bossNormalAttackResult.applied) {
        final attackId = bossNormalAttackResult.attackId;
        if (attackId != null && attackId.isNotEmpty) {
          _gabaAttackIdById[bossNormalAttackRuntimeId] = attackId;
          _gabaAttackPulseById[bossNormalAttackRuntimeId] =
              ++_gabaVisualEventSerial;
        }
        final targetId = bossNormalAttackResult.targetBeingId;
        if (targetId != null && bossNormalAttackResult.damageApplied > 0) {
          _alliedRecoilPulseByBeingId[targetId] =
              (_alliedRecoilPulseByBeingId[targetId] ?? 0) + 1;
          _alliedReceivedDamageByBeingId[targetId] =
              bossNormalAttackResult.damageApplied;
        }
      }
      if (bakhoBossId != null) {
        _gabaAttackIdById[bakhoBossId] = 'tiyanak_cry';
        _gabaAttackPulseById[bakhoBossId] = ++_gabaVisualEventSerial;
        _bakhoConcealedSpawnIds = bakhoSpawnedIds;
        _bakhoCryHexByBoss = <String, int>{bakhoBossId: bakhoOriginHex!};
      }
      _playerParty = nextParty;
      if (_selectedPlayerBeingId != null &&
          !(_playerParty.beings[_selectedPlayerBeingId!]?.isActive ?? false)) {
        _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
      }
      _combatTurn = _combatTurn.beginNextRound(
        _playerParty.activeBeings.map((being) => being.runtimeId),
      );
      if (_usesBiringanBossRound) {
        final beforeReturn = _pveState;
        _pveState = const SuroyBook1BiringanManananggalProgression().beginRound(
          pve: _pveState, party: _playerParty, round: _combatTurn.round,
          accessibleHexes: _currentAccessibleHexes.toSet());
        manananggalReturned = !identical(beforeReturn, _pveState);
        if (manananggalReturned) {
          _book1BossDeathSnapshots.remove(SuroyBook1BiringanManananggalProgression.runtimeId);
        }
      }

      if (_isEndgameCombat) _endgameActionsRemaining = 5;
      _aswangSkillState =
          _aswangSkillState.beginPlayerRound(_combatTurn.round);
      _tikbalangSkillState = tikbalangForGabaTurn
          .consumePaikotForMoves(result.movedEnemyIds)
          .beginPlayerRound(_combatTurn.round);
      _kapreSkillState = kapreSkillForGabaTurn.afterRoundTransition();
      _duwendeSkillState =
          nextDuwendeSkillState.afterRoundTransition();
      _sirenaSkillState = _sirenaSkillState.afterRoundTransition();
      _beingMoveMode = false;
      _usokTargetMode = false;
      _bakhoMobilityHexes = const <int>{};
    });

    _revealBakhoAfterCry();

    // M77.24: HP truth is already committed above. The red "-N" label and hit
    // recoil are presentation feedback only and must expire independently.
    _showTransientAlliedDamageFeedback(actualDamageByBeingId);

    if (alliedAiKapreMoved ||
        actualPlayerDamage > 0 ||
        healingResult.totalHealing > 0) {
      if (!(_automaticSiegeRoundInProgress && _canSaveCanonicalDavaoRuntime)) {
        _savePlayerParty();
      }
    }

    final healingText = healingResult.totalHealing > 0
        ? _isEndgameCombat
            ? ' KAPRE AURA restored ${healingResult.totalHealing} HP.'
            : ' NAKAUGAT restored ${healingResult.totalHealing} HP.'
        : '';
    final usokText = result.usokSuppressedEnemyIds.isNotEmpty
        ? ' USOK suppressed ${result.usokSuppressedEnemyIds.length} ranged attack${result.usokSuppressedEnemyIds.length == 1 ? "" : "s"}.'
        : '';

    final actionText = _isEndgameCombat ? ' ${budget.spent}/5 ACTIONS.' : '';
    final tabiText = shieldBlockedDamage > 0
        ? ' TABI-TABI PO blocked $shieldBlockedDamage damage.'
        : '';

    if (actualPlayerDamage > 0) {
      final hitTargets = actuallyDamagedBeingIds.length;
      _blocked(
        'GABA TURN - $actualPlayerDamage damage across $hitTargets allied target${hitTargets == 1 ? "" : "s"}.'
        '$actionText$tabiText$usokText$healingText ROUND ${_combatTurn.round} begins.',
      );
    } else {
      _blocked(
        'GABA TURN - enemies advance.$actionText$tabiText$usokText$healingText '
        'ROUND ${_combatTurn.round} begins.',
      );
    }
    if (manananggalReturned) {
      _blocked('NANAI: It rises again… Something is keeping it here.');
    }
    if (_isEndgameCombat) {
      _traceQaRuntime('gabaPhaseComplete', message: '${budget.spent}/5 hostile actions');
    }

  }


  // M77.36K.10.21: physical occupancy is independent of targetability.
  Set<int> get _occupiedPressureSpawnHexes => <int>{
        _bookState.forMap(widget.mapId).currentHex ?? _definition.startHex,
        for (final being in _playerParty.activeBeings) ...being.occupiedHexes,
        for (final boss in _pveState.activeBook1Bosses) boss.hex,
      };

  bool _applyObjectivePressure(
    SuroyStoryObjectiveActionResult result,
  ) {
    final definition = _resolvedObjectiveDefinition;
    final trigger = result.pressureTrigger;
    if (definition == null || trigger == null) return true;

    final profile =
        SuroyBook1ObjectivePressureCatalog.forObjective(definition.id);
    if (profile == null) return true;

    final pressure = const SuroyObjectivePressureEngine().resolve(
      profile: profile,
      state: _pressureState,
      trigger: trigger,
      progressSequence: result.pressureSequence,
    );
    if (pressure.directives.isEmpty) return true;

    // Stage the entire pressure event. If entry hexes are full, neither the
    // wave ledger nor a partial group is committed. The same hold step can
    // retry on a later completed round through the existing pressure engine.
    var nextPve = _pveState;
    var count = 0;
    for (final directive in pressure.directives) {
      final tuned = _activeCombatModifiers.applyToPressure(directive);
      final spawn = _isEndgameCombat
          ? const SuroyStoryGabaSpawnRuntime().applyDirective(
              state: nextPve,
              directive: tuned,
              spawnCandidates: SuroyBook1PveSpawnCatalog.defaultEdgeCandidates,
              seed: widget.objectiveSeed,
              reservedHexes: _occupiedPressureSpawnHexes,
            )
          : const SuroyPveRuntime().applyDirective(
              state: nextPve,
              directive: tuned,
              spawnCandidates: SuroyBook1PveSpawnCatalog.defaultEdgeCandidates,
              seed: widget.objectiveSeed,
              reservedHexes: _occupiedPressureSpawnHexes,
              requireFullWaveCapacity: true,
            );
      if (!spawn.state.waves.containsKey(directive.waveId)) {
        _blocked('GABA reinforcements are waiting for clear entry hexes.');
        return false;
      }
      nextPve = spawn.state;
      count += spawn.spawned.length;
    }

    _pressureState = pressure.state;
    _pveState = nextPve;
    if (mounted) setState(() {});
    final first = pressure.directives.first;
    final caption = first.storyCaption ?? 'GABA pressure approaches.';
    _blocked('$caption  WAVE ${first.sequence} - $count GABA PRESENCE');
    return true;
  }

  Future<void> _runObjectiveInteraction(int currentHex) async {
    final definition = _resolvedObjectiveDefinition;
    final state = _objectiveState;
    if (definition == null || state == null) return;

    final result = const SuroyStoryObjectiveRuntimeController().interactAtHex(
      definition: definition,
      state: state,
      currentHex: currentHex,
    );

    if (!mounted) return;
    final pressureApplied = _applyObjectivePressure(result);
    if (!pressureApplied) return;
    setState(() => _objectiveState = result.state);

    if (result.message != null) {
      _blocked(result.message!);
    }

    if (result.kind == SuroyStoryObjectiveActionKind.completed) {
      await _commitObjectiveCompletion();
    }
  }

  Future<void> _holdObjectivePosition(int currentHex) async {
    final definition = _resolvedObjectiveDefinition;
    final state = _objectiveState;
    if (definition == null || state == null) return;

    final result = const SuroyStoryObjectiveRuntimeController().holdPosition(
      definition: definition,
      state: state,
      currentHex: currentHex,
    );

    if (!mounted) return;
    final pressureApplied = _applyObjectivePressure(result);
    if (!pressureApplied) return;
    setState(() => _objectiveState = result.state);

    if (result.message != null) {
      _blocked(result.message!);
    }

    if (result.kind == SuroyStoryObjectiveActionKind.completed) {
      await _commitObjectiveCompletion();
    }
  }

  Future<void> _commitObjectiveCompletion() async {
    if (_objectiveCommitInProgress) return;

    final definition = _resolvedObjectiveDefinition;
    final state = _objectiveState;
    final campaign = _campaign;
    if (definition == null || state == null || campaign == null) return;
    if (state.status != SuroyObjectiveStatus.completed) return;

    final updated = const SuroyStoryObjectiveCampaignBridge().commit(
      campaign: campaign,
      definition: definition,
      state: state,
    );

    if (identical(updated, campaign)) return;

    if (widget.isEphemeralQa) {
      setState(() => _campaign = updated);
      return;
    }

    _objectiveCommitInProgress = true;
    try {
      await widget.campaignRepository.saveCampaign(updated);
      if (!mounted) return;
      setState(() => _campaign = updated);
    } on Object catch (_) {
      if (!mounted) return;
      _blocked('Objective completed, but Story progress could not be saved.');
    } finally {
      _objectiveCommitInProgress = false;
    }
  }

  void _retryObjective() {
    final definition = _resolvedObjectiveDefinition;
    if (definition == null) return;

    setState(() {
      _objectiveState = const SuroyStoryObjectiveRuntimeController().begin(
        definition,
        seed: widget.objectiveSeed,
      );
      _pressureState = const SuroyObjectivePressureState();
      _pveState = const SuroyPveRuntimeState();
      if (_playerParty.activeBeings.isEmpty) {
        _selectedPlayerBeingId = null;
      }
      _combatTurn = SuroyPveTurnState.begin(
        _playerParty.activeBeings.map((being) => being.runtimeId),
      );
      _pveStatusState = const SuroyPveStatusState();
      _book1BossSkillState = const SuroyBook1BossSkillState();
      _aswangSkillState = const SuroyAswangSkillState();
      _tikbalangSkillState = const SuroyTikbalangSkillState();
      _kapreSkillState = const SuroyKapreSkillState();
      _manananggalSkillState = const SuroyManananggalSkillState();
      _duwendeSkillState = const SuroyDuwendeSkillState();
      _sirenaSkillState = const SuroySirenaSkillState();
      _flashFloodTargetMode = false;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
      _bakhoMobilityHexes = const <int>{};
      _selectedGabaEnemyId = null;
      _beingMoveMode = false;
      _endgameActionsRemaining = 5;
      _endgameLastHoldCombatRound = 0;
    });
  }

  Future<void> _save(SuroyBook1ExplorationState state) async {
    if (widget.isEphemeralQa) return;
    try {
      await widget.repository.save(state);
    } on Object catch (_) {
      if (!mounted) return;
      setState(() {
        _persistenceWarning =
            'Exploration could not be saved. Current movement is still active.';
      });
    }
  }

  void _captureBook1BossDeathPresentation(
    SuroyBook1BossCombatant before,
    SuroyBook1BossCombatant after,
  ) {
    if (!before.isActive ||
        !after.isDefeated ||
        _book1BossDeathSnapshots.containsKey(after.runtimeId)) {
      return;
    }
    _book1BossDeathSnapshots[after.runtimeId] = after;
    if (after.boss == SuroyBook1EndgameBoss.tiyanak &&
        _davaoPhaseForProgression == SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss) {
      _tiyanakDefeatImpactPending = true;
    }
    Future<void>.delayed(const Duration(milliseconds: 1800), () {
      if (!mounted ||
          !_book1BossDeathSnapshots.containsKey(after.runtimeId) ||
          !identical(_book1BossDeathSnapshots[after.runtimeId], after)) {
        return;
      }
      setState(() {
        _book1BossDeathSnapshots.remove(after.runtimeId);
      });
      _openPendingTiyanakCinematic();
      _openPendingManananggalDefeat();
      _openPendingBiringanCourt();
      _openPendingSirenaDefeat();
    });
  }
  // M77.36K.10.24: observation only, debug builds and ephemeral Davao QA.
  // Existing owner serializers produce detached JSON; nothing is restored,
  // saved, seeded, advanced, or selected by this observer.
  void _traceQaRuntime(
    String event, {
    String? attackId,
    SuroyPlayerBeing? attacker,
    String? targetId,
    int? range,
    String? resultKind,
    String? message,
  }) {
    assert(() {
      if (!widget.isEphemeralQa || widget.mapId != SuroyBook1MapIds.davao) {
        return true;
      }
      const enabled = bool.fromEnvironment('SUROY_QA_ATTACK_TRACE');
      if (!enabled && widget.qaTraceSink == null) return true;
      try {
        final enemy = targetId == null ? null : _pveState.enemies[targetId];
        final boss = targetId == null ? null : _pveState.book1Bosses[targetId];
        final targetHex = enemy?.hex ?? boss?.hex;
        final distance = attacker == null || targetHex == null
            ? null
            : _activePveCombatRules.hexDistance3x10(attacker.hex, targetHex);
        final map = _bookState.forMap(widget.mapId);
        final runtime = SuroyBook1EndgameRuntimeStateCodec.capture(
          canonicalPhaseId: widget.qaCanonicalPhase?.name ?? 'legacyQa',
          mapId: widget.mapId,
          traySignature: _loadedTraySignature,
          objective: _objectiveState,
          pressure: _pressureState,
          pveRuntime: _pveState,
          combatTurn: _combatTurn,
          pveStatus: _pveStatusState,
          book1BossSkill: _book1BossSkillState,
          aswangSkill: _aswangSkillState,
          tikbalangSkill: _tikbalangSkillState,
          kapreSkill: _kapreSkillState,
          playerManananggalSkill: _manananggalSkillState,
          sirenaSkill: _sirenaSkillState,
          duwendeSkill: _duwendeSkillState,
          endgameActionsRemaining: _endgameActionsRemaining,
          consumedOneShotIds: _consumedCanonicalOneShotIds,
        ).toJson();
        final payload = <String, Object?>{
          'event': event,
          'preset': widget.qaPreset?.name,
          'phase': widget.qaCanonicalPhase?.name,
          'campaignChapter': _campaign?.currentChapterId,
          'campaignNode': _campaign?.currentStoryNodeId,
          'activeCheckpointId': _campaign?.activeCheckpointId,
          'rules': _activePveCombatRules.runtimeType.toString(),
          'accessProfile': _activeProfile.id,
          'accessibleHexes': _activeProfile.accessibleHexes.toList()..sort(),
          'party': SuroyPlayerPartySnapshot(
            mapId: widget.mapId,
            traySignature: _loadedTraySignature,
            party: _playerParty,
          ).toJson(),
          'runtime': runtime,
          'currentHex': map.currentHex,
          'discoveredHexes': map.discoveredHexes.toList()..sort(),
          'selectedAlly': _selectedPlayerBeingId,
          'selectedEnemy': _selectedGabaEnemyId,
          'attack': <String, Object?>{
            'id': attackId,
            'attackerId': attacker?.runtimeId,
            'attackerKind': attacker?.kind.name,
            'attackerHex': attacker?.hex,
            'targetId': targetId,
            'targetHex': targetHex,
            'targetKind': enemy?.being.name ?? boss?.boss.name,
            'targetWave': enemy?.waveId,
            'targetModifiers': enemy == null
                ? null
                : (enemy.modifiers.map((m) => m.name).toList()..sort()),
            'runtimeDistance': distance,
            'courtDistance': attacker == null || targetHex == null
                ? null
                : SuroyDulaGameplayParity.distance(
                    attackerHex: attacker.hex,
                    targetHex: targetHex,
                    adjacency: _adjacency,
                  ),
            'maximumDistance': range,
            'modifierAllowsAttack': enemy == null || distance == null
                ? null
                : _activePveCombatRules.modifiers.playerAttackAllowed(
                    enemy: enemy,
                    distance: distance,
                  ),
            'resultKind': resultKind,
            'message': message,
          },
        };
        final encoded = jsonEncode(payload);
        final sink = widget.qaTraceSink;
        if (sink != null) {
          sink(encoded);
        } else {
          // Keep the decisive attack facts on a short console line. Mobile
          // log systems can truncate a single full encounter JSON record.
          if (attackId != null) {
            final attackSummary = jsonEncode(<String, Object?>{
              'event': event,
              'preset': widget.qaPreset?.name,
              'phase': widget.qaCanonicalPhase?.name,
              'rules': _activePveCombatRules.runtimeType.toString(),
              'actionsRemaining': _endgameActionsRemaining,
              'attack': payload['attack'],
            });
            debugPrintSynchronously('SUROY_QA_ATTACK_TRACE $attackSummary');
          }
          const chunkSize = 1000;
          final parts = (encoded.length + chunkSize - 1) ~/ chunkSize;
          for (var offset = 0; offset < encoded.length; offset += chunkSize) {
            final end = math.min(offset + chunkSize, encoded.length);
            final part = offset ~/ chunkSize + 1;
            debugPrintSynchronously(
              'SUROY_QA_TRACE $event $part/$parts ${encoded.substring(offset, end)}',
            );
          }
        }
      } on Object catch (error) {
        // Observation failure must never change the gameplay outcome.
        debugPrintSynchronously('SUROY_QA_TRACE_ERROR $error');
      }
      return true;
    }());
  }
  // M77.36K.10.24 END: debug observation only.

  void _blocked(String message) {
    if (_isEndgameCombat) {
      if (!mounted) return;
      setState(() {
        _pixelFeedbackMessage = message;
        _pixelFeedbackSerial++;
      });
      return;
    }
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        key: const Key('m19_blocked_hex_feedback'),
        content: Text(message),
      ),
    );
  }

  SuroyCourt3x10Layout _suroyCourtLayout(Size size) =>
      SuroyCourt3x10Foundation.fit(size);


  double _endgameFigureSize(
    double hexRadius,
    SuroyPlayerBeingKind kind,
  ) {
    final scale = switch (kind) {
      SuroyPlayerBeingKind.duwende => .62,
      SuroyPlayerBeingKind.aswang => .82,
      SuroyPlayerBeingKind.tiyanak => .62,
      SuroyPlayerBeingKind.sirena => .82,
      SuroyPlayerBeingKind.manananggal => .86,
      SuroyPlayerBeingKind.tikbalang => .94,
      SuroyPlayerBeingKind.kapre => 1.0,
    };
    return (hexRadius * 2.45 * scale).clamp(42.0, 92.0).toDouble();
  }

  SuroyPveCombatRules get _activePveCombatRules =>
      _isEndgameCombat
          ? const SuroyDulaPveCombatRules()
          : const SuroyPveCombatRules();

  SuroyPveCombatRuntime get _activePveCombatRuntime =>
      SuroyPveCombatRuntime(rules: _activePveCombatRules);

  SuroyAswangSkillRuntime get _activeAswangSkillRuntime =>
      SuroyAswangSkillRuntime(combat: _activePveCombatRuntime);

  SuroyDuwendeSkillRuntime get _activeDuwendeSkillRuntime =>
      SuroyDuwendeSkillRuntime(
        combat: _activePveCombatRuntime,
        rules: _activePveCombatRules,
      );

  SuroyKapreSkillRuntime get _activeKapreSkillRuntime =>
      SuroyKapreSkillRuntime(rules: _activePveCombatRules);

  SuroyManananggalSkillRuntime get _activeManananggalSkillRuntime =>
      SuroyManananggalSkillRuntime(
        combat: _activePveCombatRuntime,
        rules: _activePveCombatRules,
      );

  SuroySirenaSkillRuntime get _activeSirenaSkillRuntime =>
      SuroySirenaSkillRuntime(
        combat: _activePveCombatRuntime,
        rules: _activePveCombatRules,
      );

  SuroyTikbalangSkillRuntime get _activeTikbalangSkillRuntime =>
      SuroyTikbalangSkillRuntime(
        combat: _activePveCombatRuntime,
        rules: _activePveCombatRules,
      );

  Set<int> get _legalIkotIkotTargetHexes {
    if (!_ikotIkotTargetMode) return const <int>{};
    final selectedId = _selectedActiveBeingId;
    final attacker = selectedId == null ? null : _playerParty.beings[selectedId];
    if (attacker == null ||
        !attacker.isActive ||
        attacker.kind != SuroyPlayerBeingKind.tikbalang ||
        !_canPlayerAttackAction(attacker.runtimeId)) {
      return const <int>{};
    }

    final legal = <int>{};
    for (var hex = 0; hex < _hexCount; hex++) {
      final result = _activeTikbalangSkillRuntime.useIkotIkotAtHex(
        attacker: attacker,
        pveState: _pveState,
        skillState: _tikbalangSkillState,
        targetHex: hex,
        round: _combatTurn.round,
      );
      if (result.applied) legal.add(hex);
    }
    return Set<int>.unmodifiable(legal);
  }

  SuroyPlayerBeingCombatRuntime get _activePlayerBeingCombatRuntime =>
      SuroyPlayerBeingCombatRuntime(combat: _activePveCombatRuntime);

  bool get _isEndgameCombat => widget.qaPreset != null || _usesSuroyEndgameCourtPresentation;

  int get _endgameWaveCount => _isTrioLastStand
      ? _trioLastStandProgress.responsesCompleted
      : _pressureState.emittedWaveIds.length.clamp(0, 3).toInt();

  int get _totalPartyCount => _playerParty.beings.length;


  // Locked Suroy action economy: five shared player actions per phase.
  // This is independent of Dula's per-Being MOVE/ATTACK usage semantics.
  int _endgameActionsRemaining = 5;
  int _endgameLastHoldCombatRound = 0;

  bool get _selectedIsEndgameAlliedAi {
    if (!_isEndgameCombat) return false;
    final selectedId = _selectedActiveBeingId;
    final being =
        selectedId == null ? null : _playerParty.beings[selectedId];
    return being?.kind == SuroyPlayerBeingKind.kapre;
  }

  List<SuroyHudBeingEntry> get _endgameHudParty => <SuroyHudBeingEntry>[
        for (final being in _playerParty.activeBeings)
          SuroyHudBeingEntry(
            runtimeId: being.runtimeId,
            label: being.kind.name.toUpperCase(),
            hp: being.hp,
            maxHp: being.maxHp,
            selected: being.runtimeId == _selectedActiveBeingId,
            alliedAi: being.kind == SuroyPlayerBeingKind.kapre,
          ),
      ];

  List<SuroyHudSkillAction> get _endgameHudSkills {
    if (_selectedIsEndgameAlliedAi) return const <SuroyHudSkillAction>[];

    if (_selectedIsAswang) {
      return <SuroyHudSkillAction>[
        SuroyHudSkillAction(
          id: 'tik_tik',
          label: 'TIK-TIK',
          onPressed: _selectedCanAttack ? _useTikTik : null,
        ),
        SuroyHudSkillAction(
          id: 'balat_kayo',
          label: 'BALAT-KAYO',
          onPressed: _selectedCanAttack ||
                  (!_selectedBalatKayoActive &&
                      _selectedActiveBeingId != null &&
                      _canPlayerAttackAction(_selectedActiveBeingId!))
              ? _useBalatKayo
              : null,
          active: _selectedBalatKayoActive,
        ),
      ];
    }

    if (_selectedIsTikbalang) {
      return <SuroyHudSkillAction>[
        SuroyHudSkillAction(
          id: 'ikot_ikot',
          label: _ikotIkotTargetMode ? 'CANCEL IKOT-IKOT' : 'IKOT-IKOT',
          onPressed: _selectedCanAttack ? _beginIkotIkotTargeting : null,
          active: _ikotIkotTargetMode,
        ),
        SuroyHudSkillAction(
          id: 'hagis_sanga',
          label: 'HAGIS-SANGA',
          onPressed: _selectedCanAttack ? _useHagisSanga : null,
        ),
      ];
    }

    if (_selectedIsDuwende) {
      final id = _selectedActiveBeingId;
      return <SuroyHudSkillAction>[
        SuroyHudSkillAction(
          id: 'punso',
          label: _punsoTargetMode ? 'CANCEL PUNSO' : 'PUNSO',
          onPressed: id != null &&
                  _selectedCanAttack &&
                  !_duwendeSkillState.isPunsoOnCooldown(id, _combatTurn.round)
              ? _beginPunsoTargeting
              : null,
          active: _punsoTargetMode,
        ),
        SuroyHudSkillAction(
          id: 'tabi_tabi_po',
          label: 'TABI-TABI PO',
          onPressed: id != null &&
                  _selectedCanAttack &&
                  !_duwendeSkillState.isTabiTabiOnCooldown(
                    id,
                    _combatTurn.round,
                  )
              ? _useTabiTabiPo
              : null,
        ),
      ];
    }

    if (_selectedIsManananggal) {
      final id = _selectedActiveBeingId;
      return <SuroyHudSkillAction>[
        SuroyHudSkillAction(
          id: 'hagupit',
          label: 'HAGUPIT',
          onPressed: _selectedCanAttack ? _useHagupit : null,
        ),
        SuroyHudSkillAction(
          id: 'pagaspas',
          label: 'PAGASPAS',
          onPressed: id != null &&
                  _selectedCanAttack &&
                  !_manananggalSkillState.isPagaspasOnCooldown(
                    id,
                    _combatTurn.round,
                  )
              ? _usePagaspas
              : null,
        ),
      ];
    }

    if (_selectedIsSirena) {
      final id = _selectedActiveBeingId;
      return <SuroyHudSkillAction>[
        SuroyHudSkillAction(
          id: 'flash_flood',
          label: _flashFloodTargetMode ? 'CANCEL FLOOD' : 'FLASH FLOOD',
          onPressed: id != null &&
                  _selectedCanAttack &&
                  !_sirenaSkillState.hasActiveFlashFlood(id)
              ? _beginFlashFloodTargeting
              : null,
          active: _flashFloodTargetMode,
        ),
        SuroyHudSkillAction(
          id: 'luring_song',
          label: 'LURING SONG',
          onPressed: id != null &&
                  _selectedCanAttack &&
                  !_sirenaSkillState.isLuringSongOnCooldown(
                    id,
                    _combatTurn.round,
                  )
              ? _useLuringSong
              : null,
        ),
      ];
    }

    if (_selectedIsTiyanak) {
      return <SuroyHudSkillAction>[
        SuroyHudSkillAction(
          id: 'tae_throw',
          label: 'TAE THROW',
          onPressed: _selectedCanAttack ? _useTaeThrow : null,
        ),
        SuroyHudSkillAction(
          id: 'bakho',
          label: 'BAKHO',
          onPressed: _selectedCanAttack ? _useBakho : null,
          active: _bakhoMobilityHexes.isNotEmpty,
        ),
      ];
    }

    return const <SuroyHudSkillAction>[];
  }

  void _endgameHudSelectBeing(String runtimeId) {
    final being = _playerParty.beings[runtimeId];
    if (being == null || !being.isActive) return;
    setState(() {
      _selectedPlayerBeingId = runtimeId;
      _beingMoveMode = false;
      _flashFloodTargetMode = false;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
    });
  }

  void _toggleEndgameMoveMode() {
    if (_selectedIsEndgameAlliedAi) {
      _blocked('KAPRE is allied AI and cannot receive player commands.');
      return;
    }
    if (!_selectedCanMove && !_beingMoveMode) return;
    setState(() {
      _beingMoveMode = !_beingMoveMode;
      _flashFloodTargetMode = false;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
    });
  }

  void _advanceEmptyGabaRound() {
    final healingResult = _isEndgameCombat
        ? const SuroyBook1EndgameKapreHealingRuntime().applyNewRound(
            partyState: _playerParty,
          )
        : const SuroyKapreNakaugat().applyNewRound(
            partyState: _playerParty,
            mapId: widget.mapId,
            healPerRound: _activeCombatModifiers.nakaugatHealPerRound,
          );

    setState(() {
      for (final entry in healingResult.healingByBeingId.entries) {
        _affinityHealAmountByBeingId[entry.key] = entry.value;
        _affinityHealPulseByBeingId[entry.key] =
            (_affinityHealPulseByBeingId[entry.key] ?? 0) + 1;
      }
      _playerParty = healingResult.partyState;
      _combatTurn = _combatTurn.beginNextRound(
        _playerParty.activeBeings.map((being) => being.runtimeId),
      );
      if (_isEndgameCombat) _endgameActionsRemaining = 5;
      _aswangSkillState =
          _aswangSkillState.beginPlayerRound(_combatTurn.round);
      _tikbalangSkillState =
          _tikbalangSkillState.beginPlayerRound(_combatTurn.round);
      _kapreSkillState = _kapreSkillState.afterRoundTransition();
      _duwendeSkillState = _duwendeSkillState.afterRoundTransition();
      _sirenaSkillState = _sirenaSkillState.afterRoundTransition();
      _beingMoveMode = false;
      _flashFloodTargetMode = false;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
      _bakhoMobilityHexes = const <int>{};
      _selectedGabaEnemyId = null;
    });

    if (healingResult.totalHealing > 0) {
      if (!(_automaticSiegeRoundInProgress && _canSaveCanonicalDavaoRuntime)) {
        _savePlayerParty();
      }
    }
    final healText = healingResult.totalHealing > 0
        ? _isEndgameCombat
            ? ' KAPRE AURA restored ${healingResult.totalHealing} HP.'
            : ' NAKAUGAT restored ${healingResult.totalHealing} HP.'
        : '';
    _blocked(
      'NO ACTIVE GABA - ROUND ${_combatTurn.round} begins.$healText',
    );
  }

  // M77.36K.10.20: the existing authored siege advances at round completion.
  bool _automaticSiegeRoundInProgress = false;

  bool get _isAuthoredSiegeHoldObjective {
    final definition = _resolvedObjectiveDefinition;
    if (!_isEndgameCombat ||
        definition == null ||
        definition.kind != SuroyObjectiveKind.holdGround) return false;
    return (widget.mapId == SuroyBook1MapIds.davao &&
            definition.id == SuroyBook1EndgameDavaoProfile.objectiveId) ||
        (widget.mapId == SuroyBook1MapIds.biringan &&
            definition.id == SuroyBook1EndgameBiringanProfile.objectiveId) ||
        (_isSiquijorSiege && definition.id == SuroyBook1EndgameSiquijorProfile.objectiveId);
  }

  bool get _usesAutomaticSiegeHold {
    if (!_isAuthoredSiegeHoldObjective ||
        _pveState.activeBook1Bosses.isNotEmpty) return false;
    final campaign = _campaign;
    if (campaign == null) return false;
    final resolution = const SuroyBook1EndgameRuntimeReconstructionAdapter()
        .resolve(campaign);
    if (resolution != null) {
      if (_isSiquijorSiege) return true;
      final seed = resolution.authoredRuntimeSeed;
      return seed != null &&
          !seed.bossRevealed &&
          resolution.phaseDefinition.mapId == widget.mapId;
    }
    final isDavao = widget.mapId == SuroyBook1MapIds.davao;
    return campaign.currentChapterId ==
            (isDavao
                ? SuroyBook1EndgameDavaoProfile.chapterId
                : SuroyBook1EndgameBiringanProfile.chapterId) &&
        campaign.currentStoryNodeId ==
            (isDavao
                ? SuroyBook1EndgameDavaoProfile.storyNodeId
                : SuroyBook1EndgameBiringanProfile.storyNodeId);
  }

  Future<void> _completeAutomaticSiegeRound() async {
    if (_freeBattleBlocked) return;
    if (_storyDefeated) return;
    if (_automaticSiegeRoundInProgress ||
        _canonicalDavaoPendingCommits > 0 ||
        _canonicalDavaoAttackCommitInProgress ||
        (!_usesAutomaticSiegeHold && !_usesDavaoBossRound &&
         !_usesBiringanBossRound && !_usesSiquijorSirenaBossRound) ||
        _combatTurn.phase != SuroyPveTurnPhase.player ||
        _playerParty.activeBeings.isEmpty) return;

    final completedCombatRound = _combatTurn.round;
    setState(() => _automaticSiegeRoundInProgress = true);
    try {
      if (!await _ensureStoryRetryCheckpoint() || !mounted) return;
      if (_pveState.activeEnemies.isEmpty && _pveState.activeBook1Bosses.isEmpty) {
        _advanceEmptyGabaRound();
      } else {
        _runGabaTurn();
      }
      if (!mounted) return;
      if (_storyDefeated) {
        await _saveCanonicalDavaoPartyAndRuntime();
        return;
      }
      if (_freeOutcome == SuroyFreeBattleOutcome.defeat) return;
      if (_combatTurn.round <= completedCombatRound) return;

      if (_usesDavaoBossRound || _usesBiringanBossRound ||
          _usesSiquijorSirenaBossRound) {
        if (_canSaveCanonicalDavaoRuntime) await _saveCanonicalDavaoPartyAndRuntime();
        return;
      }

      final definition = _resolvedObjectiveDefinition;
      final state = _objectiveState;
      if (definition == null || state == null) return;
      // Preserve the authored hold anchor used by the former endgame action.
      // This changes the trigger, not occupancy or story-failure rules.
      final holdHex = definition.holdHexes.isEmpty
          ? (_bookState.forMap(widget.mapId).currentHex ?? _definition.startHex)
          : definition.holdHexes.first;
      final result = _playerParty.activeBeings.isEmpty
          ? SuroyStoryObjectiveActionResult(
              state: state,
              kind: SuroyStoryObjectiveActionKind.none,
            )
          : const SuroyStoryObjectiveRuntimeController().completeHoldCombatRound(
              definition: definition,
              state: state,
              completedCombatRound: completedCombatRound,
              currentHex: holdHex,
            );
      final pressureApplied = _applyObjectivePressure(result);
      // A crowded entry does not spend this hold step or its one-shot wave.
      // Combat still completed; save that round and retry the step on Pass.
      setState(() => _objectiveState = pressureApplied ? result.state : state);

      // Persist the complete round, including the emitted-wave ledger and
      // spawned enemies, through the validated party-first Davao path.
      if (_canSaveCanonicalDavaoRuntime) {
        final saved = await _saveCanonicalDavaoPartyAndRuntime();
        if (!saved || !mounted) return;
      }
      final completeFlag = definition.storyFlagOnComplete;
      if (_objectiveState?.status == SuroyObjectiveStatus.completed &&
          completeFlag != null &&
          !(_campaign?.storyFlags.contains(completeFlag) ?? false)) {
        await _commitObjectiveCompletion();
      }
      if (widget.isEphemeralQa) {
        await _tryEnterBiringanManananggal();
        await _tryEnterDavaoTiyanak();
        await _tryEnterSiquijorSirena();
      }
    } finally {
      if (mounted) {
        setState(() => _automaticSiegeRoundInProgress = false);
      } else {
        _automaticSiegeRoundInProgress = false;
      }
      _traceQaRuntime('roundComplete');
    }
  }
  // M77.36K.10.20 END: one round event, existing objective/pressure engines.
  void _endPlayerPhase() {
    if (_freeBattleBlocked) return;
    _automaticTurnHandoff.cancel();
    if (_storyDefeated) return;
    if (_bakhoConcealedSpawnIds.isNotEmpty) return;
    if (_siquijorSiegeEntryInProgress || _siquijorDepartureInProgress ||
        _sirenaHoldTransitionActive) return;
    if (_sirenaDefeatTransitionInProgress || _kapreDefeatEntryInProgress ||
        (_isKapreDefeatCinematic && !_canEnterTrioLastStand) ||
        _trioLastStandEntryInProgress ||
        _trioLastStandResponseInProgress ||
        _alitaptapEntryInProgress || _alitaptapSaving ||
        _baleteCoinCinematicActive || _baleteCoinSaving ||
        _revealedCourtRefusalActive || _revealedCourtRefusalSaving ||
        _kaptanTutorialActive || _kaptanTutorialSaving ||
        _kaptanTributeSelectionActive || _kaptanTributeSaving ||
        _isKaptanTributePhase) return;
    if (_canEnterAlitaptapBattlefieldReveal) {
      _tryEnterAlitaptapBattlefieldReveal();
      return;
    }
    if (_isAlitaptapBattlefieldReveal) {
      if (!_alitaptapComplete) _openAlitaptapBattlefieldReveal();
      if (_alitaptapComplete && !_baleteCoinComplete) {
        _openBaleteCoinDiscovery();
      }
      if (_baleteCoinComplete && !_revealedCourtRefusalComplete) {
        _openRevealedCourtRefusalDialogue();
      }
      if (_revealedCourtRefusalComplete) {
        _openKaptanCoinTutorial();
        _openKaptanTributeSelection();
      }
      return;
    }
    if (_canEnterTrioLastStand) {
      _tryEnterTrioLastStand();
      return;
    }
    if (_isTrioLastStand) {
      if (_trioLastStandComplete) {
        _blocked(
          'The trio survived. Nanai is preparing the next story moment.',
        );
      } else {
        _completeTrioLastStandResponse();
      }
      return;
    }
    if (_isSiquijorSirenaDefeated) {
      _tryEnterKapreDefeatCinematic();
      return;
    }
    if (_canCompleteSiquijorSirenaDefeat) {
      _tryCompleteSiquijorSirenaDefeat();
      return;
    }
    if (_isSiquijorReturn) {
      _tryEnterSiquijorSiege();
      return;
    }
    if (_manananggalIntroductionBlocksCombat) {
      _openManananggalIntroduction();
      return;
    }
    if (_sirenaIntroductionBlocksCombat) {
      _openSirenaIntroduction();
      return;
    }
    if (_canReturnFromBiringan) {
      if (widget.isEphemeralQa) { _tryReturnFromBiringan(); }
      else { _saveCanonicalDavaoPartyAndRuntime(); }
      return;
    }
    if (_tiyanakIntroductionBlocksCombat) {
      _openTiyanakIntroduction();
      return;
    }
    if (_biringanDepartureInProgress || _canonicalBiringanRestoreUnavailable ||
        _canonicalDavaoPendingCommits > 0 || _canonicalDavaoAttackCommitInProgress) return;
    if (_biringanBossTransitionInProgress) return;
    if (_canEnterBiringanManananggal) {
      if (widget.isEphemeralQa) {
        _tryEnterBiringanManananggal();
      } else {
        _saveCanonicalDavaoPartyAndRuntime();
      }
      return;
    }
    if (_siquijorBossTransitionInProgress) return;
    if (_canEnterSiquijorSirena) {
      if (widget.isEphemeralQa) {
        _tryEnterSiquijorSirena();
      } else {
        _saveCanonicalDavaoPartyAndRuntime();
      }
      return;
    }
    // Retry a committed defeat without granting an extra combat round/heal.
    if (_canDepartDavaoForBiringan) {
      if (widget.isEphemeralQa) {
        _tryDepartDavaoForBiringan();
      } else {
        _saveCanonicalDavaoPartyAndRuntime();
      }
      return;
    }
    if (_davaoBossTransitionInProgress || _canonicalDavaoBossRestoreUnavailable) return;
    if (_automaticSiegeRoundInProgress ||
        _canonicalDavaoPendingCommits > 0 ||
        _canonicalDavaoAttackCommitInProgress) return;
    if (_usesAutomaticSiegeHold || _usesDavaoBossRound ||
        _usesBiringanBossRound || _usesSiquijorSirenaBossRound) {
      _completeAutomaticSiegeRound();
      return;
    }
    if (_combatTurn.phase != SuroyPveTurnPhase.player) return;
    if (_pveState.activeEnemies.isEmpty) {
      _advanceEmptyGabaRound();
      return;
    }
    _runGabaTurn();
  }

  Future<void> _holdEndgameObjectivePosition(int currentHex) async {
    if (_isAuthoredSiegeHoldObjective) return;
    if (_endgameLastHoldCombatRound == _combatTurn.round) {
      _blocked('HOLD POSITION already counted this combat round.');
      return;
    }
    final before = _objectiveState?.heldRounds;
    await _holdObjectivePosition(currentHex);
    if (!mounted) return;
    final after = _objectiveState?.heldRounds;
    if (before != null && after != null && after > before) {
      setState(() => _endgameLastHoldCombatRound = _combatTurn.round);
    }
  }

  String _endgameObjectiveProgressLabel(
    SuroyObjectiveDefinition definition,
    SuroyObjectiveState state,
  ) {
    switch (definition.kind) {
      case SuroyObjectiveKind.holdGround:
        return '${state.heldRounds}/${definition.holdRounds} ROUNDS';
      case SuroyObjectiveKind.searchRetrieval:
        final required = definition.requiredItemCount <= 0
            ? 1
            : definition.requiredItemCount;
        return '${state.foundItems.length}/$required FOUND';
      case SuroyObjectiveKind.survival:
      case SuroyObjectiveKind.defense:
        return '${state.survivalRounds}/${definition.requiredSurvivalRounds} ROUNDS';
      case SuroyObjectiveKind.hunt:
      case SuroyObjectiveKind.extermination:
        return '${state.eliminations}/${definition.requiredEliminations} TARGETS';
      case SuroyObjectiveKind.ritualDisruption:
        return '${state.ritualsDisrupted}/${definition.requiredRitualDisruptions} RITUALS';
      case SuroyObjectiveKind.escape:
        return 'FIND EXIT';
      case SuroyObjectiveKind.bossObjective:
        return 'ACTIVE';
    }
  }

  SuroyHudObjective? _endgameHudObjective(int currentHex) {
    if (_isAlitaptapBattlefieldReveal) {
      return SuroyHudObjective(
        title: 'Battlefield Revealed',
        progress: _alitaptapComplete ? '30/30 HEXES' : 'ALITAPTAP SWEEP',
        stateLabel: _alitaptapComplete ? 'BAKUNAWA' : 'REVEALING',
      );
    }
    if (_isTrioLastStand) {
      final progress = _trioLastStandProgress;
      final endurance = _trioLastStandEndurance;
      final openingBeat = !progress.complete &&
          progress.responsesCompleted == 0 &&
          endurance.activeResponse == 1 &&
          endurance.activePressureBeat == 1;
      return SuroyHudObjective(
        title: 'Trio Last Stand',
        progress: progress.complete
            ? '3/3 RESPONSES'
            : openingBeat
                ? '0/3 RESPONSES'
                : 'RESPONSE ${endurance.activeResponse}/'
                '${SuroyTrioLastStandProgress.requiredResponses} · '
                'PRESSURE ${endurance.activePressureBeat}/'
                '${SuroyTrioLastStandEnduranceProgress.requiredPressureBeatsPerResponse}',
        stateLabel:
            progress.complete || openingBeat ? 'HOLD TOGETHER' : 'SURVIVE',
      );
    }
    if (_isSiquijorReturn) return SuroyHudObjective(
      title: 'Return to Siquijor', progress: 'Chapter 16',
      stateLabel: _canonicalBiringanRestoreUnavailable ? 'RESUME UNAVAILABLE' : 'COMPLETE');
    if (_canonicalBiringanRestoreUnavailable) {
      return SuroyHudObjective(
        title: _isSiquijorSirenaBoss
            ? 'Sirena'
            : _isSiquijorSiege ? 'Siquijor' : 'Biringan',
        progress: 'Saved encounter unavailable',
        stateLabel: 'RESUME UNAVAILABLE',
      );
    }
    if (_sirenaHoldTransitionActive) {
      return const SuroyHudObjective(
        title: 'Hold the Ground',
        progress: '3/3 ROUNDS',
        stateLabel: 'COMPLETE',
      );
    }
    if (_usesSiquijorSirenaBossRound) {
      if (_sirenaIntroductionActive &&
          !_sirenaIntroductionRevealPlaying &&
          !_sirenaIntroductionRevealComplete &&
          !_sirenaIntroductionFloodPlaying) {
        return null;
      }
      final boss = _pveState.book1Bosses[
        SuroyBook1SiquijorSirenaProgression.runtimeId
      ];
      return SuroyHudObjective(
        title: 'Sirena',
        progress: boss == null
            ? 'Saved encounter unavailable'
            : '${boss.hp}/${boss.maxHp} HP',
        stateLabel: boss == null
            ? 'RESUME UNAVAILABLE'
            : boss.isDefeated ? 'DEFEATED' : 'BOSS FIGHT',
      );
    }
    if (_usesBiringanBossRound) {
      final boss = _pveState.book1Bosses[SuroyBook1BiringanManananggalProgression.runtimeId];
      return SuroyHudObjective(
        title: 'Manananggal',
        progress: boss == null ? 'Saved encounter unavailable' : boss.isUpperBody
            ? 'UPPER ${boss.hp}/${boss.maxHp} - LOWER ${_pveState.book1Bosses[SuroyBook1BiringanManananggalProgression.lowerRuntimeId]?.hp ?? 0}/${boss.maxHp ~/ 2}'
            : '${boss.hp}/${boss.maxHp} HP',
        stateLabel: boss == null ? 'RESUME UNAVAILABLE'
            : boss.isUpperBody && (_pveState.book1Bosses[SuroyBook1BiringanManananggalProgression.lowerRuntimeId]?.isActive ?? false)
                ? (boss.isDefeated ? 'UPPER RETURNS NEXT ROUND' : 'DESTROY LOWER BODY')
                : boss.isDefeated ? 'DEFEATED' : 'BOSS FIGHT',
      );
    }
    if (_usesDavaoBossRound) {
      final boss = _pveState.book1Bosses[SuroyBook1DavaoTiyanakProgression.runtimeId];
      return SuroyHudObjective(
        title: 'Tiyanak',
        progress: boss == null ? 'Saved encounter unavailable' : '${boss.hp}/${boss.maxHp} HP',
        stateLabel: boss == null ? 'RESUME UNAVAILABLE' : boss.isDefeated ? 'DEFEATED' : 'BOSS FIGHT',
      );
    }
    final definition = _resolvedObjectiveDefinition;
    final state = _objectiveState;
    if (definition == null || state == null) return null;

    final complete = state.status == SuroyObjectiveStatus.completed;
    final failed = state.status == SuroyObjectiveStatus.failed;
    String? actionLabel;
    VoidCallback? onAction;

    if (failed) {
      actionLabel = 'RETRY';
      onAction = _retryObjective;
    } else if (!complete &&
        definition.kind == SuroyObjectiveKind.holdGround &&
        !_isAuthoredSiegeHoldObjective) {
      final usedThisRound = _endgameLastHoldCombatRound == _combatTurn.round;
      final holdHex = definition.holdHexes.isEmpty
          ? currentHex
          : definition.holdHexes.first;
      actionLabel = usedThisRound ? 'HOLD USED' : 'HOLD POSITION';
      onAction = usedThisRound
          ? null
          : () => _holdEndgameObjectivePosition(holdHex);
    } else if (!complete &&
        definition.kind == SuroyObjectiveKind.searchRetrieval) {
      actionLabel = definition.extractionHex == currentHex &&
              state.foundItems.isNotEmpty
          ? 'EXTRACT ITEM'
          : 'SEARCH HERE';
      onAction = () => _runObjectiveInteraction(currentHex);
    }

    return SuroyHudObjective(
      title: definition.title,
      progress: _endgameObjectiveProgressLabel(definition, state),
      stateLabel: complete
          ? 'COMPLETE'
          : failed
              ? 'FAILED'
              : 'ACTIVE',
      actionLabel: actionLabel,
      onAction: onAction,
    );
  }

  // M76.16.4.1: commands from the copied presentation return to this runtime.
  String? _pixelPartyRuntimeId(String visualId) {
    if (_playerParty.beings.containsKey(visualId)) return visualId;
    const suffix = ':lower';
    if (visualId.endsWith(suffix)) {
      final id = visualId.substring(0, visualId.length - suffix.length);
      if (_playerParty.beings.containsKey(id)) return id;
    }
    return null;
  }

  void _selectPixelBeing(String visualId) {
    final id = _pixelPartyRuntimeId(visualId);
    if (id != null) {
      _endgameHudSelectBeing(id);
    } else if ((_pveState.enemies[visualId]?.isActive ?? false) ||
        (_pveState.book1Bosses[visualId]?.isActive ?? false)) {
      setState(() => _selectedGabaEnemyId = visualId);
    }
  }

  bool _canMovePixelBeing(String runtimeId) {
    if (_freeBattleBlocked) return false;
    if (_storyDefeated) return false;
    final being = _playerParty.beings[runtimeId];
    return being != null &&
        being.isActive &&
        being.kind != SuroyPlayerBeingKind.kapre &&
        !_aswangSkillState.isBalatKayoActive(runtimeId) &&
        _canPlayerMoveAction(runtimeId);
  }

  Future<bool> _requestPixelMove(String runtimeId, int targetHex) async {
    if (!_canMovePixelBeing(runtimeId)) return false;
    final beforeHex = _playerParty.beings[runtimeId]!.hex;
    _endgameHudSelectBeing(runtimeId);
    // Existing Suroy code validates access/occupancy, spends MOVE, saves the
    // party, and commits fog discovery. The HUD must not repeat those writes.
    await _moveSelectedBeingTo(targetHex);
    if (!mounted) return false;
    return beforeHex != targetHex &&
        _playerParty.beings[runtimeId]?.hex == targetHex;
  }

  bool _canAttackPixelBeing(String visualId) {
    if (_freeBattleBlocked) return false;
    if (_storyDefeated) return false;
    final runtimeId = _pixelPartyRuntimeId(visualId);
    if (runtimeId == null) return false;
    final being = _playerParty.beings[runtimeId];
    return being != null &&
        being.isActive &&
        being.kind != SuroyPlayerBeingKind.kapre &&
        !_aswangSkillState.isBalatKayoActive(runtimeId) &&
        _combatTurn.phase == SuroyPveTurnPhase.player &&
        _canPlayerAttackAction(runtimeId);
  }

  Future<bool> _requestPixelAttack(
    String attackerVisualId,
    String attackId,
    String? targetVisualId,
    int? targetHex,
  ) async {
    final attackerId = _pixelPartyRuntimeId(attackerVisualId);
    if (attackerId == null || !_canAttackPixelBeing(attackerId)) {
      _blocked('This Being cannot ATTACK right now.');
      return false;
    }

    final attacker = _playerParty.beings[attackerId]!;
    final target = targetVisualId == null
        ? null
        : _pveState.enemies[targetVisualId];
    final bossTarget = targetVisualId == null
        ? null
        : _pveState.book1Bosses[targetVisualId];

    late final dynamic dulaAttack;
    try {
      dulaAttack = SuroyDulaGameplayParity.attackFor(
        kind: attacker.kind,
        attackId: attackId,
      );
    } catch (_) {
      _blocked(
        '${attacker.kind.name.toUpperCase()} — unknown copied Dula attack.',
      );
      return false;
    }

    _traceQaRuntime(
      'attackRequest',
      attackId: attackId,
      attacker: attacker,
      targetId: targetVisualId,
      range: SuroyDulaGameplayParity.maximumAttackDistance(dulaAttack),
    );

    final hostileTargetHex = target?.hex ?? bossTarget?.hex;
    if (hostileTargetHex != null &&
        !SuroyDulaGameplayParity.canAttack(
          attackerHex: attacker.hex,
          targetHex: hostileTargetHex,
          attack: dulaAttack,
          adjacency: _adjacency,
        )) {
      _blocked('${dulaAttack.name.toUpperCase()} target is out of Dula range.');
      return false;
    }

    if (targetHex != null &&
        !SuroyDulaGameplayParity.canAttack(
          attackerHex: attacker.hex,
          targetHex: targetHex,
          attack: dulaAttack,
          adjacency: _adjacency,
        )) {
      _blocked('${dulaAttack.name.toUpperCase()} target hex is out of Dula range.');
      return false;
    }

    setState(() {
      _selectedPlayerBeingId = attackerId;
      if ((target?.isActive ?? false) || (bossTarget?.isActive ?? false)) {
        _selectedGabaEnemyId = targetVisualId;
      }
      _beingMoveMode = false;
      _flashFloodTargetMode = false;
      _punsoTargetMode = false;
      _usokTargetMode = false;
      _ikotIkotTargetMode = false;
    });

    final wasReady = _canPlayerAttackAction(attackerId);
    final endgameActionsBefore = _endgameActionsRemaining;

    // M77.36C: damage-bearing copied Dula attacks may target a Book 1 boss
    // directly. Bosses stay outside ordinary GABA skill/runtime identity.
    if (bossTarget != null) {
      if (!bossTarget.isActive) {
        _blocked(bossTarget.isUpperBody
            ? 'That manifestation is already down.'
            : 'That boss target is already defeated.');
        return false;
      }
      if (attackId == 'tikbalang_wild_kick' &&
          attacker.kind == SuroyPlayerBeingKind.tikbalang) {
        final previousBoss = _pveState.book1Bosses[bossTarget.runtimeId]!;
        final previousUpper = _pveState.book1Bosses[
            SuroyBook1BiringanManananggalProgression.runtimeId];
        final result = _activeTikbalangSkillRuntime.useSipa(
          attacker: attacker,
          pveState: _pveState,
          skillState: _tikbalangSkillState,
          targetId: bossTarget.runtimeId,
          accessibleHexes: _currentAccessibleHexes,
          alliedOccupiedHexes: _activeAlliedHexes,
          forestAffinityActive: SuroyBook1HexAffinityRegistry.hasForest(
            mapId: widget.mapId,
            hex: attacker.hex,
          ),
          round: _combatTurn.round,
        );
        if (!result.applied) {
          _blocked(result.message);
          return false;
        }
        setState(() {
          if (result.pushDestination != null) {
            _gabaMoveFromHexById[bossTarget.runtimeId] = bossTarget.hex;
            _gabaMoveSerialById[bossTarget.runtimeId] =
                ++_gabaVisualEventSerial;
          }
          _pveState = result.pveState;
          final updatedBoss =
              _pveState.book1Bosses[bossTarget.runtimeId]!;
          _consumePlayerAttackAction(attacker.runtimeId);
          _captureBook1BossDeathPresentation(previousBoss, updatedBoss);
          if (bossTarget.isLowerBody &&
              updatedBoss.isDefeated &&
              previousUpper != null) {
            final upper = _pveState.book1Bosses[previousUpper.runtimeId];
            if (upper != null) {
              _captureBook1BossDeathPresentation(previousUpper, upper);
            }
          }
          if (!updatedBoss.isActive) _selectedGabaEnemyId = null;
          _controlledAttackIdByBeingId[attackerId] = attackId;
          _controlledAttackPulseByBeingId[attackerId] =
              (_controlledAttackPulseByBeingId[attackerId] ?? 0) + 1;
        });
        if ((bossTarget.boss == SuroyBook1EndgameBoss.tiyanak && _usesDavaoBossRound) ||
            (bossTarget.boss == SuroyBook1EndgameBoss.manananggal && _usesBiringanBossRound) ||
            (bossTarget.boss == SuroyBook1EndgameBoss.sirena &&
                _usesSiquijorSirenaBossRound)) {
          await _commitCompletedCanonicalDavaoPlayerAttack(
            preserveExistingPartySave: false,
          );
        }
        _blocked('TIKBALANG - SIPA: ${result.message}');
        final updatedBoss = _pveState.book1Bosses[bossTarget.runtimeId]!;
        if (updatedBoss.isUpperBody &&
            updatedBoss.isDefeated &&
            updatedBoss.respawnRound != null) {
          _blocked(
            'NANAI: Something still lingers beyond our sight… Stay watchful.',
          );
        }
        return wasReady;
      }
      final rawDamage = dulaAttack.damage;
      final damage = rawDamage is int ? rawDamage : 0;
      if (damage <= 0) {
        _blocked(
          '${dulaAttack.name.toUpperCase()} has no direct boss damage. '
          'Boss control/status semantics are not defined by this milestone.',
        );
        return false;
      }
      final previousBoss = _pveState.book1Bosses[bossTarget.runtimeId];
      final previousUpper = _pveState.book1Bosses[SuroyBook1BiringanManananggalProgression.runtimeId];
      setState(() {
        _pveState = const SuroyPveRuntime().damageBook1Boss(
          state: _pveState,
          runtimeId: bossTarget.runtimeId,
          damage: damage,
          round: _combatTurn.round,
        );
        _consumePlayerAttackAction(attacker.runtimeId);
        final updatedBoss = _pveState.book1Bosses[bossTarget.runtimeId];
        if (previousBoss != null && updatedBoss != null) {
          _captureBook1BossDeathPresentation(previousBoss, updatedBoss);
        }
        if (bossTarget.isLowerBody && updatedBoss != null && updatedBoss.isDefeated && previousUpper != null) {
          final upper = _pveState.book1Bosses[previousUpper.runtimeId];
          if (upper != null) _captureBook1BossDeathPresentation(previousUpper, upper);
        }
        if (!(updatedBoss?.isActive ?? false)) _selectedGabaEnemyId = null;
        _controlledAttackIdByBeingId[attackerId] = attackId;
        _controlledAttackPulseByBeingId[attackerId] =
            (_controlledAttackPulseByBeingId[attackerId] ?? 0) + 1;
      });
      if ((bossTarget.boss == SuroyBook1EndgameBoss.tiyanak && _usesDavaoBossRound) ||
          (bossTarget.boss == SuroyBook1EndgameBoss.manananggal && _usesBiringanBossRound) ||
          (bossTarget.boss == SuroyBook1EndgameBoss.sirena &&
              _usesSiquijorSirenaBossRound)) {
        await _commitCompletedCanonicalDavaoPlayerAttack(
          preserveExistingPartySave: false,
        );
      }
      final updatedBoss = _pveState.book1Bosses[bossTarget.runtimeId]!;
      _blocked(
        '${attacker.kind.name.toUpperCase()} - ${dulaAttack.name.toUpperCase()}: '
        'BOSS ${bossTarget.boss.name.toUpperCase()} '
        '${updatedBoss.hp}/${updatedBoss.maxHp} HP.',
      );
      if (updatedBoss.isUpperBody && updatedBoss.isDefeated && updatedBoss.respawnRound != null) {
        _blocked('NANAI: Something still lingers beyond our sight… Stay watchful.');
      }
      return wasReady;
    }

    switch (attackId) {
      // Basic/primary Dula attacks use the already-proven Suroy combat
      // runtimes for the selected Being and selected GABA target.
      case 'aswang_claw':
      case 'tikbalang_wild_kick':
      case 'manananggal_talon_slash':
      case 'duwende_stone_toss':
      case 'sirena_claw':
      case 'tiyanak_kagat':
      case 'kapre_heavy_strike':
        _attackNearestGaba();
        break;

      // Targeted secondary attacks.
      case 'aswang_pounce':
        _useTikTik();
        break;
      case 'tikbalang_lost_trail':
        if (targetHex == null) {
          _blocked('Choose a hex for IKOT-IKOT.');
          return false;
        }
        _useIkotIkotAtHex(targetHex);
        break;
      case 'tikbalang_branch_throw':
        _useHagisSanga();
        break;
      case 'manananggal_viscera_lash':
        _useHagupit();
        break;
      case 'sirena_luring_song':
        _useLuringSong();
        break;
      case 'tiyanak_tae_throw':
        _useTaeThrow();
        break;

      // Self-centered skills execute immediately when chosen.
      case 'aswang_balat_kayo':
        _useBalatKayo();
        break;
      case 'manananggal_pagaspas':
        _usePagaspas();
        break;
      case 'duwende_tabi_tabi_po':
        _useTabiTabiPo();
        break;
      case 'tiyanak_cry':
        _useBakho();
        break;

      // Hex-targeted Dula skills use the selected court hex directly.
      case 'kapre_smoke_burst':
        if (targetHex == null) {
          _blocked('Choose a hex for USOK.');
          return false;
        }
        _placeUsokAt(targetHex);
        break;
      case 'duwende_earth_ripple':
        if (targetHex == null) {
          _blocked('Choose a hex for PUNSO.');
          return false;
        }
        _placePunsoAt(targetHex);
        break;
      case 'sirena_water_lash':
        if (targetHex == null) {
          _blocked('Choose a hex for FLASH FLOOD.');
          return false;
        }
        _placeFlashFloodAt(targetHex);
        break;

      default:
        _blocked(
          '${attacker.kind.name.toUpperCase()} — this copied Dula attack '
          'is not mapped to Suroy yet.',
        );
        return false;
    }

    if (!mounted) return false;
    final accepted = _isEndgameCombat
        ? wasReady && _endgameActionsRemaining < endgameActionsBefore
        : wasReady && !_canPlayerAttackAction(attackerId);
    if (accepted) {
      setState(() {
        _controlledAttackIdByBeingId[attackerId] = attackId;
        _controlledAttackPulseByBeingId[attackerId] =
            (_controlledAttackPulseByBeingId[attackerId] ?? 0) + 1;
      });
    }
    return accepted;
  }

  Future<void> _attackSelectedHostile() async {
    final attackerId = _selectedActiveBeingId;
    final targetId = _selectedActiveGabaEnemyId;
    final attacker =
        attackerId == null ? null : _playerParty.beings[attackerId];
    final boss = targetId == null ? null : _pveState.book1Bosses[targetId];
    if (attacker != null && boss != null) {
      final attack = SuroyPlayerBasicAttackCatalog.forKind(attacker.kind);
      await _requestPixelAttack(
        attacker.runtimeId,
        attack.id,
        boss.runtimeId,
        boss.hex,
      );
      return;
    }
    await _attackNearestGaba();
  }

  String _pixelHudCoinName(String coinKey) {
    final raw = coinKey.contains(':') ? coinKey.split(':').last : coinKey;
    return raw.replaceAll('_', ' ').toUpperCase();
  }

  SuroyTraySnapshot get _presentedBattleTray =>
      _battleTray.forBattlePresentation(storyMode: widget.storyFacing && widget.freeBattle == null);

  List<SuroyPixelHudCoin> get _pixelHudTrayCoins {
    final entries = _presentedBattleTray.coinQuantities.entries
        .where((entry) => entry.value > 0)
        .toList(growable: false);
    return <SuroyPixelHudCoin>[
      for (final entry in entries)
        SuroyPixelHudCoin(
          name: _pixelHudCoinName(entry.key),
          coinKey: entry.key,
          qty: entry.value,
        ),
    ];
  }

  Widget _buildSuroyEndgameHud(
    int currentHex,
    List<Offset> centers,
    double figureRadius,
  ) {
    final selectedId = _selectedActiveBeingId;
    final selected =
        selectedId == null ? null : _playerParty.beings[selectedId];
    final targetId = _selectedActiveGabaEnemyId;
    final target = targetId == null ? null : _pveState.enemies[targetId];
    final bossTarget =
        targetId == null ? null : _pveState.book1Bosses[targetId];

    return SuroyEndgameHud(
      round: _combatTurn.round,
      playerPhase: _combatTurn.phase == SuroyPveTurnPhase.player,
      partyStatus:
          '${_playerParty.activeBeings.length}/$_totalPartyCount ACTIVE',
      gabaStatus:
          '${_pveState.activeEnemies.length} ACTIVE · WAVE $_endgameWaveCount/3',
      party: _endgameHudParty,
      onSelectBeing: _endgameHudSelectBeing,
      selectedBeingLabel: selected?.kind.name.toUpperCase() ?? 'NO ALLY',
      selectedBeingHp:
          selected == null ? '--' : '${selected.hp}/${selected.maxHp} HP',
      selectedMoveReady: _selectedCanMove,
      selectedAttackReady: _selectedCanAttack,
      selectedAlliedAi: _selectedIsEndgameAlliedAi,
      moveMode: _beingMoveMode,
      onMove: _selectedIsEndgameAlliedAi ||
              (!_selectedCanMove && !_beingMoveMode)
          ? null
          : _toggleEndgameMoveMode,
      attackLabel: _selectedBasicAttackName,
      onAttack: _selectedIsEndgameAlliedAi ||
              !_selectedCanAttack ||
              (target == null && bossTarget == null)
          ? null
          : _attackSelectedHostile,
      onPass: _endgameCanPass ? _endPlayerPhase : null,
      skills: _endgameHudSkills,
      tray: _presentedBattleTray,
      targetLabel: target?.being.name.toUpperCase() ??
          bossTarget?.boss.name.toUpperCase(),
      targetHp: target != null
          ? '${target.hp}/${target.maxHp} HP'
          : bossTarget == null
              ? null
              : '${bossTarget.hp}/${bossTarget.maxHp} HP',
      objective: _endgameHudObjective(currentHex),
      warning: _persistenceWarning,
      selectedBeingCenter: selected == null ? null : centers[selected.hex],
      selectedBeingFigureSize: selected == null
          ? figureRadius * 2
          : _endgameFigureSize(figureRadius, selected.kind),
      onExit: () => Navigator.maybePop(context),
      qaLabel: widget.qaPreset != null
          ? 'SUROY ENDGAME QA · ${_definition.displayName.toUpperCase()}'
          : null,
      onDetails: selected == null
          ? null
          : () => _blocked(
                '${selected.kind.name.toUpperCase()} DETAILS — '
                '${selected.hp}/${selected.maxHp} HP',
              ),
    );
  }

  // M77.36K.10.29: one presentation/campaign path for Story and both QA routes.
  bool _chapter16PreludeActive = false;
  bool _chapter16PreludeBusy = false;
  bool _chapter16PreludeUnavailable = false;
  bool _chapter16DavaoRouted = false;
  int _chapter16Panel = 0;
  String? _chapter16PreludeError;
  SuroyChapter16PreludeProgress? _chapter16RetryProgress;

  Future<void> _loadChapter16StoryPrelude(
    SuroyBook1ExplorationState exploration, SuroyTraySnapshot tray,
    SuroyPlayerPartySnapshot? savedParty,
  ) async {
    final campaign = _campaign!;
    _chapter16PreludeActive = true;
    try {
      final progress = SuroyChapter16PreludeProgress.read(campaign);
      final hasProgress = campaign.storyFlags.any((f) => f.startsWith(SuroyChapter16PreludeProgress.prefix));
      if (tray.signature.isEmpty || (savedParty != null &&
          (savedParty.mapId != widget.mapId || savedParty.traySignature != tray.signature)) ||
          (hasProgress && savedParty == null)) {
        throw StateError('The saved Chapter 16 party is unavailable.');
      }
      // Production opening uses authored domain data, never a QA preset.
      // A matching reached party remains authoritative (no healing on resume).
      const opening = SuroyChapter16StoryOpening();
      _playerParty = opening.party;
      _resolvedObjectiveDefinition = null;
      _objectiveState = null;
      _pressureState = const SuroyObjectivePressureState();
      _pveState = const SuroyPveRuntimeState();
      _endgameActionsRemaining = 5;
      _loading = true;
      _campaign = campaign;
      _battleTray = tray;
      _loadedTraySignature = tray.signature;
      _bookState = exploration;
      if (savedParty != null) _playerParty = savedParty.party;
      _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
      _combatTurn = SuroyPveTurnState.begin(
        _playerParty.activeBeings.map((being) => being.runtimeId));
      // Validate the full roster without healing or manifesting missing members.
      const SuroyBook1DavaoArrivalFactory().relocate(_playerParty);
      if (savedParty == null && !await widget.partyRepository.saveForMap(
        mapId: widget.mapId, traySignature: tray.signature, party: _playerParty)) {
        throw StateError('The Chapter 16 party could not be saved.');
      }
      final previous = await const SuroyBook1EndgameRuntimeStateRepository()
          .loadForPhase(SuroyBook1EndgamePhase.ch16SiquijorPreTeleport.name);
      if (previous != null && (previous.mapId != widget.mapId ||
          previous.traySignature != tray.signature)) {
        throw StateError('The saved pre-teleport identity does not match the party.');
      }
      _consumedCanonicalOneShotIds = previous?.consumedOneShotIds ?? const <String>{};
      if (_consumedCanonicalOneShotIds.contains(SuroyBook1DavaoArrivalFactory.oneShotId)) {
        throw StateError('The saved departure checkpoint is inconsistent.');
      }
      if (!mounted) return;
      setState(() {
        _chapter16QaBeat = progress.beat;
        _chapter16Panel = progress.panel;
        _loading = false;
      });
      if (progress.beat == 16) await _departChapter16ForDavao();
    } on Object {
      if (!mounted) return;
      setState(() {
        _chapter16PreludeUnavailable = true;
        _chapter16PreludeError = 'The saved Chapter 16 scene is unavailable. Progress was not reset.';
        _loading = false;
      });
    }
  }

  void _advanceChapter16QaBeat() {
    if (_chapter16QaBeat >= 16) return;
    _commitChapter16Progress(SuroyChapter16PreludeProgress(
      beat: _chapter16QaBeat, panel: _chapter16Panel).advance());
  }

  Future<void> _commitChapter16Progress(SuroyChapter16PreludeProgress next) async {
    if (!mounted || _chapter16PreludeBusy || _chapter16PreludeUnavailable) return;
    setState(() { _chapter16PreludeBusy = true; _chapter16PreludeError = null; });
    try {
      final campaign = next.stamp(_campaign!);
      if (!widget.isEphemeralQa) await widget.campaignRepository.saveCampaign(campaign);
      if (!mounted) return;
      setState(() {
        _campaign = campaign;
        _chapter16QaBeat = next.beat;
        _chapter16Panel = next.panel;
        _chapter16RetryProgress = null;
        _chapter16PreludeBusy = false;
      });
      if (next.beat == 16) await _departChapter16ForDavao();
    } on Object {
      if (!mounted) return;
      setState(() {
        _chapter16PreludeBusy = false;
        _chapter16RetryProgress = next;
        _chapter16PreludeError = 'The scene could not be saved. Retry to continue.';
      });
    }
  }

  Future<void> _departChapter16ForDavao() async {
    if (!mounted || _chapter16PreludeBusy || _chapter16DavaoRouted ||
        _chapter16QaBeat != 16 || _chapter16PreludeUnavailable) return;
    setState(() { _chapter16PreludeBusy = true; _chapter16PreludeError = null; });
    try {
      final arrival = const SuroyBook1DavaoArrivalFactory().prepare(
        campaign: _campaign!, party: _playerParty, exploration: _bookState,
        traySignature: _loadedTraySignature,
        objective: _activeCombatModifiers.applyToObjective(SuroyBook1EndgameDavaoProfile.objective),
        objectiveSeed: widget.objectiveSeed,
        consumedOneShotIds: _consumedCanonicalOneShotIds);
      if (!widget.isEphemeralQa) {
        await SuroyBook1DavaoArrivalService(
          partyRepository: widget.partyRepository, explorationRepository: widget.repository,
          campaignRepository: widget.campaignRepository).commit(arrival);
      }
      if (!mounted) return;
      _chapter16DavaoRouted = true;
      Navigator.of(context).pushReplacement<void, void>(PageRouteBuilder<void>(
        transitionDuration: const Duration(milliseconds: 450),
        pageBuilder: (context, animation, secondaryAnimation) => SuroyAdventureHexMapScreen(
          mapId: SuroyBook1MapIds.davao, storyFacing: true,
          objectiveSeed: widget.objectiveSeed, encounterDifficulty: widget.encounterDifficulty,
          encounterModifiers: widget.encounterModifiers,
          repository: widget.repository, campaignRepository: widget.campaignRepository,
          trayRepository: widget.trayRepository, partyRepository: widget.partyRepository,
          qaPreset: widget.isEphemeralQa ? SuroyEndgameQaPreset.canonicalPhase : null,
          qaCanonicalPhase: widget.isEphemeralQa ? SuroyBook1EndgamePhase.ch16DavaoArrival : null,
          davaoArrival: arrival),
        transitionsBuilder: (context, animation, secondaryAnimation, child) =>
            FadeTransition(opacity: animation, child: child)));
    } on Object {
      if (!mounted) return;
      setState(() {
        _chapter16PreludeBusy = false;
        _chapter16PreludeError = 'The journey could not be saved. Retry to continue.';
      });
    }
  }

  void _applyDavaoArrivalRuntime(SuroyBook1EndgameDecodedRuntimeState runtime) {
    if (!_applyCanonicalDavaoRuntime(
      phase: SuroyBook1EndgamePhase.ch16DavaoArrival, restored: runtime)) {
      throw StateError('Davao arrival failed canonical runtime apply.');
    }
  }

  void _loadDavaoQaHandoff(SuroyBook1DavaoArrival arrival) {
    if (widget.mapId != SuroyBook1MapIds.davao ||
        widget.qaCanonicalPhase != SuroyBook1EndgamePhase.ch16DavaoArrival) {
      throw StateError('Davao handoff identity does not match the Court.');
    }
    _campaign = arrival.campaign;
    _playerParty = arrival.party;
    _bookState = arrival.exploration;
    _loadedTraySignature = arrival.runtime.traySignature;
    _battleTray = const SuroyTraySnapshot();
    _selectedPlayerBeingId = _playerParty.firstActive?.runtimeId;
    _resolvedObjectiveDefinition = _activeCombatModifiers.applyToObjective(SuroyBook1EndgameDavaoProfile.objective);
    _applyDavaoArrivalRuntime(arrival.runtime);
    setState(() => _loading = false);
    _announceDavaoArrival();
  }

  void _announceDavaoArrival() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      OrientationPolicy.applyCourtPolicy();
      _blocked(const SuroyBook1EndgameNanaiCues().messageFor(SuroyBook1EndgamePhase.ch16DavaoArrival));
    });
  }

  Widget _buildChapter16SiquijorQaScene(int currentHex) {
    if (_chapter16QaBeat >= 16 || _chapter16PreludeUnavailable) {
      return PisonetScreenScaffold(title: 'BOOK 1', baybayin: '',
        body: _chapter16PreludeError == null
          ? const Center(child: CircularProgressIndicator())
          : SuroyBattlePanel(title: 'JOURNEY UNAVAILABLE',
              message: _chapter16PreludeError!, actions: [
                if (!_chapter16PreludeUnavailable) PisonetOrnateButton(
                  key: const Key('k29_departure_retry'), primary: true,
                  icon: Icons.replay_rounded, onPressed: _departChapter16ForDavao, label: 'RETRY'),
                PisonetOrnateButton(icon: Icons.arrow_back_rounded,
                  onPressed: () => Navigator.of(context).maybePop(), label: 'BACK'),
              ]));
    }
    final controls = const SuroyPixelCourtControls(
      cameraLocked: true,
      showHexBorders: false,
      showHexNumbers: false,
      paused: true,
      round: 1,
      mayaTurn: true,
      actionsRemaining: 0,
      showFogOfWar: false,
      onFeedback: _noopChapter16Feedback,
    );

    // M77.4: the court carries physical staging only. Narrative context lives
    // in a dedicated Visual Novel cutscene layer and cross-fades into/out of
    // the live court inserts. Kapre is withheld until the shield beat.
    final visibleParty = _playerParty.activeBeings
        .where(
          (being) =>
              being.kind != SuroyPlayerBeingKind.kapre ||
              _chapter16QaBeat >= 12,
        )
        .toList(growable: false);

    final sceneBeings = <SuroyPixelCourtVisualBeing>[
      for (final being in visibleParty)
        SuroyPixelCourtVisualBeing(
          instanceId: being.runtimeId,
          beingId: being.kind.name,
          ownerId: 'player_a',
          hex: switch (being.kind) {
            SuroyPlayerBeingKind.aswang => 5,
            SuroyPlayerBeingKind.duwende => 2,
            SuroyPlayerBeingKind.tikbalang => 1,
            SuroyPlayerBeingKind.kapre => 8,
            _ => being.hex,
          },
          hp: being.hp,
          maxHp: being.maxHp,
          playerControllable: false,
          summonOnMount: false,
        ),
    ];

    return Scaffold(
      backgroundColor: const Color(0xFF030708),
      body: SafeArea(
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            Positioned.fill(
              child: SuroyPixelCourt(
                mapAsset: _definition.assetPath,
                controls: controls,
                initialSelectedHex: currentHex,
                liveGameplay: true,
                beings: sceneBeings,
              ),
            ),
            Positioned.fill(
              child: _Chapter16Scene1OpeningCutscene(
                mapAsset: _definition.assetPath,
                beat: _chapter16QaBeat,
                panel: _chapter16Panel,
                sceneBeings: sceneBeings,
                onAdvance: _advanceChapter16QaBeat,
                onExit: () => Navigator.of(context).maybePop(),
              ),
            ),
            if (_chapter16PreludeBusy || _chapter16PreludeError != null)
              Positioned.fill(child: ColoredBox(color: const Color(0xAA000000),
                child: Center(child: _chapter16PreludeError == null
                  ? const CircularProgressIndicator()
                  : Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                      Text(_chapter16PreludeError!, style: const TextStyle(color: MythicColors.ink)),
                      FilledButton(
                        style: SuroyUi.primaryButton(context, compact: true),key: const Key('k29_progress_retry'),
                        onPressed: () => _commitChapter16Progress(_chapter16RetryProgress!),
                        child: const Text('RETRY')),
                    ])))),
          ],
        ),
      ),
    );
  }

  static void _noopChapter16Feedback(String _) {}

  @override
  Widget build(BuildContext context) {
    final battlefield = _buildBattlefield(context);
    if (widget.freeBattle != null) {
      return PopScope(canPop: false,
        onPopInvokedWithResult: (didPop, result) { if (!didPop) _pauseFreeBattle(); },
        child: Stack(fit: StackFit.expand, children: [
          TickerMode(enabled: !_freeBattleBlocked,
            child: ExcludeFocus(excluding: _freeBattleBlocked,
              child: ExcludeSemantics(excluding: _freeBattleBlocked,
                child: AbsorbPointer(absorbing: _freeBattleBlocked, child: battlefield)))),
          if (_freeBattleBlocked) ...[
            const ModalBarrier(dismissible: false, color: Color(0x88000000)),
            _buildFreeBattlePanel(),
          ],
        ]));
    }
    if (_loading || !_storyDefeated) return battlefield;
    _automaticTurnHandoff.cancel();
    return Stack(fit: StackFit.expand, children: [
      TickerMode(key: const Key('suroy_defeat_paused'),
        enabled: false, child: ExcludeFocus(child: ExcludeSemantics(
        child: AbsorbPointer(key: const Key('suroy_defeat_battlefield_blocker'),
          child: battlefield),
      ))),
      const ModalBarrier(key: Key('suroy_story_defeat_scrim'),
        dismissible: false, color: Color(0x88000000)),
      _buildStoryDefeat(),
    ]);
  }

  Widget _buildBattlefield(BuildContext context) {
    if (_tiyanakTransitionBlackout) {
      return const Material(color: Colors.black, child: SizedBox.expand());
    }
    if (_manananggalTransitionBlackout) {
      return const Material(color: Colors.black, child: SizedBox.expand());
    }
    final map = _bookState.forMap(widget.mapId);
    final current = map.currentHex ?? _definition.startHex;
    final visible = _endgameVisibleNow(current);

    if (_chapter16PreludeActive && !_loading) {
      // Presentation keeps the authored scene focus; saved exploration is untouched.
      return _buildChapter16SiquijorQaScene(3);
    }

    final courtSurface = _loading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                final size = Size(
                  constraints.maxWidth,
                  constraints.maxHeight,
                );
                final courtLayout = _suroyCourtLayout(size);
                final centers = courtLayout.centers;
                final radius = courtLayout.hitRadius;
                final ikotIkotLegalTargetHexes = _legalIkotIkotTargetHexes;

                final fogHexes = <SuroyFogMaskHex>[];
                for (var hex = 0; hex < _hexCount; hex++) {
                  final projection =
                      const SuroyFogOfWarProjector().project(
                    hex: hex,
                    exploration: map,
                    accessProfile: _activeProfile,
                    storyFlags: _activeStoryFlags,
                    visibleNow: visible,
                  );
                  fogHexes.add(
                    SuroyFogMaskHex(
                      center: centers[hex],
                      radius: radius,
                      polygon: courtLayout.polygons[hex],
                      discovered: projection.discovered,
                      visibleNow: projection.visibleNow,
                      accessible: projection.accessible,
                    ),
                  );
                }

                return Stack(
                  fit: StackFit.expand,
                  children: [
                    Image.asset(
                      _definition.assetPath,
                      fit: BoxFit.cover,
                      alignment: Alignment.center,
                    ),
                    SuroyCourt3x10Renderer(
                      layout: courtLayout,
                      activeHex: current,
                      highlightedHexes: _ikotIkotTargetMode
                          ? ikotIkotLegalTargetHexes
                          : _beingMoveMode
                              ? <int>{
                                  for (final hex in _adjacency[
                                          _playerParty
                                              .beings[_selectedActiveBeingId]
                                              ?.hex] ??
                                      const <int>{})
                                    hex,
                                }
                              : const <int>{},
                    ),
                    for (var hex = 0; hex < _hexCount; hex++)
                      Positioned(
                        left: centers[hex].dx - radius,
                        top: centers[hex].dy - radius,
                        width: radius * 2,
                        height: radius * 2,
                        child: Semantics(
                          button: true,
                          label:
                              'Hex ${SuroyHexRules.displayNumber(hex)}',
                          child: GestureDetector(
                            key: Key('m19_hex_$hex'),
                            behavior: HitTestBehavior.translucent,
                            onTap: () {
                              if (_usokTargetMode) {
                                _placeUsokAt(hex);
                              } else if (_flashFloodTargetMode) {
                                _placeFlashFloodAt(hex);
                              } else if (_punsoTargetMode) {
                                _placePunsoAt(hex);
                              } else if (_ikotIkotTargetMode) {
                                _useIkotIkotAtHex(hex);
                              } else if (_beingMoveMode) {
                                _moveSelectedBeingTo(hex);
                              } else {
                                _moveTo(hex);
                              }
                            },
                            child: Stack(
                              fit: StackFit.expand,
                              children: <Widget>[
                                if (_sirenaSkillState.waterHexes.contains(hex))
                                  const DecoratedBox(
                                    key: Key('m53_flash_flood_hex_overlay'),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0x443A8FD8),
                                    ),
                                  ),
                                if (_kapreSkillState.usokHexes.contains(hex))
                                  const DecoratedBox(
                                    key: Key('m45_usok_hex_overlay'),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: Color(0x443A3A3A),
                                    ),
                                  ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    for (final marker
                        in SuroyBook1MarkerCatalog.forMap(widget.mapId))
                      if (const SuroyAdventureMarkerProjector()
                              .project(
                                marker: marker,
                                exploration: map,
                                accessProfile: _activeProfile,
                                storyFlags: _activeStoryFlags,
                                visibleNow: visible,
                              )
                              .visible &&
                          (_campaign == null ||
                              !const SuroyAdventureMarkerActivationService()
                                  .isCompleted(marker, _campaign!)))
                        Positioned(
                          left: centers[marker.hex].dx - 34,
                          top: centers[marker.hex].dy - 48,
                          width: 68,
                          child: GestureDetector(
                            key: Key('m21_activate_${marker.id}'),
                            onTap: () => _activateMarker(marker),
                            child: _AdventureMarkerBadge(marker: marker),
                          ),
                        ),
                    SuroyFogOfWarOverlay(
                      hexes: fogHexes,
                      terrainVeil: true,
                    ),
                    if (!_isEndgameCombat && !widget.isEphemeralQa)
                    Positioned(
                      left: 12,
                      right: 12,
                      top: 12,
                      child: IgnorePointer(
                        child: Row(
                          children: [
                            _MapStatusChip(
                              key: const Key('m19_current_hex'),
                              label:
                                  'HEX ${SuroyHexRules.displayNumber(current)}',
                            ),
                            const SizedBox(width: 8),
                            _MapStatusChip(
                              key: const Key('m38_combat_round'),
                              label: 'ROUND ${_combatTurn.round}',
                            ),
                            const SizedBox(width: 8),
                            _MapStatusChip(
                              key: const Key('m48_difficulty_status'),
                              label:
                                  'DIFFICULTY ${SuroyEncounterDifficultyCatalog.labelFor(widget.encounterDifficulty)}',
                            ),
                            const SizedBox(width: 8),
                            _MapStatusChip(
                              label:
                                  '${map.discoveredHexes.length}/$_hexCount DISCOVERED',
                            ),
                            if (_beingMoveMode) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m37_move_mode_status'),
                                label: 'MOVE BEING',
                              ),
                            ],
                            if (_selectedKapreNakaugatActive) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m46_nakaugat_status'),
                                label:
                                    'NAKAUGAT +${_activeCombatModifiers.nakaugatHealPerRound}',
                              ),
                            ],
                            if (_flashFloodTargetMode) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m53_flash_flood_target_mode'),
                                label: 'FLASH FLOOD TARGET',
                              ),
                            ],
                            if (_selectedSirenaInWater) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m53_water_travel_status'),
                                label: 'WATER TRAVEL',
                              ),
                            ],                            if (_punsoTargetMode) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m52_punso_target_mode'),
                                label: 'PUNSO TARGET',
                              ),
                            ],
                            if (_selectedGabaMoveDisabled) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m52_punso_rooted_status'),
                                label: 'PUNSO - MOVE BLOCKED',
                              ),
                            ],
                            if (_selectedIsDuwende &&
                                _duwendeSkillState.tabiTabiShieldByBeingId
                                    .isNotEmpty) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m52_tabi_shield_status'),
                                label:
                                    'TABI SHIELD ${_duwendeSkillState.tabiTabiShieldByBeingId.length}',
                              ),
                            ],                            if (_usokTargetMode) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m45_usok_target_mode'),
                                label: 'USOK TARGET',
                              ),
                            ],
                            if (_kapreSkillState.hasActiveUsok) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m45_usok_active'),
                                label:
                                    'USOK ${_kapreSkillState.usokCloud!.remainingRoundTransitions}',
                              ),
                            ],
                            if (_selectedTikbalangForestAffinity) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m44_ligaw_na_landas_status'),
                                label: 'LIGAW NA LANDAS',
                              ),
                            ],                            if (_ikotIkotTargetMode) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m77_27_2_ikot_target_mode'),
                                label: 'IKOT-IKOT TARGET Â· ${ikotIkotLegalTargetHexes.length} HEXES',
                              ),
                            ],
                            if (_selectedGabaHasPaikotIkot) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m44_paikot_ikot_status'),
                                label: 'PAIKOT-IKOT',
                              ),
                            ],
                            if (_selectedAswangAmoyDugoActive) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m43_amoy_dugo_status'),
                                label: 'AMOY DUGO',
                              ),
                            ],
                            if (_selectedBalatKayoActive) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m42_balat_kayo_status'),
                                label: 'BALAT-KAYO',
                              ),
                            ],
                            if (_bakhoMobilityHexes.isNotEmpty) ...<Widget>[
                              const SizedBox(width: 8),
                              const _MapStatusChip(
                                key: Key('m39_bakho_status'),
                                label: 'BAKHO ACTIVE',
                              ),
                            ],
                            if (_selectedIsManananggal &&
                                _manananggalSkillState.isPagaspasOnCooldown(
                                  _selectedActiveBeingId!,
                                  _combatTurn.round,
                                )) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m51_pagaspas_cooldown'),
                                label:
                                    'PAGASPAS R${_manananggalSkillState.pagaspasReadyRound(_selectedActiveBeingId!)}',
                              ),
                            ],                            if (_pveState.activeEnemies.isNotEmpty) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m40_target_status'),
                                label: _selectedGabaLabel,
                              ),
                            ],
                            if (_pveState.activeEnemies.isNotEmpty &&
                                _selectedActiveBeingId != null) ...<Widget>[
                              const SizedBox(width: 8),
                              _MapStatusChip(
                                key: const Key('m38_action_status'),
                                label:
                                    'M:${_selectedCanMove ? "READY" : "USED"} '
                                    'A:${_selectedCanAttack ? "READY" : "USED"}',
                              ),
                            ],
                          ],
                        ),
                      ),
                    ),
                    ..._playerParty.activeBeings.map(
                      (being) {
                        final figureSize = _usesSuroyEndgameCourtPresentation
                            ? _endgameFigureSize(radius, being.kind)
                            : 36.0;
                        return Positioned(
                          key: Key('m35_player_hex_${being.hex}'),
                          left: centers[being.hex].dx - figureSize / 2,
                          top: centers[being.hex].dy - figureSize * .72,
                          child: GestureDetector(
                            onTap: () {
                              setState(() {
                                _selectedPlayerBeingId = being.runtimeId;
                              });
                            },
                            child: _usesSuroyEndgameCourtPresentation
                                ? SuroyEndgameBeingFigure(
                                    key: Key('m76_figure_${being.runtimeId}'),
                                    beingId: being.kind.name,
                                    hp: being.hp,
                                    maxHp: being.maxHp,
                                    selected: _selectedPlayerBeingId ==
                                        being.runtimeId,
                                    size: figureSize,
                                  )
                                : SuroyPlayerBeingMarker(being: being),
                          ),
                        );
                      },
                    ),
                    ..._playerParty.activeBeings
                        .where((being) => being.hasSplitBody)
                        .map(
                          (being) => Positioned(
                            key: Key(
                              'm49_manananggal_lower_hex_${being.secondaryHex}',
                            ),
                            left: centers[being.secondaryHex!].dx - 15.0,
                            top: centers[being.secondaryHex!].dy - 15.0,
                            child: GestureDetector(
                              onTap: () {
                                setState(() {
                                  _selectedPlayerBeingId = being.runtimeId;
                                });
                              },
                              child: _ManananggalLowerBodyMarker(
                                being: being,
                              ),
                            ),
                          ),
                        ),                    ..._pveState.activeEnemies.map(
                      (enemy) {
                        final selected =
                            _selectedActiveGabaEnemyId == enemy.runtimeId;
                        return Positioned(
                          key: Key('m33_enemy_hex_${enemy.hex}'),
                          left: centers[enemy.hex].dx - 18.0,
                          top: centers[enemy.hex].dy - 18.0,
                          child: Semantics(
                            button: true,
                            selected: selected,
                            label:
                                'Select GABA ${enemy.being.name} target',
                            child: GestureDetector(
                              key: Key(
                                'm40_target_${enemy.runtimeId}',
                              ),
                              onTap: () {
                                setState(() {
                                  _selectedGabaEnemyId = enemy.runtimeId;
                                });
                              },
                              child: Container(
                                padding: const EdgeInsets.all(3),
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  border: selected
                                      ? Border.all(
                                          color: const Color(0xFFFFD36A),
                                          width: 2.5,
                                        )
                                      : null,
                                ),
                                child: SuroyPveEnemyMarker(enemy: enemy),
                              ),
                            ),
                          ),
                        );
                      },
                    ),
                    if (_ikotIkotTargetMode)
                      for (final hex in ikotIkotLegalTargetHexes)
                        Positioned(
                          key: Key('m77_27_2_ikot_hex_$hex'),
                          left: centers[hex].dx - radius,
                          top: centers[hex].dy - radius,
                          width: radius * 2,
                          height: radius * 2,
                          child: Semantics(
                            button: true,
                            label:
                                'Ikot-Ikot target hex ${SuroyHexRules.displayNumber(hex)}',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () => _useIkotIkotAtHex(hex),
                              child: const SizedBox.expand(),
                            ),
                          ),
                        ),
                    if (_pveState.activeEnemies.isNotEmpty &&
                        !_isEndgameCombat &&
                        !widget.isEphemeralQa)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: _isEndgameCombat
                            ? (_resolvedObjectiveDefinition != null ? 166 : 88)
                            : (_resolvedObjectiveDefinition != null ? 122 : 12),
                        child: Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: <Widget>[
                            Semantics(
                              label: 'BEING ATTACK',
                              child: ElevatedButton(
                                style: SuroyUi.primaryButton(context, compact: true),
                                key: const Key('m34_attack_gaba'),
                                onPressed:
                                    _selectedCanAttack ? _attackNearestGaba : null,
                                child: Text(_selectedBasicAttackName.toUpperCase()),
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: SuroyUi.secondaryButton(context, compact: true),
                              key: const Key('m37_move_being'),
                              onPressed: _selectedCanMove
                                  ? () {
                                      setState(() {
                                        _beingMoveMode = !_beingMoveMode;
                                        _usokTargetMode = false;
                                        _punsoTargetMode = false;
                                        _flashFloodTargetMode = false;
                                        _ikotIkotTargetMode = false;
                                      });
                                    }
                                  : null,
                              child: Text(
                                _beingMoveMode ? 'CANCEL MOVE' : 'MOVE BEING',
                              ),
                            ),
                            if (_selectedIsSirena) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m53_flash_flood'),
                                onPressed: _selectedCanAttack &&
                                        !_sirenaSkillState
                                            .hasActiveFlashFlood(
                                          _selectedActiveBeingId!,
                                        )
                                    ? _beginFlashFloodTargeting
                                    : null,
                                child: Text(
                                  _flashFloodTargetMode
                                      ? 'CANCEL FLOOD'
                                      : 'FLASH FLOOD',
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m53_luring_song'),
                                onPressed: _selectedCanAttack &&
                                        !_sirenaSkillState
                                            .isLuringSongOnCooldown(
                                          _selectedActiveBeingId!,
                                          _combatTurn.round,
                                        )
                                    ? _useLuringSong
                                    : null,
                                child: const Text('LURING SONG'),
                              ),
                            ],                            if (_selectedIsDuwende) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m52_punso'),
                                onPressed: _selectedCanAttack &&
                                        !_duwendeSkillState.isPunsoOnCooldown(
                                          _selectedActiveBeingId!,
                                          _combatTurn.round,
                                        )
                                    ? _beginPunsoTargeting
                                    : null,
                                child: Text(
                                  _punsoTargetMode
                                      ? 'CANCEL PUNSO'
                                      : 'PUNSO',
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m52_tabi_tabi_po'),
                                onPressed: _selectedCanAttack &&
                                        !_duwendeSkillState
                                            .isTabiTabiOnCooldown(
                                          _selectedActiveBeingId!,
                                          _combatTurn.round,
                                        )
                                    ? _useTabiTabiPo
                                    : null,
                                child: const Text('TABI-TABI PO'),
                              ),
                            ],                            if (_selectedIsManananggal) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m50_hagupit'),
                                onPressed:
                                    _selectedCanAttack ? _useHagupit : null,
                                child: const Text('HAGUPIT'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m51_pagaspas'),
                                onPressed: _selectedCanAttack &&
                                        !_manananggalSkillState
                                            .isPagaspasOnCooldown(
                                          _selectedActiveBeingId!,
                                          _combatTurn.round,
                                        )
                                    ? _usePagaspas
                                    : null,
                                child: const Text('PAGASPAS'),
                              ),
                            ],                            if (_selectedIsKapre) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m45_usok'),
                                onPressed: _selectedCanStartUsok
                                    ? _beginUsokTargeting
                                    : null,
                                child: Text(
                                  _usokTargetMode
                                      ? 'CANCEL USOK'
                                      : 'USOK',
                                ),
                              ),
                            ],
                            if (_selectedIsTikbalang) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m44_ikot_ikot'),
                                onPressed: _selectedCanAttack
                                    ? _beginIkotIkotTargeting
                                    : null,
                                child: Text(
                                  _ikotIkotTargetMode
                                      ? 'CANCEL IKOT-IKOT'
                                      : 'IKOT-IKOT',
                                ),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m44_hagis_sanga'),
                                onPressed:
                                    _selectedCanAttack ? _useHagisSanga : null,
                                child: const Text('HAGIS-SANGA'),
                              ),
                            ],
                            if (_selectedIsAswang) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m42_tik_tik'),
                                onPressed:
                                    _selectedCanAttack ? _useTikTik : null,
                                child: const Text('TIK-TIK'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m42_balat_kayo'),
                                onPressed: _selectedCanAttack ||
                                        (!_selectedBalatKayoActive &&
                                            _canPlayerAttackAction(
                                              _selectedActiveBeingId!,
                                            ))
                                    ? _useBalatKayo
                                    : null,
                                child: const Text('BALAT-KAYO'),
                              ),
                            ],
                            if (_selectedIsTiyanak) ...<Widget>[
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m39_tae_throw'),
                                onPressed:
                                    _selectedCanAttack ? _useTaeThrow : null,
                                child: const Text('TAE THROW'),
                              ),
                              const SizedBox(width: 8),
                              OutlinedButton(
                                style: SuroyUi.secondaryButton(context, compact: true),
                                key: const Key('m39_bakho'),
                                onPressed:
                                    _selectedCanAttack ? _useBakho : null,
                                child: const Text('BAKHO'),
                              ),
                            ],
                            const SizedBox(width: 8),
                            OutlinedButton(
                              style: SuroyUi.secondaryButton(context, compact: true),
                              key: const Key('m34_gaba_turn'),
                              onPressed: _runGabaTurn,
                              child: const Text('GABA TURN'),
                            ),
                          ],
                        ),
                      ),
                    if (!_isEndgameCombat &&
                        !widget.isEphemeralQa &&
                        _resolvedObjectiveDefinition != null &&
                        _objectiveState != null)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: _isEndgameCombat
                            ? (_persistenceWarning == null ? 82 : 150)
                            : (_persistenceWarning == null ? 12 : 84),
                        child: SuroyStoryObjectiveHud(
                          definition: _resolvedObjectiveDefinition!,
                          state: _objectiveState!,
                          currentHex: current,
                          onInteract: () => _runObjectiveInteraction(current),
                          onHoldPosition: () =>
                              _holdObjectivePosition(current),
                          onRetry: _retryObjective,
                        ),
                      ),
                    if (!_isEndgameCombat &&
                        _persistenceWarning != null &&
                        !widget.isEphemeralQa)
                      Positioned(
                        left: 12,
                        right: 12,
                        bottom: _isEndgameCombat ? 78 : 12,
                        child: Material(
                          color: const Color(0xDD351D16),
                          child: Padding(
                            padding: const EdgeInsets.all(10),
                            child: Text(
                              _persistenceWarning!,
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                color: Color(0xFFFFC6A5),
                              ),
                            ),
                          ),
                        ),
                      ),
                    if (_isEndgameCombat)
                      Positioned.fill(
                        child: _buildSuroyEndgameHud(current, centers, radius),
                      ),
                  ],
                );
              },
            );


    // M76.16.3 recovery: mount the already-approved pixel-matched Court 15/16/17
    // presentation from the frozen Suroy-owned fork.  This fork is a physical
    // copy under features/suroy; it does not import the live Dula feature.
    if (_isEndgameCombat) {
      final selectedId = _selectedActiveBeingId;
      final selected =
          selectedId == null ? null : _playerParty.beings[selectedId];
      final objective = _endgameHudObjective(current);
      final energyCharge =
          (3 + ((_combatTurn.round - 1) * 2)).clamp(0, 5).toInt();

      if (_kaptanBattle == null) _scheduleExhaustedPlayerTurn();
      return SuroyActionPresentationScope(
        activity: _actionPresentationActivity,
        child: PopScope(
          canPop: !_manananggalPanActive &&
              !_sirenaHoldTransitionActive && !_sirenaIntroductionActive &&
              !_kapreDefeatCinematicActive &&
              !_alitaptapCinematicActive &&
              !_baleteCoinCinematicActive &&
              !_revealedCourtRefusalActive &&
              !_kaptanTutorialActive && !_kaptanTributeSelectionActive &&
              !_showChapter20Farewell && !_showChapter20Fade,
          child: Stack(
            fit: StackFit.expand,
            children: <Widget>[
              AbsorbPointer(
                key: const Key('k38_manananggal_pan_input'),
                absorbing:
                    _manananggalPanActive || _sirenaHoldTransitionActive ||
                    _sirenaIntroductionActive ||
                    _kapreDefeatCinematicActive ||
                    _alitaptapCinematicActive ||
                    _baleteCoinCinematicActive ||
                    _revealedCourtRefusalActive ||
                    _kaptanFarewellActive ||
                    _showChapter20Farewell || _showChapter20Fade ||
                    _kaptanTributeAnimationActive,
                child: SuroyTiyanakDefeatImpact(
        active: _tiyanakDefeatImpactActive,
        onComplete: _finishTiyanakDefeatImpact,
        child: SuroyPixelCombatHud(
        hideChrome:
            _sirenaHoldTransitionHidesChrome ||
            _sirenaIntroductionActive || _kapreDefeatCinematicActive ||
            _alitaptapCinematicActive || _baleteCoinCinematicActive ||
            _revealedCourtRefusalActive ||
            _kaptanFarewellActive ||
            _kaptanTributeAnimationActive || _showKaptanVictoryScene ||
            _showChapter20Farewell || _showChapter20Fade,
        showTrayWhenChromeHidden: _revealedCourtRefusalActive &&
            _battleTray.quantityFor(
              SuroyKaptanCoinTutorialProgress.coinKey,
            ) == 1,
        tributeTutorialStep: _kaptanTutorialActive
            ? _kaptanTutorialProgress?.step : null,
        tributeTutorialSaving: _kaptanTutorialSaving,
        tributeTutorialError: _kaptanTutorialError,
        tributeSelectionActive: _kaptanTributeSelectionActive,
        tributeSelectionCount: _kaptanTributeSelectedIds.length,
        tributeSelectionSaving: _kaptanTributeSaving || _kaptanTutorialSaving,
        tributeSelectionError: _kaptanTributeError,
        onGoldCoinSelected: () =>
            _advanceKaptanCoinTutorial(expectedStep: 0),
        onGoldCoinHeld: () =>
            _advanceKaptanCoinTutorial(expectedStep: 1),
        onGoldTributeRequested: () =>
            _advanceKaptanCoinTutorial(expectedStep: 2),
        enableFogOfWarToggle: true,
        round: _kaptanBattle?.battle.round ?? _combatTurn.round,
        playerTurn: _kaptanTributeSelectionActive ||
            _combatTurn.phase == SuroyPveTurnPhase.player,
        moveReady: _selectedCanMove,
        attackReady: _selectedCanAttack,
        actionsRemaining: _endgameActionsRemaining,
        leftLabel: _kaptanBattle == null ? 'PARTY' : 'KAPTAN',
        leftStatus: _kaptanBattle != null
            ? 'GUARD ${_kaptanBattle!.battle.kaptanGuard}/3'
            : selected == null
            ? '${_playerParty.activeBeings.length}/$_totalPartyCount ACTIVE'
            : '${_playerParty.activeBeings.length}/$_totalPartyCount · '
                '${selected.kind.name.toUpperCase()} ${selected.hp}/${selected.maxHp}',
        rightLabel: 'GABA',
        rightStatus: _kaptanBattle != null
            ? 'HOLY RAIN ${_kaptanBattle!.battle.holyRainCasts}/2 · '
                '${_kaptanBattle!.bakunawaFullyManifested ? 'MANIFESTED' : 'SHROUDED'}'
            : _isAlitaptapBattlefieldReveal
            ? 'ARMY REVEALED · BAKUNAWA'
            : _isTrioLastStand
                ? '${_pveState.activeEnemies.length} ACTIVE · '
                    'RESPONSE $_endgameWaveCount/3'
                : '${_pveState.activeEnemies.length} ACTIVE · '
                    'WAVE $_endgameWaveCount/3',
        trayCoins: _pixelHudTrayCoins,
        onBeingSelected: _kaptanTutorialActive || _kaptanBattle != null ? null :
            _kaptanTributeSelectionActive
                ? (visualId) {
                    final id = _pixelPartyRuntimeId(visualId);
                    if (id != null) _selectKaptanTributeBeing(id);
                  }
                : _selectPixelBeing,
        onMoveRequested: _kaptanTutorialActive || _kaptanTributeSelectionActive || _kaptanBattle != null
            ? null : _requestPixelMove,
        canMoveBeing: _kaptanTutorialActive || _kaptanTributeSelectionActive || _kaptanBattle != null
            ? null : _canMovePixelBeing,
        onAttackRequested: _kaptanTutorialActive || _kaptanTributeSelectionActive || _kaptanBattle != null
            ? null : _requestPixelAttack,
        canAttackBeing: _kaptanTutorialActive || _kaptanTributeSelectionActive || _kaptanBattle != null
            ? null : _canAttackPixelBeing,
        feedbackSerial: _pixelFeedbackSerial,
        feedbackMessage: _pixelFeedbackMessage,
        onPass: !_kaptanTutorialActive && !_kaptanTributeSelectionActive && _kaptanBattle == null && _endgameCanPass
            ? _endPlayerPhase : null,
        objectiveTitle: objective?.title,
        objectiveProgress: objective?.progress,
        objectiveState: objective?.stateLabel,
        objectiveActionLabel: objective?.actionLabel,
        onObjectiveAction: _kaptanTutorialActive || _kaptanTributeSelectionActive || _kaptanBattle != null
            ? null : objective?.onAction,
        energyCharge: energyCharge,
        court: courtSurface,
        courtBuilder: (context, controls) {
          if (_loading) {
            return const Center(child: CircularProgressIndicator());
          }

          final sirenaWarningAreas = _sirenaWarningAreas;

          return SuroyPixelCourt(
              accessibleHexes: _currentAccessibleHexes.toSet(),
              externalMoveHexes: _kaptanMoveTargeting
                  ? _kaptanMoveCandidates : const <int>{},
              impactShakeActive: _kapreDefeatWaterBlastPlaying,
              impactShakeSerial: _kapreDefeatSerial,
              introductionPanRequest: _kapreDefeatPlaying
                  ? _kapreDefeatPanRequest
                  : _manananggalPanRequest,
              introductionPanRestoreRequest: _kapreDefeatPlaying
                  ? _kapreDefeatPanRestoreRequest
                  : _manananggalPanRestoreRequest,
              animateIntroductionPanRestore: _kapreDefeatPlaying,
              onIntroductionPanComplete: _kapreDefeatPlaying
                  ? _finishKapreWaterBlastPan
                  : _finishManananggalIntroductionPan,
              mapAsset: _definition.assetPath,
              controls: controls,
              interactiveOverlayBuilder: _kaptanBattle != null &&
                  !_kaptanFarewellActive && !_kaptanTributeAnimationActive
                  ? (context, geometry) => _buildKaptanBattleCourtInput(geometry)
                  : !_kaptanTributeSelectionActive
                  ? null : (context, geometry) => Stack(
                    fit: StackFit.expand,
                    children: <Widget>[
                      for (final being in _playerParty.activeBeings)
                        if (const <SuroyPlayerBeingKind>{
                          SuroyPlayerBeingKind.aswang,
                          SuroyPlayerBeingKind.duwende,
                          SuroyPlayerBeingKind.tikbalang,
                        }.contains(being.kind) && being.hex >= 0 && being.hex < 30)
                          Positioned(
                            left: geometry.centers[being.hex].dx - 30,
                            top: geometry.centers[being.hex].dy - 30,
                            width: 60, height: 60,
                            child: GestureDetector(
                              key: Key('k1073_tribute_select_${being.kind.name}'),
                              behavior: HitTestBehavior.translucent,
                              onTap: () => _selectKaptanTributeBeing(being.runtimeId),
                              child: _kaptanTributeSelectedIds.contains(being.runtimeId)
                                  ? const SizedBox.expand()
                                  : const IgnorePointer(
                                      child: SuroyNanaiTutorialAlitaptapGuide(
                                        clearCenter: true,
                                        showHalo: false,
                                      ),
                                    ),
                            ),
                          ),
                    ],
                  ),
              defeatedGabaInstanceIds: <String>{
              for (final enemy in _pveState.enemies.values)
                if (enemy.isDefeated || enemy.hp <= 0) enemy.runtimeId,
              for (final boss in _pveState.book1Bosses.values)
                if (boss.isDefeated || boss.hp <= 0) boss.runtimeId,
              ...?_kaptanBattle?.defeatedUnitIds,
            },
            defeatedAlliedInstanceIds: <String>{
              for (final being in _playerParty.beings.values)
                if (!being.isActive || being.hp <= 0) ...<String>[
                  being.runtimeId,
                  if (being.hasSplitBody) '${being.runtimeId}:lower',
                ],
            },
            initialSelectedHex: current,
            initialSelectedBeingId: _selectedPlayerBeingId,
            overlayBuilder: (context, geometry) {
              final fogHexes = <SuroyFogMaskHex>[];
              for (var hex = 0; hex < _hexCount; hex++) {
                final projection = const SuroyFogOfWarProjector().project(
                  hex: hex,
                  exploration: map,
                  accessProfile: _activeProfile,
                  storyFlags: _activeStoryFlags,
                  visibleNow: visible,
                );
                fogHexes.add(
                  SuroyFogMaskHex(
                    center: geometry.centers[hex],
                    radius: geometry.radii[hex],
                    polygon: geometry.polygons[hex],
                    discovered: projection.discovered,
                    visibleNow: projection.visibleNow,
                    accessible: projection.accessible,
                  ),
                );
              }
              if (_sirenaIntroductionRevealPlaying) {
                return SuroySirenaFogRevealOverlay(
                  hexes: fogHexes,
                  originHex:
                      SuroyBook1EndgameSiquijorProfile.sirenaBossHex,
                  revealHexes: SuroyBook1EndgameSiquijorProfile
                      .sirenaIntroductionRevealHexes,
                  serial: _sirenaIntroductionRevealSerial,
                );
              }
              if (_alitaptapCinematicActive) {
                return SuroyAlitaptapFogRevealOverlay(
                  hexes: fogHexes,
                  serial: _alitaptapSerial,
                );
              }
              if (_alitaptapComplete ||
                  (_isKaptanTributePhase &&
                      !_canonicalBiringanRestoreUnavailable)) {
                return const SizedBox.shrink();
              }
              return SuroyFogOfWarOverlay(
                hexes: fogHexes,
                terrainVeil: true,
              );
            },
            sceneOverlayBuilder: !_sirenaIntroductionActive &&
                    !_kapreDefeatCinematicActive &&
                    !_alitaptapCinematicActive &&
                    !_showRevealedGabaBattlefield &&
                    sirenaWarningAreas.isEmpty
                ? null
                : (context, geometry) {
                    final boss = _sirenaIntroductionBoss;
                    return Stack(
                      fit: StackFit.expand,
                      children: <Widget>[
                        if (sirenaWarningAreas.isNotEmpty)
                          SuroySirenaWarningOverlay(
                            geometry: geometry,
                            areas: sirenaWarningAreas,
                            reduceMotion:
                                MediaQuery.of(context).disableAnimations,
                          ),
                        if (_sirenaIntroductionActive && boss != null)
                          SuroySirenaCourtDialogueOverlay(
                            geometry: geometry,
                            progress: _sirenaIntroductionProgress,
                            allySpeakerHex: _sirenaIntroductionAllyHex,
                            sirenaHex: boss.hex,
                            saving: _sirenaIntroductionSaving,
                            flashFloodEnabled:
                                _sirenaIntroductionFlashFloodEnabled,
                            revealHexes: SuroyBook1EndgameSiquijorProfile
                                .sirenaIntroductionRevealHexes,
                            revealPlaying: _sirenaIntroductionRevealPlaying,
                            revealSerial: _sirenaIntroductionRevealSerial,
                            flashFloodPlaying:
                                _sirenaIntroductionFloodPlaying,
                            flashFloodSerial:
                                _sirenaIntroductionFloodSerial,
                          ),
                        if (_kapreDefeatCinematicActive &&
                            _kapreDefeatBeing != null)
                          SuroyKapreDefeatCourtDialogueOverlay(
                            geometry: geometry,
                            progress: _kapreDefeatProgress,
                            kapreHex: _kapreDefeatBeing!.hex,
                            aswangHex: _kapreDefeatAswangHex,
                            tikbalangHex: _kapreDefeatTikbalangHex,
                            duwendeHex: _kapreDefeatDuwendeHex,
                            saving: _kapreDefeatSaving,
                            defeatPlaying: _kapreDefeatPlaying,
                            waterBlastPlaying:
                                _kapreDefeatWaterBlastPlaying,
                            defeatSerial: _kapreDefeatSerial,
                          ),
                        if (_alitaptapCinematicActive ||
                            _showRevealedGabaBattlefield)
                          SuroyNanaiAlitaptapCourtOverlay(
                            geometry: geometry,
                            serial: _alitaptapSerial,
                            revealPlaying: _alitaptapCinematicActive,
                            showBattlefield: _showRevealedGabaBattlefield,
                            bakunawaPhase: _kaptanBattle == null
                                ? SuroyBakunawaVisualPhase.shrouded
                                : SuroyBakunawaBattlefieldPresentation
                                    .fromBattle(_kaptanBattle!.battle).visualPhase,
                            bakunawaAttackPulse:
                                _kaptanBattle?.bakunawaAttackPulse ?? 0,
                            bakunawaAttackPlaying:
                                _kaptanAttackEffect == 'water',
                          ),
                        if (_kaptanAttackEffect == 'rain' && _kaptanBattle != null)
                          SuroyKaptanHolyRainAttack(
                            key: ValueKey(_kaptanAttackSerial),
                            geometry: geometry,
                            castNumber: _kaptanBattle!.battle.holyRainCasts,
                            kaptanHex: _kaptanBattle!.kaptanHex,
                          ),
                        if (_kaptanAttackEffect == 'kidlat' &&
                            _kaptanAttackTargetHex != null)
                          SuroyKaptanKidlatSuntokAttack(
                            key: ValueKey(_kaptanAttackSerial),
                            geometry: geometry,
                            startHex: _kaptanMoveFromHex ??
                                SuroyKaptanTributeCourtArrival.arrivalCourtHex,
                            targetHex: _kaptanAttackTargetHex!,
                            returnToStart: _kaptanBattle?.battle.phase !=
                                SuroyBakunawaBattlePhase.victory,
                          ),
                        if (_kaptanAttackEffect == 'water' &&
                            _kaptanBattle != null)
                          SuroyBakunawaFullWaterBlast(
                            key: ValueKey(_kaptanAttackSerial),
                            geometry: geometry,
                            kaptanHex: _kaptanBattle!.kaptanHex,
                          ),
                        if (_kaptanAttackEffect == 'move' &&
                            _kaptanBattle != null &&
                            _kaptanMoveFromHex != null)
                          Positioned.fill(child: TweenAnimationBuilder<double>(
                            key: ValueKey<String>(
                                'ch19_kaptan_move_$_kaptanAttackSerial'),
                            tween: Tween<double>(begin: 0, end: 1),
                            duration: MediaQuery.of(context).disableAnimations
                                ? Duration.zero
                                : const Duration(milliseconds: 700),
                            builder: (context, progress, child) => Stack(
                              children: <Widget>[
                                SuroyKaptanTributeCourtArrival(
                                  geometry: geometry,
                                  hex: _kaptanBattle!.kaptanHex,
                                  centerOverride: Offset.lerp(
                                    geometry.centers[_kaptanMoveFromHex!],
                                    geometry.centers[_kaptanBattle!.kaptanHex],
                                    progress,
                                  ),
                                  state: SuroyKaptanPresentationState.movement,
                                  animationProgress: progress,
                                ),
                              ],
                            ),
                          )),
                        if (_kaptanTributeAnimationActive)
                          SuroyKaptanTributeSummonEffect(
                            geometry: geometry,
                            sacrificeHexes: _kaptanTributeAnimationHexes,
                          ),
                        if (_kaptanFarewellActive)
                          SuroyKaptanTributeFarewellOverlay(
                            geometry: geometry,
                            progress: _kaptanFarewellProgress,
                            saving: _kaptanFarewellSaving,
                          ),
                        if (_isKaptanTributePhase &&
                            !_kaptanTributeAnimationActive &&
                            !_kaptanFarewellActive &&
                            (_kaptanAttackEffect == null ||
                                _kaptanAttackEffect == 'water') &&
                            !_kaptanFarewellProgress.pending &&
                            !_canonicalBiringanRestoreUnavailable)
                          Positioned.fill(child: AnimatedOpacity(
                            duration: Duration(milliseconds:
                                MediaQuery.of(context).disableAnimations ? 0 : 700),
                            opacity: _kaptanVictoryProgress.complete &&
                                    _chapter20EndingProgress.step >= 6
                                ? 0 : 1,
                            child: Stack(children: <Widget>[
                              SuroyKaptanTributeCourtArrival(
                                geometry: geometry,
                                hex: _kaptanBattle?.kaptanHex ??
                                    SuroyKaptanTributeCourtArrival.arrivalCourtHex,
                                state: _kaptanAttackEffect == 'water'
                                    ? SuroyKaptanPresentationState.hit
                                    : _kaptanBattle?.battle.phase ==
                                        SuroyBakunawaBattlePhase.failure
                                        ? SuroyKaptanPresentationState.departureDefeat
                                        : SuroyKaptanPresentationState.idle,
                              ),
                            ]),
                          )),
                        if (_showKaptanVictoryScene &&
                            !_kaptanVictoryProgress.inPanels &&
                            _kaptanBattle != null)
                          SuroyKaptanVictoryCourtDialogue(
                            geometry: geometry,
                            kaptanHex: _kaptanBattle!.kaptanHex,
                            line: _kaptanVictoryProgress.step -
                                SuroyKaptanVictorySceneProgress.panelCount,
                          ),
                        if (_showChapter20Farewell && _kaptanBattle != null)
                          SuroyKaptanVictoryCourtDialogue(
                            geometry: geometry,
                            kaptanHex: _kaptanBattle!.kaptanHex,
                            line: _chapter20EndingProgress.step,
                            dialogueSpeakers: SuroyChapter20FarewellScript.speakers,
                            dialogueMessages: SuroyChapter20FarewellScript.messages,
                          ),
                        if (_revealedCourtRefusalActive)
                          SuroyRevealedCourtRefusalOverlay(
                            geometry: geometry,
                            progress: _revealedCourtRefusalProgress,
                            aswangHex: _kapreDefeatAswangHex,
                            tikbalangHex: _kapreDefeatTikbalangHex,
                            duwendeHex: _kapreDefeatDuwendeHex,
                            saving: _revealedCourtRefusalSaving,
                            showBattleTray: _battleTray.quantityFor(
                                  SuroyKaptanCoinTutorialProgress.coinKey,
                                ) ==
                                1,
                          ),
                      ],
                    );
                  },
            sceneFocusHex:
                _sirenaIntroductionFocusHex ?? _kapreDefeatFocusHex ??
                    _revealedCourtRefusalFocusHex ?? _kaptanFarewellFocusHex,
            beings: <SuroyPixelCourtVisualBeing>[
              for (final being in _playerParty.activeBeings)
                ...<SuroyPixelCourtVisualBeing>[
                  SuroyPixelCourtVisualBeing(
                    instanceId: being.runtimeId,
                    beingId: being.kind.name,
                    ownerId: 'player_a', // Suroy visual side A: allied party
                    hex: being.hex,
                    hp: being.hp,
                    maxHp: being.maxHp,
                    healPulse:
                        _affinityHealPulseByBeingId[being.runtimeId] ?? 0,
                    receivedHealing:
                        _affinityHealAmountByBeingId[being.runtimeId] ?? 0,
                    attackPulse:
                        (_alliedAiAttackPulseByBeingId[being.runtimeId] ?? 0) +
                        (_controlledAttackPulseByBeingId[being.runtimeId] ?? 0),
                    attackId:
                        _controlledAttackIdByBeingId[being.runtimeId] ??
                        _alliedAiAttackIdByBeingId[being.runtimeId],
                    recoilPulse:
                        _alliedRecoilPulseByBeingId[being.runtimeId] ?? 0,
                    receivedDamage:
                        _alliedReceivedDamageByBeingId[being.runtimeId] ?? 0,
                    playerControllable:
                        being.kind != SuroyPlayerBeingKind.kapre,
                    summonOnMount: true,
                    moveSerial:
                        _pagaspasForcedMoveSerialByVisualId[being.runtimeId] ??
                            0,
                    moveFromHex:
                        _pagaspasForcedMoveFromHexByVisualId[being.runtimeId],
                  ),
                  if (being.hasSplitBody)
                    SuroyPixelCourtVisualBeing(
                      instanceId: '${being.runtimeId}:lower',
                      beingId: being.kind.name,
                      ownerId: 'player_a', // Suroy visual side A: allied party
                      hex: being.secondaryHex!,
                      hp: being.hp,
                      maxHp: being.maxHp,
                      healPulse:
                          _affinityHealPulseByBeingId[being.runtimeId] ?? 0,
                      receivedHealing:
                          _affinityHealAmountByBeingId[being.runtimeId] ?? 0,
                      recoilPulse:
                          _alliedRecoilPulseByBeingId[being.runtimeId] ?? 0,
                      receivedDamage:
                          _alliedReceivedDamageByBeingId[being.runtimeId] ?? 0,
                      playerControllable: false,
                      summonOnMount: true,
                      moveSerial: _pagaspasForcedMoveSerialByVisualId[
                              '${being.runtimeId}:lower'] ??
                          0,
                      moveFromHex: _pagaspasForcedMoveFromHexByVisualId[
                          '${being.runtimeId}:lower'],
                    ),
                ],
              if (_kaptanFarewellActive)
                for (final snapshot in <(String, int)>[
                  ('duwende', _kaptanFarewellProgress.duwendeHex),
                  ('tikbalang', _kaptanFarewellProgress.tikbalangHex),
                  ('aswang', _kaptanFarewellProgress.aswangHex),
                ])
                  SuroyPixelCourtVisualBeing(
                    instanceId: 'kaptan-farewell-${snapshot.$1}',
                    beingId: snapshot.$1,
                    ownerId: 'player_a',
                    hex: snapshot.$2,
                    hp: 1,
                    maxHp: 1,
                    playerControllable: false,
                  ),
              if (_showRevealedGabaBattlefield && _kaptanBattle == null)
                for (final staged in SuroyBakunawaFinalBattleRuntime.revealedArmy)
                  SuroyPixelCourtVisualBeing(
                    instanceId: staged.id,
                    beingId: staged.beingId,
                    ownerId: 'player_b',
                    hex: staged.hex,
                    hp: 1,
                    maxHp: 1,
                    playerControllable: false,
                    gabaManifestation: true,
                    summonOnMount: _alitaptapCinematicActive,
                  ),
              for (final unit in _kaptanBattle?.activeUnits ??
                  const <SuroyBakunawaRuntimeUnit>[])
                if (!(_kaptanAttackEffect == 'water' && unit.wave > 1 &&
                    unit.wave == _kaptanBattle?.battle.activeWave) &&
                    !(_kaptanAttackEffect == 'rain' &&
                        unit.wave == _kaptanBattle?.battle.activeWave))
                SuroyPixelCourtVisualBeing(
                  instanceId: unit.id,
                  beingId: unit.beingId,
                  ownerId: 'player_b',
                  hex: unit.hex,
                  hp: 1, maxHp: 1,
                  playerControllable: false,
                  gabaManifestation: true,
                  summonOnMount: true,
                ),
              // Gameplay existence stays on activeEnemies; current allied
              // sight controls presentation only. Losing sight must not be
              // interpreted as defeat by the court lifecycle.
              // M77.36B Book 1 boss presentation. Boss gameplay identity stays
              // separate from ordinary GABA while reusing the existing court
              // figure/death lifecycle.
              // M77.36J: defeat presentation is driven by HP/status transition,
              // not active-list membership or current fog visibility.
              for (final boss in _book1BossDeathSnapshots.values)
                SuroyPixelCourtVisualBeing(
                  instanceId: boss.isLowerBody ? '${boss.runtimeId}:defeat:lower' : '${boss.runtimeId}:defeat',
                  beingId: boss.boss.name,
                  ownerId: 'player_b',
                  hex: boss.hex,
                  hp: 0,
                  maxHp: boss.maxHp,
                  playerControllable: false,
                  gabaManifestation: true,
                  summonOnMount: false,
                  defeatOnMount: true,
                  recoilPulse: 0,
                ),              for (final boss in _pveState.activeBook1Bosses)
                if (_showBook1BossOnCourt(boss, visible))
                  SuroyPixelCourtVisualBeing(
                    instanceId: boss.runtimeId,
                    beingId: boss.boss.name,
                    ownerId: 'player_b',
                    hex: _bakhoCryHexByBoss[boss.runtimeId] ?? boss.hex,
                    hp: boss.hp,
                    maxHp: boss.maxHp,
                    playerControllable: false,
                    gabaManifestation: true,
                    summonOnMount: true,
                    attackPulse:
                        _gabaAttackPulseById[boss.runtimeId] ?? 0,
                    attackId: _gabaAttackIdById[boss.runtimeId],
                    recoilPulse: boss.maxHp - boss.hp,
                    moveSerial: _bakhoCryHexByBoss.containsKey(boss.runtimeId)
                        ? 0 : _gabaMoveSerialById[boss.runtimeId] ?? 0,
                    moveFromHex: _bakhoCryHexByBoss.containsKey(boss.runtimeId)
                        ? null : _gabaMoveFromHexById[boss.runtimeId],
                  ),              for (final enemy in _pveState.activeEnemies)
                if (visible.contains(enemy.hex))
                  if (!_bakhoConcealedSpawnIds.contains(enemy.runtimeId))
                  SuroyPixelCourtVisualBeing(
                    instanceId: enemy.runtimeId,
                    beingId: enemy.being.name,
                    ownerId: 'player_b', // Suroy visual side B: GABA
                    hex: enemy.hex,
                    hp: enemy.hp,
                    maxHp: enemy.maxHp,
                    playerControllable: false,
                    gabaManifestation: true,
                    summonOnMount: true,
                    attackPulse:
                        _gabaAttackPulseById[enemy.runtimeId] ?? 0,
                    attackId: _gabaAttackIdById[enemy.runtimeId],
                    recoilPulse: enemy.maxHp - enemy.hp,
                    moveSerial:
                        _gabaMoveSerialById[enemy.runtimeId] ?? 0,
                    moveFromHex:
                        _gabaMoveFromHexById[enemy.runtimeId],
                  ),
            ],
          );
        },
        onExit: () {
          if (widget.freeBattle != null) { _pauseFreeBattle(); return; }
          Navigator.of(context).maybePop();
              },
            ),
                ),
              ),
              if (_kaptanBattle != null) _buildKaptanBattleResult(),
              if (_kaptanBattle == null && _kaptanBattleError != null &&
                  _isKaptanTributePhase)
                Positioned(left: 12, right: 12, bottom: 96,
                  child: FilledButton(
                    style: SuroyUi.primaryButton(context, compact: true),
                    onPressed: _kaptanBattleSaving ? null : _restoreOrBeginKaptanBattle,
                    child: Text(_kaptanBattleError!),
                  ),
                ),
              if (_sirenaHoldTransitionActive)
                Positioned.fill(
                  child: SuroySirenaHoldCompletionTransition(
                    stage: _sirenaHoldTransitionStage,
                  ),
                ),
              if (_sirenaIntroductionActive)
                Positioned.fill(
                  child: SuroySirenaCourtIntroduction(
                    progress: _sirenaIntroductionProgress,
                    saving: _sirenaIntroductionSaving,
                    revealPlaying: _sirenaIntroductionRevealPlaying,
                    flashFloodPlaying:
                        _sirenaIntroductionFloodPlaying,
                    error: _sirenaIntroductionError,
                    onAdvance: _advanceSirenaIntroduction,
                  ),
                ),
              if (_sirenaIntroductionActive)
                const Positioned.fill(
                  child: SuroySirenaCinematicLetterbox(),
                ),
              if (_kapreDefeatCinematicActive)
                Positioned.fill(
                  child: SuroyKapreDefeatCourtCinematic(
                    progress: _kapreDefeatProgress,
                    saving: _kapreDefeatSaving,
                    defeatPlaying: _kapreDefeatPlaying,
                    error: _kapreDefeatError,
                    onAdvance: _advanceKapreDefeatCinematic,
                  ),
                ),
              if (_kapreDefeatCinematicActive)
                const Positioned.fill(
                  child: SuroyKapreDefeatCinematicLetterbox(),
                ),
              if (_alitaptapCinematicActive)
                Positioned.fill(
                  child: SuroyNanaiAlitaptapCinematicFrame(
                    saving: _alitaptapSaving,
                    error: _alitaptapError,
                    onRetry: _playAlitaptapBattlefieldReveal,
                  ),
                ),
              if (_baleteCoinCinematicActive)
                Positioned.fill(
                  child: SuroyBaleteCoinDiscoveryCinematic(
                    progress: _baleteCoinProgress,
                    backgroundAsset: _definition.assetPath,
                    saving: _baleteCoinSaving,
                    error: _baleteCoinError,
                    onContinue: _advanceBaleteCoinDiscovery,
                  ),
                ),
              if (_revealedCourtRefusalActive)
                Positioned.fill(
                  child: SuroyRevealedCourtRefusalFrame(
                    progress: _revealedCourtRefusalProgress,
                    saving: _revealedCourtRefusalSaving,
                    error: _revealedCourtRefusalError,
                    onContinue: _advanceRevealedCourtRefusalDialogue,
                  ),
                ),
              if (_revealedCourtRefusalActive)
                Positioned.fill(
                  child: SuroyRevealedCourtRefusalLetterbox(
                    showBattleTray: _battleTray.quantityFor(
                          SuroyKaptanCoinTutorialProgress.coinKey,
                        ) ==
                        1,
                  ),
                ),
              if (_kaptanFarewellActive)
                Positioned.fill(
                  child: PopScope(
                    canPop: false,
                    child: Material(
                      color: Colors.transparent,
                      child: GestureDetector(
                        key: const Key('k19_farewell_continue'),
                        behavior: HitTestBehavior.opaque,
                        onTap: _kaptanFarewellSaving ? null : _advanceKaptanFarewell,
                        child: const SizedBox.expand(),
                      ),
                    ),
                  ),
                ),
              if (_kaptanFarewellActive)
                const Positioned.fill(child: SuroyRevealedCourtRefusalLetterbox()),
              if (_kaptanFarewellActive && _kaptanFarewellError != null)
                Center(child: Text(_kaptanFarewellError!,
                    style: const TextStyle(color: Color(0xFFFFE1CF)))),
              if (_showKaptanVictoryScene &&
                  _kaptanVictoryProgress.inPanels)
                Positioned.fill(child: SuroyKaptanVictoryPanels(
                  panel: _kaptanVictoryProgress.step,
                  saving: _kaptanVictorySceneSaving,
                  error: _kaptanVictorySceneError,
                  onContinue: _advanceKaptanVictoryScene,
                )),
              if (_showKaptanVictoryScene &&
                  !_kaptanVictoryProgress.inPanels)
                Positioned.fill(child: PopScope(
                  canPop: false,
                  child: GestureDetector(
                    key: const Key('ch19_victory_court_continue'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _kaptanVictorySceneSaving
                        ? null : _advanceKaptanVictoryScene,
                    child: const SizedBox.expand(),
                  ),
                )),
              if (_showKaptanVictoryScene &&
                  !_kaptanVictoryProgress.inPanels &&
                  _kaptanVictorySceneError != null)
                Center(child: Text(_kaptanVictorySceneError!,
                  style: const TextStyle(color: Color(0xFFFFE1CF)))),
              if (_showChapter20Farewell)
                Positioned.fill(child: PopScope(
                  canPop: false,
                  child: GestureDetector(
                    key: const Key('ch20_court_farewell_continue'),
                    behavior: HitTestBehavior.opaque,
                    onTap: _chapter20FarewellSaving
                        ? null : _advanceChapter20Farewell,
                    child: const SizedBox.expand(),
                  ),
                )),
              if (_showChapter20Farewell)
                const Positioned.fill(child: IgnorePointer(
                  child: SuroyRevealedCourtRefusalLetterbox())),
              if (_showChapter20Farewell && _chapter20FarewellError != null)
                Center(child: Text(_chapter20FarewellError!,
                  style: const TextStyle(color: Color(0xFFFFE1CF)))),
              if (_showChapter20Fade)
                Positioned.fill(child: PopScope(
                  canPop: false,
                  child: ColoredBox(color: Colors.black,
                    child: Center(child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        if (_kaptanBattleError != null)
                          Padding(padding: const EdgeInsets.all(16),
                            child: Text(_kaptanBattleError!,
                              style: const TextStyle(color: MythicColors.ink))),
                        FilledButton(
                          style: SuroyUi.primaryButton(context, compact: true),
                          key: const Key('ch20_after_fade_continue'),
                          onPressed: _kaptanBattleSaving
                              ? null : _finishKaptanBattle,
                          child: Text(_kaptanBattleSaving
                              ? 'SAVING…' : 'CONTINUE TO CHAPTER 20'),
                        ),
                      ],
                    )),
                  ),
                )),
            ],
          ),
        ),
      );
    }


    // M76.15 isolation cleanup: QA renders the same Suroy-owned court surface
    // as Story. It never mounts Dula HUD/court fixtures or Dula preview state.
    if (widget.isEphemeralQa || _isEndgameCombat) {
      // M76.16.2: literal Dula-look Suroy presentation fork. Endgame battles
      // are full-bleed court surfaces; navigation and combat chrome float over
      // the court instead of using a separate page AppBar/dashboard shell.
      return Scaffold(
        backgroundColor: const Color(0xFF05090B),
        body: SafeArea(child: courtSurface),
      );
    }
    return PisonetScreenScaffold(
      title: 'BOOK 1 — ${_definition.displayName}', baybayin: '',
      body: courtSurface,
    );
  }
}


const BeingAttack _kaptanHolyRainAttack = BeingAttack(
  id: 'kaptan_holy_rain', name: 'Holy Rain', range: AttackRange.range2,
  area: AreaPattern.zoneAndAdjacent, effectType: AttackEffectType.damage,
  damage: 1, description: 'ALL GABA · AOE',
);
const BeingAttack _kaptanKidlatAttack = BeingAttack(
  id: 'kaptan_kidlat_suntok', name: 'Kidlat Suntok',
  range: AttackRange.range2, area: AreaPattern.single,
  effectType: AttackEffectType.damage, damage: 1,
  description: 'BAKUNAWA · RANGE',
);

const String _chapter16CourtBoyAsset =
    'assets/ui/mockup_graphics/suroy_ch16_boy_court_actor.png';
const String _chapter16BoyNarrationVnAsset =
    'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png';
const String _chapter16AswangVnAsset =
    'assets/ui/mockup_graphics/suroy_ch16_aswang_scene1_closeup.png';
const String _chapter16TikbalangVnAsset =
    'assets/ui/mockup_graphics/suroy_ch16_tikbalang_scene1_closeup.png';
const String _chapter16DuwendeVnAsset =
    'assets/ui/mockup_graphics/suroy_ch16_duwende_scene1_closeup.png';
const String _chapter16KapreVnAsset =
    'assets/ui/mockup_graphics/suroy_ch16_kapre_scene2_closeup.png';
const List<String> _chapter16KapreDefenseCinematicAssets = <String>[
  'assets/ui/mockup_graphics/suroy_ch16_kapre_cinematic_01_calm.png',
  'assets/ui/mockup_graphics/suroy_ch16_kapre_cinematic_02_stands.png',
  'assets/ui/mockup_graphics/suroy_ch16_kapre_cinematic_03_water_strike.png',
  'assets/ui/mockup_graphics/suroy_ch16_kapre_cinematic_04_after.png',
];

class _Chapter16Scene1OpeningCutscene extends StatefulWidget {
  const _Chapter16Scene1OpeningCutscene({
    required this.mapAsset,
    required this.beat,
    required this.panel,
    required this.sceneBeings,
    required this.onAdvance,
    required this.onExit,
  });

  final String mapAsset;
  final int beat;
  final int panel;
  final List<SuroyPixelCourtVisualBeing> sceneBeings;
  final VoidCallback onAdvance;
  final VoidCallback onExit;

  @override
  State<_Chapter16Scene1OpeningCutscene> createState() =>
      _Chapter16Scene1OpeningCutsceneState();
}

class _Chapter16Scene1OpeningCutsceneState
    extends State<_Chapter16Scene1OpeningCutscene>
    with SingleTickerProviderStateMixin {
  late final AnimationController _preludeController = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5600),
  )..addStatusListener(_onPreludeStatus);

  final AudioPlayer _oceanPlayer = AudioPlayer();
  final AudioPlayer _windPlayer = AudioPlayer();
  bool _preludeAudioActive = false;
  bool _scene2AudioActive = false;
  int? _scheduledAutoBeat;

  int get beat => widget.beat;

  bool get _scene2Complete => beat >= 16;
  bool get _scene2Interlude =>
      beat == 5 || beat == 6 || beat == 11 || beat == 13 || beat == 15;

  String get _sceneTitle =>
      beat >= 6 ? 'SOMETHING MOVES BENEATH THE QUIET' : 'THE SEA TURNS QUIET';

  String get _speaker => switch (beat) {
        1 || 7 || 14 => 'NARRATOR',
        2 || 8 => 'ASWANG',
        3 || 9 => 'TIKBALANG',
        4 || 10 => 'DUWENDE',
        12 => 'KAPRE',
        _ => 'SCENE 2',
      };

  String get _line => switch (beat) {
        1 => 'The sea had been restless since morning. By afternoon, even the spirits had grown quiet.',
        2 => 'Something is wrong.',
        3 => 'The forest knows before we do.',
        4 => 'Even the small ones have gone silent.',
        7 => 'Then the island went completely still.',
        8 => 'Stay close.',
        9 => 'This is not the forest.',
        10 => 'They are hiding.',
        12 => 'Don’t move.',
        14 => 'The ground vanished before anyone could take a step.',
        _ => '',
      };

  String? get _supportingLine => switch (beat) {
        1 => 'The boy had crossed these paths before, but the island felt different today.',
        2 => 'The shore is familiar, but the silence is not.',
        3 => 'The land remembers the shift before the people notice it.',
        4 => 'Even the small spirits keep to cover when danger nears.',
        7 => 'Not quiet. Still.',
        8 => 'Whatever this is, it is already here.',
        9 => 'Something else is pulling at the land.',
        10 => 'Even the old ones.',
        12 => '…This isn’t mine.',
        _ => null,
      };

  String? get _portraitAsset => switch (beat) {
        1 || 7 || 14 => _chapter16BoyNarrationVnAsset,
        2 || 8 => _chapter16AswangVnAsset,
        3 || 9 => _chapter16TikbalangVnAsset,
        4 || 10 => _chapter16DuwendeVnAsset,
        12 => _chapter16KapreVnAsset,
        _ => null,
      };

  Alignment get _portraitAlignment => Alignment.center;

  double get _portraitScale => 1.0;

  bool get _flipPortrait => false;

  @override
  void initState() {
    super.initState();
    if (beat == 0) _startPrelude();
    if (beat >= 6 && beat < 15) _playScene2Ambient();
    _scheduleScene2BeatIfNeeded();
  }

  @override
  void didUpdateWidget(covariant _Chapter16Scene1OpeningCutscene oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.beat == beat) return;

    if (beat == 0) {
      _startPrelude();
    } else {
      _stopPreludeAudio();
    }

    if (beat >= 6 && beat < 15) {
      _playScene2Ambient();
    } else if (beat >= 15) {
      _stopScene2Ambient();
    }

    _scheduleScene2BeatIfNeeded();
  }

  void _scheduleScene2BeatIfNeeded() {
    final delayMs = switch (beat) {
      // M77.20: both transition beats (5 and 11) own their own left-to-right
      // ocean pan + shake lifecycle. Beat 6 remains a brief court-only handoff
      // before the first Scene 2 dialogue card appears.
      6 => 1400,
      // Beat 13 is manual: each approved cinematic panel waits for CONTINUE.
      15 => 1100,
      _ => null,
    };
    if (delayMs == null || _scheduledAutoBeat == beat) return;

    final scheduledBeat = beat;
    _scheduledAutoBeat = scheduledBeat;
    Future<void>.delayed(Duration(milliseconds: delayMs), () {
      if (!mounted || beat != scheduledBeat) return;
      widget.onAdvance();
    });
  }

  void _onPreludeStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted && beat == 0) {
      _stopPreludeAudio();
      widget.onAdvance();
    }
  }

  Future<void> _startPrelude() async {
    _preludeController.forward(from: 0);
    await _playPreludeAudio();
  }

  Future<void> _playPreludeAudio() async {
    if (_preludeAudioActive) return;
    _preludeAudioActive = true;
    await _oceanPlayer.setReleaseMode(ReleaseMode.loop);
    await _windPlayer.setReleaseMode(ReleaseMode.loop);
    await _oceanPlayer.play(
      AssetSource('audio/sfx/water.wav'),
      volume: .34,
    );
    await _windPlayer.play(
      AssetSource('audio/sfx/wind_soft.wav'),
      volume: .24,
    );
  }

  Future<void> _stopPreludeAudio() async {
    if (!_preludeAudioActive) return;
    _preludeAudioActive = false;
    await _oceanPlayer.stop();
    await _windPlayer.stop();
  }

  Future<void> _playScene2Ambient() async {
    if (_scene2AudioActive) return;
    _scene2AudioActive = true;
    await _oceanPlayer.setReleaseMode(ReleaseMode.loop);
    await _windPlayer.setReleaseMode(ReleaseMode.loop);
    await _oceanPlayer.play(
      AssetSource('audio/sfx/water.wav'),
      volume: .18,
    );
    await _windPlayer.play(
      AssetSource('audio/sfx/wind_soft.wav'),
      volume: .06,
    );
  }

  Future<void> _stopScene2Ambient() async {
    if (!_scene2AudioActive) return;
    _scene2AudioActive = false;
    await _oceanPlayer.stop();
    await _windPlayer.stop();
  }

  @override
  void dispose() {
    _preludeController
      ..removeStatusListener(_onPreludeStatus)
      ..dispose();
    _oceanPlayer.dispose();
    _windPlayer.dispose();
    super.dispose();
  }

  Widget _buildScene2Interlude() {
    if (beat == 5) {
      return _Chapter16OceanWarningTransition(
        transitionKeyPrefix: 'm77_20_scene1_scene2',
        gabaAuraSaturation: .50,
        mapAsset: widget.mapAsset,
        sceneBeings: widget.sceneBeings,
        onComplete: widget.onAdvance,
        onExit: widget.onExit,
      );
    }

    if (beat == 11) {
      return _Chapter16OceanWarningTransition(
        transitionKeyPrefix: 'm77_19_scene2_ocean_warning',
        gabaAuraSaturation: 1.0,
        mapAsset: widget.mapAsset,
        sceneBeings: widget.sceneBeings,
        onComplete: widget.onAdvance,
        onExit: widget.onExit,
      );
    }

    if (beat == 13) {
      return _Chapter16KapreWaterDefenseCinematic(
        assets: _chapter16KapreDefenseCinematicAssets,
        panel: widget.panel,
        onComplete: widget.onAdvance,
        onExit: widget.onExit,
      );
    }

    if (beat == 15) {
      return Material(
        key: const Key('m77_15_scene2_displacement_blackout'),
        color: Colors.black,
        child: TweenAnimationBuilder<double>(
          tween: Tween<double>(begin: 0, end: 1),
          duration: const Duration(milliseconds: 1100),
          curve: Curves.easeOutCubic,
          builder: (context, t, _) => ColoredBox(
            color: Color.lerp(
                  const Color(0xFFF4F0E1),
                  Colors.black,
                  t,
                ) ??
                Colors.black,
          ),
        ),
      );
    }

    // Beats 5 and 6 are court-only connective tissue:
    // Scene 1 clears immediately, then Scene 2 begins without a second click.
    return Material(
      key: Key('m77_19_scene_bridge_$beat'),
      color: const Color(0xFF050809),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          _Chapter16CourtTableau(
            mapAsset: widget.mapAsset,
            sceneBeings: widget.sceneBeings,
            panProgress: 1,
            key: Key('m77_19_scene_bridge_court_$beat'),
          ),
          Positioned(
            left: 24,
            top: 18,
            child: IconButton.filledTonal(
              key: Key('m77_19_scene_bridge_exit_$beat'),
              onPressed: widget.onExit,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildScene2Complete() => Material(
    key: const Key('m77_15_scene2_complete_black'), color: Colors.black,
    child: const Center(child: CircularProgressIndicator()));

  int get _scene2DialogueIndex => switch (beat) {
        7 => 1,
        8 => 2,
        9 => 3,
        10 => 4,
        12 => 5,
        14 => 6,
        _ => 0,
      };

  @override
  Widget build(BuildContext context) {
    if (beat == 0) {
      return _Chapter16Scene1CourtPrelude(
        mapAsset: widget.mapAsset,
        sceneBeings: widget.sceneBeings,
        animation: _preludeController,
        onExit: widget.onExit,
      );
    }

    if (_scene2Interlude) return _buildScene2Interlude();
    if (_scene2Complete) return _buildScene2Complete();

    final portrait = _portraitAsset;
    final viewport = MediaQuery.sizeOf(context);
    final horizontalInset =
        (viewport.width * .025).clamp(16.0, 40.0).toDouble();
    final headerLeft =
        (viewport.width * .047).clamp(28.0, 60.0).toDouble();
    final compactLandscape = viewport.height < 500;
    final portraitWidth = compactLandscape
        ? (viewport.width * .26).clamp(150.0, 210.0).toDouble()
        : (viewport.width * .30).clamp(220.0, 390.0).toDouble();
    final portraitGap = compactLandscape
        ? (viewport.width * .012).clamp(8.0, 12.0).toDouble()
        : (viewport.width * .014).clamp(10.0, 18.0).toDouble();
    final portraitTop = compactLandscape
        ? 8.0
        : (viewport.height * .08).clamp(18.0, 44.0).toDouble();
    final portraitBottom = compactLandscape
        ? 8.0
        : (viewport.height * .18).clamp(58.0, 98.0).toDouble();
    final dialogueBottom = compactLandscape
        ? 8.0
        : (viewport.height * .065).clamp(18.0, 34.0).toDouble();
    final contentRight = portrait == null
        ? horizontalInset
        : horizontalInset + portraitWidth + portraitGap;
    final dialogueTop = compactLandscape ? viewport.height * .34 : null;
    final dialogueFont = compactLandscape
        ? (viewport.width * .016).clamp(15.0, 18.0).toDouble()
        : (viewport.width * .018).clamp(16.0, 21.0).toDouble();
    final supportingFont = compactLandscape
        ? (viewport.width * .0105).clamp(10.5, 12.0).toDouble()
        : (viewport.width * .0115).clamp(11.0, 13.0).toDouble();
    final titleFont = compactLandscape
        ? (viewport.width * .017).clamp(16.0, 19.0).toDouble()
        : (viewport.width * .019).clamp(17.0, 22.0).toDouble();

    return Material(
      color: const Color(0xFF050809),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Positioned.fill(
            child: _Chapter16CourtTableau(
              mapAsset: widget.mapAsset,
              sceneBeings: widget.sceneBeings,
              panProgress: 1,
              key: const Key('m77_10_scene1_live_court_background'),
            ),
          ),
          const Positioned.fill(
            child: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.centerLeft,
                  end: Alignment.centerRight,
                  colors: <Color>[
                    Color(0xEC060809),
                    Color(0xCC060809),
                    Color(0x76060809),
                    Color(0x26060809),
                  ],
                  stops: <double>[0, .45, .76, 1],
                ),
              ),
            ),
          ),
          Positioned(
            left: 24,
            top: 18,
            child: IconButton.filledTonal(
              key: const Key('m77_10_scene1_exit'),
              onPressed: widget.onExit,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          Positioned(
            left: headerLeft,
            top: portraitTop + 10,
            right: contentRight,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                const Text(
                  'CHAPTER 16 · SIQUIJOR',
                  key: Key('m77_10_scene1_header_chapter'),
                  style: TextStyle(
                    color: MythicColors.brassBright,
                    fontSize: 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 2.2,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  _sceneTitle,
                  key: const Key('m77_15_scene_title'),
                  style: TextStyle(
                    color: const Color(0xFFF7F1E7),
                    fontSize: titleFont,
                    height: 1.1,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          if (portrait != null)
            Positioned(
              right: horizontalInset,
              top: portraitTop,
              bottom: portraitBottom,
              width: portraitWidth,
              child: TweenAnimationBuilder<double>(
                key: ValueKey<String>('m77_10_scene1_speaker_${_speaker}_$beat'),
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 520),
                curve: Curves.easeOutCubic,
                builder: (context, t, child) => Transform.translate(
                  offset: Offset(34 * (1 - t), 0),
                  child: Opacity(opacity: t, child: child),
                ),
                child: _Chapter16Scene1PortraitFrame(
                  asset: portrait,
                  alignment: _portraitAlignment,
                  scale: _portraitScale,
                  flipX: _flipPortrait,
                  imageKey:
                      Key('m77_10_scene1_portrait_${_speaker.toLowerCase()}'),
                ),
              ),
            ),
          Positioned(
            left: horizontalInset,
            right: contentRight,
            top: dialogueTop,
            bottom: dialogueBottom,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xF0121718),
                border: Border.all(color: const Color(0xAA9F8245), width: 1.2),
                borderRadius: BorderRadius.circular(18),
                boxShadow: const <BoxShadow>[
                  BoxShadow(
                    color: Color(0xA0000000),
                    blurRadius: 28,
                    offset: Offset(0, 10),
                  ),
                ],
              ),
              child: SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(
                  compactLandscape ? 18 : 24,
                  compactLandscape ? 12 : 18,
                  compactLandscape ? 16 : 20,
                  compactLandscape ? 10 : 16,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    Text(
                      _speaker,
                      style: const TextStyle(
                        color: Color(0xFFD8BD6D),
                        fontSize: 12,
                        fontWeight: FontWeight.w900,
                        letterSpacing: 1.8,
                      ),
                    ),
                    SizedBox(height: compactLandscape ? 6 : 10),
                    Text(
                      _line,
                      style: TextStyle(
                        color: const Color(0xFFF7F1E6),
                        fontSize: dialogueFont,
                        height: 1.30,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    if (_supportingLine != null) ...<Widget>[
                      SizedBox(height: compactLandscape ? 5 : 8),
                      Text(
                        _supportingLine!,
                        style: TextStyle(
                          color: const Color(0xFFD8D0C2),
                          fontSize: supportingFont,
                          height: 1.32,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ],
                    SizedBox(height: compactLandscape ? 8 : 14),
                    Row(
                      children: <Widget>[
                        Text(
                          beat <= 4 ? '$beat / 4' : '$_scene2DialogueIndex / 6',
                          style: const TextStyle(
                            color: Color(0xFF9E916F),
                            fontSize: 11,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Spacer(),
                        FilledButton.tonalIcon(
                          style: SuroyUi.primaryButton(context, compact: true),
                          key: Key('m77_15_continue_$beat'),
                          onPressed: widget.onAdvance,
                          icon: const Icon(Icons.chevron_right),
                          label: const Text('CONTINUE'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chapter16OceanWarningTransition extends StatefulWidget {
  const _Chapter16OceanWarningTransition({
    required this.transitionKeyPrefix,
    required this.gabaAuraSaturation,
    required this.mapAsset,
    required this.sceneBeings,
    required this.onComplete,
    required this.onExit,
  });

  final String transitionKeyPrefix;
  final double gabaAuraSaturation;
  final String mapAsset;
  final List<SuroyPixelCourtVisualBeing> sceneBeings;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  @override
  State<_Chapter16OceanWarningTransition> createState() =>
      _Chapter16OceanWarningTransitionState();
}

class _Chapter16OceanWarningTransitionState
    extends State<_Chapter16OceanWarningTransition>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 5200),
  )..addStatusListener(_onStatus);

  @override
  void initState() {
    super.initState();
    _controller.forward();
  }

  void _onStatus(AnimationStatus status) {
    if (status == AnimationStatus.completed && mounted) {
      widget.onComplete();
    }
  }

  @override
  void dispose() {
    _controller
      ..removeStatusListener(_onStatus)
      ..dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      key: Key('${widget.transitionKeyPrefix}_pan_shake'),
      color: const Color(0xFF050809),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;

              // The tableau's panProgress=1 is the party/forest side and
              // panProgress=0 is the ocean/right side. Move left -> right
              // toward the ocean, hold for the impact shake, then settle back.
              final double panProgress;
              if (t < .54) {
                final local = (t / .54).clamp(0.0, 1.0);
                panProgress = 1 - Curves.easeInOutCubic.transform(local);
              } else if (t < .72) {
                panProgress = 0;
              } else {
                final local = ((t - .72) / .28).clamp(0.0, 1.0);
                panProgress = Curves.easeInOutCubic.transform(local);
              }

              var shakeX = 0.0;
              var shakeY = 0.0;
              if (t >= .54 && t < .72) {
                final local = ((t - .54) / .18).clamp(0.0, 1.0);
                final phase = (local * 12).floor();
                final sign = phase.isEven ? 1.0 : -1.0;
                final strength = local < .38 ? 3.0 : 7.5;
                shakeX = sign * strength;
                shakeY = -sign * strength * .34;
              }

              final auraStrength = t < .30
                  ? Curves.easeOutCubic.transform((t / .30).clamp(0.0, 1.0))
                  : t < .78
                      ? 1.0
                      : (1 - ((t - .78) / .22).clamp(0.0, 1.0)) * .86;

              return Transform.translate(
                offset: Offset(shakeX, shakeY),
                child: _Chapter16CourtTableau(
                  mapAsset: widget.mapAsset,
                  sceneBeings: widget.sceneBeings,
                  panProgress: panProgress,
                  showGabaAura: true,
                  gabaAuraStrength: auraStrength,
                  gabaAuraSaturation: widget.gabaAuraSaturation,
                  gabaAuraKeyPrefix: widget.transitionKeyPrefix,
                  key: Key('${widget.transitionKeyPrefix}_court'),
                ),
              );
            },
          ),
          AnimatedBuilder(
            animation: _controller,
            builder: (context, _) {
              final t = _controller.value;
              final active = t >= .62 && t < .72;
              final opacity = active
                  ? ((t - .62) / .10).clamp(0.0, 1.0) * .14
                  : 0.0;
              return IgnorePointer(
                child: ColoredBox(
                  color: const Color(0xFFD8E1D8).withValues(alpha: opacity),
                ),
              );
            },
          ),
          Positioned(
            left: 24,
            top: 18,
            child: IconButton.filledTonal(
              key: Key('${widget.transitionKeyPrefix}_exit'),
              onPressed: widget.onExit,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chapter16KapreWaterDefenseCinematic extends StatefulWidget {
  const _Chapter16KapreWaterDefenseCinematic({
    required this.assets,
    required this.panel,
    required this.onComplete,
    required this.onExit,
  });

  final List<String> assets;
  final int panel;
  final VoidCallback onComplete;
  final VoidCallback onExit;

  @override
  State<_Chapter16KapreWaterDefenseCinematic> createState() =>
      _Chapter16KapreWaterDefenseCinematicState();
}

class _Chapter16KapreWaterDefenseCinematicState
    extends State<_Chapter16KapreWaterDefenseCinematic> {
  int get _panel => widget.panel;

  void _advancePanel() => widget.onComplete();

  @override
  Widget build(BuildContext context) {
    final viewport = MediaQuery.sizeOf(context);
    final compactLandscape = viewport.height < 500;
    final inset = compactLandscape ? 4.0 : 8.0;

    return Material(
      key: const Key('m77_17_kapre_water_defense_cinematic'),
      color: Colors.black,
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          Padding(
            padding: EdgeInsets.all(inset),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(compactLandscape ? 8 : 14),
              child: AnimatedSwitcher(
                duration: const Duration(milliseconds: 420),
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                child: SizedBox.expand(
                  key: ValueKey<int>(_panel),
                  child: Image.asset(
                    widget.assets[_panel],
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.high,
                    gaplessPlayback: true,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            left: compactLandscape ? 12 : 18,
            top: compactLandscape ? 10 : 14,
            child: IconButton.filledTonal(
              key: const Key('m77_17_cinematic_exit'),
              onPressed: widget.onExit,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
          Positioned(
            left: compactLandscape ? 14 : 22,
            bottom: compactLandscape ? 12 : 18,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: const Color(0xB8141718),
                borderRadius: BorderRadius.circular(999),
                border: Border.all(color: const Color(0x779F8245)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(
                  horizontal: compactLandscape ? 10 : 13,
                  vertical: compactLandscape ? 6 : 8,
                ),
                child: Text(
                  '${_panel + 1} / ${widget.assets.length}',
                  key: const Key('m77_17_cinematic_panel_counter'),
                  style: TextStyle(
                    color: MythicColors.brassBright,
                    fontSize: compactLandscape ? 11 : 12,
                    fontWeight: FontWeight.w900,
                    letterSpacing: 1.1,
                  ),
                ),
              ),
            ),
          ),
          Positioned(
            right: compactLandscape ? 14 : 22,
            bottom: compactLandscape ? 10 : 16,
            child: FilledButton.tonalIcon(
              style: SuroyUi.primaryButton(context, compact: true),
              key: const Key('m77_17_cinematic_continue'),
              onPressed: _advancePanel,
              icon: const Icon(Icons.chevron_right),
              label: Text(
                _panel >= widget.assets.length - 1 ? 'CONTINUE' : 'CONTINUE',
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chapter16Scene1PortraitFrame extends StatelessWidget {
  const _Chapter16Scene1PortraitFrame({
    required this.asset,
    required this.alignment,
    required this.scale,
    required this.flipX,
    required this.imageKey,
  });

  final String asset;
  final Alignment alignment;
  final double scale;
  final bool flipX;
  final Key imageKey;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(28),
        border: Border.all(color: const Color(0xAA9F8245), width: 1.3),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0xA6000000),
            blurRadius: 24,
            offset: Offset(0, 12),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: <Color>[
                    Color(0xFF2F2B27),
                    Color(0xFF141717),
                  ],
                ),
              ),
            ),
            Positioned.fill(
              child: Transform(
                alignment: Alignment.center,
                transform: Matrix4.diagonal3Values(
                  flipX ? -scale : scale,
                  scale,
                  1,
                ),
                child: SizedBox.expand(
                  child: Image.asset(
                    asset,
                    key: imageKey,
                    fit: BoxFit.cover,
                    alignment: alignment,
                    filterQuality: FilterQuality.high,
                    isAntiAlias: true,
                    gaplessPlayback: true,
                  ),
                ),
              ),
            ),
            const Positioned(
              left: 16,
              right: 16,
              bottom: 0,
              child: IgnorePointer(
                child: DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.bottomCenter,
                      end: Alignment.topCenter,
                      colors: <Color>[
                        Color(0x8C050809),
                        Color(0x00050809),
                      ],
                    ),
                  ),
                  child: SizedBox(height: 88),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Chapter16Scene1CourtPrelude extends StatelessWidget {
  const _Chapter16Scene1CourtPrelude({
    required this.mapAsset,
    required this.sceneBeings,
    required this.animation,
    required this.onExit,
  });

  final String mapAsset;
  final List<SuroyPixelCourtVisualBeing> sceneBeings;
  final Animation<double> animation;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: const Color(0xFF050809),
      child: Stack(
        fit: StackFit.expand,
        children: <Widget>[
          AnimatedBuilder(
            animation: animation,
            builder: (context, _) => _Chapter16CourtTableau(
              mapAsset: mapAsset,
              sceneBeings: sceneBeings,
              panProgress: Curves.easeInOut.transform(animation.value),
              key: const Key('m77_10_scene1_ocean_to_party_pan'),
            ),
          ),
          Positioned(
            left: 24,
            top: 18,
            child: IconButton.filledTonal(
              key: const Key('m77_10_scene1_prelude_exit'),
              onPressed: onExit,
              icon: const Icon(Icons.arrow_back),
            ),
          ),
        ],
      ),
    );
  }
}

class _Chapter16ApprovedGabaCorruptionAura extends StatefulWidget {
  const _Chapter16ApprovedGabaCorruptionAura({
    required this.saturation,
  });

  final double saturation;

  @override
  State<_Chapter16ApprovedGabaCorruptionAura> createState() =>
      _Chapter16ApprovedGabaCorruptionAuraState();
}

class _Chapter16ApprovedGabaCorruptionAuraState
    extends State<_Chapter16ApprovedGabaCorruptionAura>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2200),
  );

  @override
  void initState() {
    super.initState();
    _controller.repeat();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) {
      _controller
        ..stop()
        ..value = .18;
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  List<double> _saturationMatrix(double saturation) {
    final s = saturation.clamp(0.0, 1.0);
    const r = .2126;
    const g = .7152;
    const b = .0722;
    final inverse = 1 - s;
    return <double>[
      inverse * r + s, inverse * g, inverse * b, 0, 0,
      inverse * r, inverse * g + s, inverse * b, 0, 0,
      inverse * r, inverse * g, inverse * b + s, 0, 0,
      0, 0, 0, 1, 0,
    ];
  }

  Widget _paint(double progress) => ColorFiltered(
        colorFilter: ColorFilter.matrix(
          _saturationMatrix(widget.saturation),
        ),
        child: CustomPaint(
          painter: _Chapter16ApprovedGabaCorruptionAuraPainter(
            progress: progress,
          ),
          child: const SizedBox.expand(),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final reduceMotion =
        MediaQuery.maybeOf(context)?.disableAnimations ?? false;
    if (reduceMotion) return _paint(.18);

    return AnimatedBuilder(
      animation: _controller,
      builder: (context, _) => _paint(_controller.value),
    );
  }
}

class _Chapter16ApprovedGabaCorruptionAuraPainter extends CustomPainter {
  const _Chapter16ApprovedGabaCorruptionAuraPainter({
    required this.progress,
  });

  final double progress;

  Path _wavyBlob(
    Size size, {
    required double phase,
    required double baseRadius,
    required double waveA,
    required double waveB,
  }) {
    final center = Offset(size.width * .50, size.height * .55);
    final path = Path();
    const samples = 72;

    for (var i = 0; i <= samples; i++) {
      final a = math.pi * 2 * i / samples;
      final wave =
          math.sin(a * 5 + phase) * waveA +
          math.sin(a * 8 - phase * 1.35) * waveB +
          math.sin(a * 3 + phase * .65) * waveB * .55;
      final radius = baseRadius * (1 + wave);
      const xScale = 1.08;
      const yScale = .92;
      final p = Offset(
        center.dx + math.cos(a) * radius * xScale,
        center.dy + math.sin(a) * radius * yScale,
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();
    return path;
  }

  @override
  void paint(Canvas canvas, Size size) {
    final phase = progress * math.pi * 2;
    final pulse = .90 + .20 * ((math.sin(phase) + 1) / 2);
    final base = math.min(size.width, size.height) * .42 * pulse;

    final outer = _wavyBlob(
      size,
      phase: phase,
      baseRadius: base,
      waveA: .095,
      waveB: .052,
    );
    final inner = _wavyBlob(
      size,
      phase: -phase * 1.18,
      baseRadius: base * .82,
      waveA: .075,
      waveB: .042,
    );

    final outerBounds = outer.getBounds();
    final innerBounds = inner.getBounds();

    canvas.drawPath(
      outer,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0xB04A126F),
            Color(0x9930164C),
            Color(0x66220B35),
            Color(0x00170A24),
          ],
          stops: <double>[0, .45, .76, 1],
        ).createShader(outerBounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 5),
    );

    canvas.drawPath(
      inner,
      Paint()
        ..shader = const RadialGradient(
          colors: <Color>[
            Color(0x8FC6283D),
            Color(0x667A1732),
            Color(0x001A0A20),
          ],
          stops: <double>[0, .46, 1],
        ).createShader(innerBounds)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 4),
    );

    final rim = Paint()
      ..color = const Color(0xFF6E238F).withValues(alpha: .78)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.4, size.width * .016)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 2.5);
    canvas.drawPath(outer, rim);

    final redRim = Paint()
      ..color = const Color(0xFFE03850).withValues(alpha: .72)
      ..style = PaintingStyle.stroke
      ..strokeWidth = math.max(1.1, size.width * .011)
      ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 1.8);

    for (var i = 0; i < 3; i++) {
      final arcRect = Rect.fromCenter(
        center: Offset(size.width * (.46 + i * .035), size.height * .57),
        width: size.width * (.48 + i * .08),
        height: size.height * (.34 + i * .05),
      );
      canvas.drawArc(
        arcRect,
        phase + i * 1.7,
        .55 + .16 * math.sin(phase + i),
        false,
        redRim,
      );
    }
  }

  @override
  bool shouldRepaint(
    covariant _Chapter16ApprovedGabaCorruptionAuraPainter oldDelegate,
  ) =>
      oldDelegate.progress != progress;
}

class _Chapter16CourtTableau extends StatelessWidget {
  const _Chapter16CourtTableau({
    super.key,
    required this.mapAsset,
    required this.sceneBeings,
    required this.panProgress,
    this.showGabaAura = false,
    this.gabaAuraStrength = 0,
    this.gabaAuraSaturation = 1.0,
    this.gabaAuraKeyPrefix,
  });

  final String mapAsset;
  final List<SuroyPixelCourtVisualBeing> sceneBeings;
  final double panProgress;
  final bool showGabaAura;
  final double gabaAuraStrength;
  final double gabaAuraSaturation;
  final String? gabaAuraKeyPrefix;

  static const int _boyCourtHex = 3; // visible Hex 12

  double _figureSizeFor(String beingId, double base) => switch (beingId) {
        'duwende' => base * .92,
        'aswang' => base * 1.18,
        'tikbalang' => base * 1.42,
        _ => base * 1.15,
      };

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final viewport = Size(constraints.maxWidth, constraints.maxHeight);
        final sceneWidth = viewport.width * 1.20;
        final travel = sceneWidth - viewport.width;
        final sceneSize = Size(sceneWidth, viewport.height);
        final layout = SuroyCourt3x10Foundation.fit(sceneSize);
        final x = -travel * (1 - panProgress.clamp(0.0, 1.0));

        // M77.20: do not reveal the Gaba Bakunawa here; only its spreading
        // seven-hex ocean-side aura should form across the rightmost live court.
        final oceanAuraHexes = List<int>.generate(SuroyCourt3x10Foundation.hexCount, (index) => index)
          ..sort((a, b) {
            final xCompare =
                layout.centers[b].dx.compareTo(layout.centers[a].dx);
            if (xCompare != 0) return xCompare;
            return layout.centers[a].dy.compareTo(layout.centers[b].dy);
          });
        final auraHexes = oceanAuraHexes.take(7).toList(growable: false);
        final auraOpacity = gabaAuraStrength.clamp(0.0, 1.0);

        return ClipRect(
          child: Transform.translate(
            offset: Offset(x, 0),
            child: OverflowBox(
              alignment: Alignment.centerLeft,
              minWidth: sceneWidth,
              maxWidth: sceneWidth,
              minHeight: viewport.height,
              maxHeight: viewport.height,
              child: SizedBox(
                width: sceneWidth,
                height: viewport.height,
                child: Stack(
                  fit: StackFit.expand,
                  children: <Widget>[
                    Positioned.fill(
                      child: Image.asset(
                        mapAsset,
                        key: const Key('m77_10_scene1_actual_siquijor_map'),
                        fit: BoxFit.cover,
                        alignment: Alignment.center,
                        filterQuality: FilterQuality.high,
                      ),
                    ),
                    if (showGabaAura && auraOpacity > 0)
                      for (var i = 0; i < auraHexes.length; i++)
                        Builder(
                          builder: (context) {
                            final hex = auraHexes[i];
                            final anchor = layout.centers[hex];
                            final auraSize = layout.hitRadius * 2.72;
                            final scale = .88 + auraOpacity * .12;
                            return Positioned(
                              key: Key(
                                '${gabaAuraKeyPrefix ?? 'm77_21_gaba_aura'}_hex_$hex',
                              ),
                              left: anchor.dx - auraSize / 2,
                              top: anchor.dy - auraSize / 2,
                              width: auraSize,
                              height: auraSize,
                              child: IgnorePointer(
                                child: Opacity(
                                  opacity: auraOpacity,
                                  child: Transform.scale(
                                    scale: scale,
                                    child: _Chapter16ApprovedGabaCorruptionAura(
                                      saturation: gabaAuraSaturation,
                                    ),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                    for (final being in sceneBeings)
                      Builder(
                        builder: (context) {
                          final size = _figureSizeFor(
                            being.beingId,
                            layout.hitRadius * 1.75,
                          );
                          final anchor = layout.centers[being.hex];
                          return Positioned(
                            key: Key('m77_10_scene1_being_${being.beingId}_${being.hex}'),
                            left: anchor.dx - size / 2,
                            top: anchor.dy - size * .76,
                            width: size,
                            height: size,
                            child: IgnorePointer(
                              child: SuroyEndgameBeingFigure(
                                beingId: being.beingId,
                                hp: being.hp,
                                maxHp: being.maxHp,
                                size: size,
                              ),
                            ),
                          );
                        },
                      ),
                    Builder(
                      builder: (context) {
                        final anchor = layout.centers[_boyCourtHex];
                        final height = layout.hitRadius * 1.42;
                        return Positioned(
                          key: const Key('m77_10_scene1_boy_display_hex12'),
                          left: anchor.dx - height * .21,
                          top: anchor.dy - height * .82,
                          width: height * .42,
                          height: height,
                          child: IgnorePointer(
                            child: Image.asset(
                              _chapter16CourtBoyAsset,
                              fit: BoxFit.contain,
                              alignment: Alignment.bottomCenter,
                              filterQuality: FilterQuality.high,
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _ManananggalLowerBodyMarker extends StatelessWidget {
  const _ManananggalLowerBodyMarker({
    required this.being,
  });

  final SuroyPlayerBeing being;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: 'Allied manananggal lower body shared HP ${being.hp}',
      child: Container(
        key: Key('m49_manananggal_lower_${being.runtimeId}'),
        width: 30,
        height: 30,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xCC17121D),
          border: Border.all(
            color: const Color(0xFFCFA7E8),
            width: 1.5,
          ),
        ),
        child: Text(
          'L ${being.hp}',
          style: const TextStyle(
            color: Color(0xFFF5E8FF),
            fontSize: 8,
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
    );
  }
}
class _AdventureMarkerBadge extends StatelessWidget {
  const _AdventureMarkerBadge({required this.marker});

  final SuroyAdventureMarker marker;

  @override
  Widget build(BuildContext context) => Container(
        key: Key('m20_marker_${marker.id}'),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        decoration: BoxDecoration(
          color: const Color(0xE61A1710),
          border: Border.all(color: const Color(0xFFFFD86B)),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          marker.label,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: MythicColors.brassBright,
            fontSize: 8,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

class _MapStatusChip extends StatelessWidget {
  const _MapStatusChip({
    super.key,
    required this.label,
  });

  final String label;

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          color: const Color(0xDD0A1215),
          border: Border.all(color: const Color(0xFF8B6D34)),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
          child: Text(
            label,
            style: const TextStyle(
              color: MythicColors.brassBright,
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ),
      );
}

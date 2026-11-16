import 'dart:async';

import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

import '../court/domain/suroy_hex_rules.dart';
import '../domain/legendary_manifestation.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_climax_gameplay.dart';
import '../domain/suroy_encounter_state.dart';
import '../data/suroy_persistence_repository.dart';
import '../domain/suroy_endgame_prototype.dart';
import '../domain/suroy_manifestation.dart';
import 'suroy_endgame_cinematic_contract.dart';
import 'suroy_endgame_court_bridge.dart';
import 'suroy_holy_rain_presentation.dart';
import 'suroy_story_hud.dart';
import 'suroy_aftermath_presentation.dart';

/// First visible Suroy endgame prototype.
///
/// The Siquijor endgame Court is the intentional KAPTAN / Leviathan climax.
/// This screen is fully Suroy-owned, including its exact-hex coordinate rules.
class SuroyEndgameCourtScreen extends StatefulWidget {
  const SuroyEndgameCourtScreen({
    super.key,
    this.initialCheckpoint,
    this.storyMode = false,
    this.persistenceRepository = const SuroyPersistenceRepository(),
  });

  final SuroyEndgameCheckpoint? initialCheckpoint;
  final bool storyMode;
  final SuroyPersistenceRepository persistenceRepository;

  @override
  State<SuroyEndgameCourtScreen> createState() =>
      _SuroyEndgameCourtScreenState();
}

class _SuroyEndgameCourtScreenState extends State<SuroyEndgameCourtScreen> {
  final SuroyEndgameCourtBridge _bridge = const SuroyEndgameCourtBridge();
  late SuroyEndgamePrototypeOrchestrator _orchestrator;
  String? _failureMessage;
  SuroyClimaxGameplayState? _climaxGameplay;
  bool _debugHud = false;
  SuroyEndgameCinematicStage _cinematicStage = SuroyEndgameCinematicStage.idle;
  bool _cinematicRunning = false;
  int _cinematicGeneration = 0;
  Timer? _cinematicTimer;
  Completer<bool>? _cinematicDelayCompleter;
  static const _cinematicTiming = SuroyEndgameCinematicTiming();

  @override
  void initState() {
    super.initState();
    final checkpoint = widget.initialCheckpoint;
    _orchestrator = checkpoint == null
        ? SuroyEndgamePrototypeOrchestrator.create()
        : SuroyEndgamePrototypeOrchestrator.restore(checkpoint: checkpoint);
  }

  SuroyEndgameCourtProjection get _projection => _bridge.project(
        state: _orchestrator.state,
        tributeEligibility: _orchestrator.tributeEligibility,
      );

  void _apply(SuroyEndgamePrototypeOutcome outcome) {
    setState(() {
      _failureMessage = outcome.failure?.message;
    });
    if (outcome.succeeded && widget.storyMode) {
      unawaited(_persistStoryState());
    }
  }

  Future<void> _persistStoryState() async {
    try {
      final campaign = _orchestrator.state.campaign;
      await widget.persistenceRepository.saveCampaign(campaign);

      if (campaign.campaignCompleted || campaign.activeCheckpointId == null) {
        await widget.persistenceRepository.clearEndgameCheckpoint();
        return;
      }

      final checkpoint = widget.initialCheckpoint;
      if (checkpoint != null) {
        await widget.persistenceRepository.saveEndgameCheckpoint(checkpoint);
      }
    } on Object catch (_) {
      if (!mounted) return;
      setState(() {
        _failureMessage =
            'Story progress could not be saved. Your current session is still active.';
      });
    }
  }

  void _runPrimaryAction() {
    final state = _orchestrator.state;
    final phase = state.encounter.phase;

    switch (phase) {
      case SuroyEncounterPhase.tributeAvailable:
        final prepared = _orchestrator.prepareTribute();
        if (!prepared.succeeded) {
          _apply(prepared);
          return;
        }
        _apply(_orchestrator.startTributeTransition());
      case SuroyEncounterPhase.tributeTransition:
        _apply(_orchestrator.commitTribute());
      case SuroyEncounterPhase.legendaryManifestation:
        if (state.legendarySession == null) {
          _apply(_orchestrator.beginLegendaryManifestation());
        } else {
          _apply(_orchestrator.advanceLegendaryManifestation());
        }
      case SuroyEncounterPhase.climax:
        if (state.climaxSession == null) {
          final outcome = _orchestrator.beginClimaxEncounter();
          _apply(outcome);
          final session = _orchestrator.state.climaxSession;
          if (outcome.succeeded && session != null) {
            setState(() {
              _climaxGameplay =
                  const SuroyClimaxGameplayService().begin(session);
            });
          }
        } else if (_climaxGameplay == null) {
          setState(() {
            _climaxGameplay =
                const SuroyClimaxGameplayService().begin(state.climaxSession!);
          });
        } else {
          _performHolyRain();
        }
      case SuroyEncounterPhase.setup:
      case SuroyEncounterPhase.exploration:
      case SuroyEncounterPhase.combat:
      case SuroyEncounterPhase.postBattle:
        _commitChapter20Handoff();
      case SuroyEncounterPhase.resolved:
        if (_orchestrator.state.campaign.currentChapterId == 'chapter_20' &&
            !_orchestrator.state.campaign.campaignCompleted) {
          _completeChapter20Aftermath();
        }
    }
  }

  void _cancelCinematicDelay() {
    _cinematicTimer?.cancel();
    _cinematicTimer = null;

    final completer = _cinematicDelayCompleter;
    _cinematicDelayCompleter = null;
    if (completer != null && !completer.isCompleted) {
      completer.complete(false);
    }
  }

  Future<bool> _holdCinematicStage(
    SuroyEndgameCinematicStage stage,
    int generation,
  ) async {
    if (!mounted || generation != _cinematicGeneration) {
      return false;
    }

    _cancelCinematicDelay();
    setState(() {
      _cinematicStage = stage;
    });

    final completer = Completer<bool>();
    _cinematicDelayCompleter = completer;
    _cinematicTimer = Timer(_cinematicTiming.delayFor(stage), () {
      if (identical(_cinematicDelayCompleter, completer)) {
        _cinematicDelayCompleter = null;
        _cinematicTimer = null;
      }
      if (!completer.isCompleted) {
        completer.complete(
          mounted && generation == _cinematicGeneration,
        );
      }
    });

    return completer.future;
  }

  bool _applyCinematicOutcome(SuroyEndgamePrototypeOutcome outcome) {
    if (!outcome.succeeded) {
      setState(() {
        _failureMessage = outcome.failure?.message;
        _cinematicRunning = false;
        _cinematicStage = SuroyEndgameCinematicStage.idle;
      });
      return false;
    }
    setState(() {
      _failureMessage = null;
    });
    return true;
  }

  Future<void> _playTributeCinematic() async {
    if (_cinematicRunning ||
        _orchestrator.state.encounter.phase != SuroyEncounterPhase.tributeAvailable) {
      return;
    }

    final generation = ++_cinematicGeneration;
    setState(() {
      _cinematicRunning = true;
      _failureMessage = null;
    });

    final prepared = _orchestrator.prepareTribute();
    if (!_applyCinematicOutcome(prepared)) return;
    final started = _orchestrator.startTributeTransition();
    if (!_applyCinematicOutcome(started)) return;

    if (!await _holdCinematicStage(SuroyEndgameCinematicStage.tributeVow, generation)) return;
    if (!await _holdCinematicStage(SuroyEndgameCinematicStage.tributeGather, generation)) return;
    if (!await _holdCinematicStage(SuroyEndgameCinematicStage.tributeRelease, generation)) return;

    if (!_applyCinematicOutcome(_orchestrator.commitTribute())) return;
    if (!await _holdCinematicStage(SuroyEndgameCinematicStage.goldCoinFocus, generation)) return;

    if (!_applyCinematicOutcome(_orchestrator.beginLegendaryManifestation())) return;
    while (_orchestrator.state.encounter.phase ==
        SuroyEncounterPhase.legendaryManifestation) {
      if (!await _holdCinematicStage(
        SuroyEndgameCinematicStage.legendaryAwakening,
        generation,
      )) {
        return;
      }
      if (!_applyCinematicOutcome(_orchestrator.advanceLegendaryManifestation())) {
        return;
      }
    }

    if (!await _holdCinematicStage(SuroyEndgameCinematicStage.kaptanReveal, generation)) return;
    if (!mounted || generation != _cinematicGeneration) return;
    setState(() {
      _cinematicStage = SuroyEndgameCinematicStage.complete;
      _cinematicRunning = false;
    });
  }

  void _performHolyRain() {
    final gameplay = _climaxGameplay;
    if (gameplay == null) {
      return;
    }

    final outcome = const SuroyClimaxGameplayService().act(
      gameplay,
      SuroyKaptanClimaxAction.holyRain,
    );

    setState(() {
      _climaxGameplay = outcome.state;
      _failureMessage = outcome.message;
    });

    final resultKind = outcome.state.resultKind;
    if (resultKind != null) {
      _apply(_orchestrator.resolveClimaxEncounter(resultKind));
    }
  }

  void _forceClimaxFailure() {
    final gameplay = _climaxGameplay;
    if (gameplay == null) {
      return;
    }

    final outcome =
        const SuroyClimaxGameplayService().forceFailure(gameplay);

    setState(() {
      _climaxGameplay = outcome.state;
      _failureMessage = outcome.message;
    });

    final resultKind = outcome.state.resultKind;
    if (resultKind != null) {
      _apply(_orchestrator.resolveClimaxEncounter(resultKind));
    }
  }

  void _commitChapter20Handoff() {
    _apply(_orchestrator.commitPostBattleStory());
  }

  void _completeChapter20Aftermath() {
    _apply(_orchestrator.completeVictoryAftermath());
  }

  void _resetPrototype() {
    _cinematicGeneration++;
    _cancelCinematicDelay();
    _orchestrator.replay();
    setState(() {
      _failureMessage = null;
      _climaxGameplay = null;
      _cinematicRunning = false;
      _cinematicStage = SuroyEndgameCinematicStage.idle;
    });
  }

  @override
  void dispose() {
    _cinematicGeneration++;
    _cancelCinematicDelay();
    super.dispose();
  }

  String get _primaryLabel {
    final state = _orchestrator.state;
    return switch (state.encounter.phase) {
      SuroyEncounterPhase.tributeAvailable => 'BEGIN TRIBUTE',
      SuroyEncounterPhase.tributeTransition => 'COMMIT TRIBUTE',
      SuroyEncounterPhase.legendaryManifestation =>
        state.legendarySession == null
            ? 'AWAKEN GOLD COIN'
            : 'ADVANCE LEGENDARY SUMMON',
      SuroyEncounterPhase.climax =>
        state.climaxSession == null
            ? 'BEGIN KAPTAN CLIMAX'
            : _climaxGameplay == null
                ? 'LOAD CLIMAX'
                : _climaxGameplay!.finished
                    ? 'CLIMAX RESOLVED'
                    : 'HOLY RAIN',
      SuroyEncounterPhase.postBattle => 'ENTER CHAPTER 20',
      SuroyEncounterPhase.resolved =>
        state.campaign.currentChapterId == 'chapter_20' &&
                !state.campaign.campaignCompleted
            ? 'COMPLETE CHAPTER 20'
            : state.campaign.epilogueReady
                ? 'EPILOGUE READY'
                : 'RESOLVED',
      _ => 'CONTINUE',
    };
  }

  bool get _primaryEnabled {
    if (_cinematicRunning) return false;
    final state = _orchestrator.state;
    if (_projection.inputLocked &&
        state.encounter.phase != SuroyEncounterPhase.legendaryManifestation) {
      return false;
    }
    return switch (state.encounter.phase) {
      SuroyEncounterPhase.tributeAvailable => _projection.tributeActionAvailable,
      SuroyEncounterPhase.tributeTransition => true,
      SuroyEncounterPhase.legendaryManifestation => true,
      SuroyEncounterPhase.climax =>
        state.climaxSession == null ||
        _climaxGameplay == null ||
        (_climaxGameplay!.kaptanCanAct && !_climaxGameplay!.finished),
      SuroyEncounterPhase.postBattle => true,
      SuroyEncounterPhase.resolved =>
        state.campaign.currentChapterId == 'chapter_20' &&
        !state.campaign.campaignCompleted,
      _ => false,
    };
  }

  @override
  Widget build(BuildContext context) {
    final projection = _projection;
    final aftermath = SuroyAftermathPresentation.fromState(
      campaign: _orchestrator.state.campaign,
      encounter: _orchestrator.state.encounter,
      gameplay: _climaxGameplay,
    );
    final storyHud = SuroyStoryHudViewModel.fromState(
      campaign: _orchestrator.state.campaign,
      encounter: _orchestrator.state.encounter,
      projection: projection,
      cinematicStage: _cinematicStage,
      aftermath: aftermath,
    );
    return PisonetScreenScaffold(
      title: 'SUROY — SIQUIJOR', baybayin: '',
        actions: widget.storyMode
            ? const []
            : [
                IconButton(
                  key: const Key('m14_debug_toggle'),
                  tooltip: 'Developer status',
                  onPressed: () => setState(() => _debugHud = !_debugHud),
                  icon: Icon(
                    _debugHud ? Icons.bug_report : Icons.bug_report_outlined,
                  ),
                ),
              ],
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final wide = constraints.maxWidth >= 900;
            final court = _Court15PrototypeView(
              projection: projection,
              encounterPhase: _orchestrator.state.encounter.phase,
              cinematicStage: _cinematicStage,
              cinematicRunning: _cinematicRunning,
              climaxGameplay: _climaxGameplay,
              aftermath: aftermath,
            );
            final controls = _EndgameControlPanel(
              projection: projection,
              phase: _orchestrator.state.encounter.phase,
              primaryLabel: _primaryLabel,
              primaryEnabled: _primaryEnabled,
              failureMessage: _failureMessage,
              cinematicRunning: _cinematicRunning,
              onPrimary: _runPrimaryAction,
              onPlayCinematic: _playTributeCinematic,
              onReset: _resetPrototype,
              climaxGameplay: _climaxGameplay,
              onForceFailure: _forceClimaxFailure,
              aftermath: aftermath,
              campaign: _orchestrator.state.campaign,
              storyHud: storyHud,
              debugHud: _debugHud,
            );
            return Padding(
              padding: const EdgeInsets.all(12),
              child: wide
                  ? Row(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Expanded(flex: 7, child: court),
                        const SizedBox(width: 12),
                        SizedBox(width: 300, child: controls),
                      ],
                    )
                  : Column(
                      children: [
                        Expanded(child: court),
                        const SizedBox(height: 10),
                        controls,
                      ],
                    ),
            );
          },
        ),
      ),
    );
  }
}

class _Court15PrototypeView extends StatelessWidget {
  const _Court15PrototypeView({
    required this.projection,
    required this.encounterPhase,
    required this.cinematicStage,
    required this.cinematicRunning,
    required this.climaxGameplay,
    required this.aftermath,
  });

  final SuroyEndgameCourtProjection projection;
  final SuroyEncounterPhase encounterPhase;
  final SuroyEndgameCinematicStage cinematicStage;
  final bool cinematicRunning;
  final SuroyClimaxGameplayState? climaxGameplay;
  final SuroyAftermathPresentation aftermath;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('m9_court15_surface'),
      decoration: SuroyUi.dialogueDecoration,
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            color: const Color(0xE60A1519),
            child: Row(
              children: [
                const Expanded(
                  child: Text(
                    'COURT 15 — SIQUIJOR',
                    style: TextStyle(
                      color: Color(0xFFFFDB83),
                      fontWeight: FontWeight.w800,
                      letterSpacing: .8,
                    ),
                  ),
                ),
                Text(
                  encounterPhase.name.toUpperCase(),
                  key: const Key('m9_phase_label'),
                  style: const TextStyle(
                    color: Color(0xFFC5D0CF),
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return Stack(
                  fit: StackFit.expand,
                  children: [
                    if (projection.mapAsset != null)
                      Image.asset(
                        projection.mapAsset!,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) =>
                            const ColoredBox(color: Color(0xFF102228)),
                      ),
                    const DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            Color(0x16000000),
                            Color(0x56000000),
                          ],
                        ),
                      ),
                    ),
                    ...List<Widget>.generate(
                      SuroyHexRules.hexCount,
                      (globalHex) => _CourtHexMarker(
                        globalHex: globalHex,
                        constraints: constraints,
                      ),
                    ),
                    ...projection.placedManifestations.map(
                      (manifestation) => _BeingMarker(
                        manifestation: manifestation,
                        constraints: constraints,
                      ),
                    ),
                    if (cinematicRunning ||
                        cinematicStage != SuroyEndgameCinematicStage.idle)
                      _Court15CinematicLayer(
                        stage: cinematicStage,
                        manifestations: projection.placedManifestations.toList(growable: false),
                        constraints: constraints,
                      ),
                    if (projection.legendaryPresentationActive)
                      _LegendaryOverlay(cue: projection.legendaryCue),
                    if (projection.climaxReady ||
                        climaxGameplay != null ||
                        aftermath.showKaptanFarewell) ...[
                      Align(
                        alignment: const Alignment(-.62, -.62),
                        child: TweenAnimationBuilder<double>(
                          key: const Key('m10_kaptan_reveal'),
                          tween: Tween<double>(begin: .72, end: 1),
                          duration: const Duration(milliseconds: 900),
                          curve: Curves.easeOutBack,
                          builder: (context, scale, child) => Transform.scale(
                            scale: scale,
                            child: Opacity(opacity: scale.clamp(0.0, 1.0), child: child),
                          ),
                          child: const _LegendaryPlaceholder(
                            label: 'KAPTAN',
                            icon: Icons.flash_on,
                            key: Key('m9_kaptan_placeholder'),
                          ),
                        ),
                      ),
                      if (aftermath.showLeviathan)
                        Align(
                          alignment: const Alignment(.72, -.38),
                          child: _LeviathanClimaxVisual(
                            state: climaxGameplay?.leviathan,
                          ),
                        ),
                      if (climaxGameplay != null)
                        _HolyRainCourtEffect(
                          presentation:
                              SuroyHolyRainPresentation.fromGameplay(
                            climaxGameplay,
                          ),
                        ),
                    ],
                    if (aftermath.stage != SuroyAftermathVisualStage.none)
                      _AftermathOverlay(presentation: aftermath),
                    if (encounterPhase == SuroyEncounterPhase.tributeTransition)
                      const Align(
                        alignment: Alignment.bottomCenter,
                        child: Padding(
                          padding: EdgeInsets.only(bottom: 16),
                          child: _Banner(
                            key: Key('m9_tribute_banner'),
                            text: 'THE COMPANIONS CHOOSE THE TRIBUTE',
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _AftermathOverlay extends StatelessWidget {
  const _AftermathOverlay({required this.presentation});

  final SuroyAftermathPresentation presentation;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        key: const Key('m13_aftermath_overlay'),
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            duration: const Duration(milliseconds: 700),
            color: presentation.restoreCourtLight
                ? const Color(0x18FFF0BD)
                : const Color(0x22000000),
          ),
          Align(
            alignment: Alignment.bottomCenter,
            child: Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Container(
                key: const Key('m13_chapter20_handoff'),
                constraints: const BoxConstraints(maxWidth: 440),
                padding:
                    const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
                decoration: SuroyUi.dialogueDecoration,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      presentation.title,
                      style: const TextStyle(
                        color: Color(0xFFFFE59B),
                        fontSize: 15,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      presentation.caption,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Color(0xFFE6DDC6),
                        fontSize: 10,
                      ),
                    ),
                    if (presentation.showKaptanFarewell) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'KAPTAN: “You did well.”',
                        key: Key('m13_kaptan_farewell'),
                        style: TextStyle(
                          color: MythicColors.brassBright,
                          fontSize: 11,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ],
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

class _CourtHexMarker extends StatelessWidget {
  const _CourtHexMarker({
    required this.globalHex,
    required this.constraints,
  });

  final int globalHex;
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    final point = _hexPoint(globalHex, constraints);
    final display = SuroyHexRules.displayNumber(globalHex);
    return Positioned(
      left: point.dx - 11,
      top: point.dy - 11,
      width: 22,
      height: 22,
      child: Container(
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0x42081316),
          border: Border.all(color: const Color(0x99E6C56D), width: .7),
        ),
        child: Text(
          '$display',
          style: const TextStyle(
            color: Color(0xFFD9C88E),
            fontSize: 7,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}

class _BeingMarker extends StatelessWidget {
  const _BeingMarker({
    required this.manifestation,
    required this.constraints,
  });

  final SuroyCourtManifestationProjection manifestation;
  final BoxConstraints constraints;

  @override
  Widget build(BuildContext context) {
    final globalHex = manifestation.globalHex!;
    final point = _hexPoint(globalHex, constraints);
    final becomingTribute =
        manifestation.state == SuroyManifestationState.becomingTribute;
    return Positioned(
      left: point.dx - 34,
      top: point.dy - 42,
      width: 68,
      height: 84,
      child: Semantics(
        label:
            '${manifestation.beingId} ${manifestation.state.name} hex ${SuroyHexRules.displayNumber(globalHex)}',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              width: becomingTribute ? 48 : 42,
              height: becomingTribute ? 48 : 42,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: becomingTribute
                    ? const Color(0xE6E8C967)
                    : const Color(0xE6122428),
                border: Border.all(
                  color: becomingTribute
                      ? const Color(0xFFFFE59B)
                      : const Color(0xFFE7CA78),
                  width: becomingTribute ? 3 : 1.5,
                ),
                boxShadow: becomingTribute
                    ? const [
                        BoxShadow(
                          color: Color(0x99F1D879),
                          blurRadius: 16,
                          spreadRadius: 3,
                        ),
                      ]
                    : const [],
              ),
              child: Center(
                child: Text(
                  manifestation.beingId.substring(0, 1).toUpperCase(),
                  style: TextStyle(fontFamily: 'Cinzel', 
                    color: becomingTribute
                        ? const Color(0xFF2B2410)
                        : const Color(0xFFFFE29A),
                    fontSize: 20,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ),
            ),
            const SizedBox(height: 2),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 2),
              color: const Color(0xCC071014),
              child: Text(
                manifestation.beingId.toUpperCase(),
                key: Key('m9_being_${manifestation.beingId}'),
                maxLines: 1,
                style: const TextStyle(
                  color: MythicColors.brassBright,
                  fontSize: 8,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

Offset _hexPoint(int globalHex, BoxConstraints constraints) {
  final coordinates = SuroyHexRules.coordinates(globalHex);
  final row = coordinates.$1;
  final column = coordinates.$2;
  final usableWidth = constraints.maxWidth * .88;
  final usableHeight = constraints.maxHeight * .64;
  final left = constraints.maxWidth * .06;
  final top = constraints.maxHeight * .18;
  final x = left + usableWidth * ((column + .5) / SuroyHexRules.columnCount);
  final y = top + usableHeight * ((row + .5) / SuroyHexRules.rowCount);
  return Offset(x, y);
}

class _Court15CinematicLayer extends StatelessWidget {
  const _Court15CinematicLayer({
    required this.stage,
    required this.manifestations,
    required this.constraints,
  });

  final SuroyEndgameCinematicStage stage;
  final List<SuroyCourtManifestationProjection> manifestations;
  final BoxConstraints constraints;

  bool get _showTributeLight => switch (stage) {
        SuroyEndgameCinematicStage.tributeVow ||
        SuroyEndgameCinematicStage.tributeGather ||
        SuroyEndgameCinematicStage.tributeRelease => true,
        _ => false,
      };

  bool get _showGoldCoin => switch (stage) {
        SuroyEndgameCinematicStage.tributeGather ||
        SuroyEndgameCinematicStage.tributeRelease ||
        SuroyEndgameCinematicStage.goldCoinFocus ||
        SuroyEndgameCinematicStage.legendaryAwakening => true,
        _ => false,
      };

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Stack(
        fit: StackFit.expand,
        children: [
          AnimatedContainer(
            key: const Key('m10_cinematic_layer'),
            duration: const Duration(milliseconds: 450),
            color: stage == SuroyEndgameCinematicStage.idle
                ? const Color(0x00000000)
                : const Color(0x70000000),
          ),
          if (_showTributeLight)
            CustomPaint(
              key: const Key('m10_tribute_light'),
              painter: _TributeLightPainter(
                manifestations: manifestations,
                constraints: constraints,
                strong: stage != SuroyEndgameCinematicStage.tributeVow,
              ),
            ),
          if (_showGoldCoin)
            Center(
              child: TweenAnimationBuilder<double>(
                tween: Tween<double>(begin: .74, end: 1.12),
                duration: const Duration(milliseconds: 700),
                curve: Curves.easeInOut,
                builder: (context, scale, child) => Transform.scale(
                  scale: scale,
                  child: child,
                ),
                child: Container(
                  key: const Key('m10_gold_coin'),
                  width: 86,
                  height: 86,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: const Color(0xFFF4C94F),
                    border: Border.all(color: const Color(0xFFFFF0A6), width: 4),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0xCCFFD86A),
                        blurRadius: 34,
                        spreadRadius: 13,
                      ),
                    ],
                  ),
                  alignment: Alignment.center,
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.flash_on, color: Color(0xFF4A3508), size: 31),
                      Text(
                        'KAPTAN',
                        style: TextStyle(
                          color: Color(0xFF4A3508),
                          fontSize: 10,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          if (stage == SuroyEndgameCinematicStage.tributeVow)
            const Align(
              alignment: Alignment(0, .72),
              child: _Banner(
                key: Key('m10_story_caption'),
                text: 'WE CHOOSE THIS. ALL OF US.',
              ),
            ),
          if (stage == SuroyEndgameCinematicStage.tributeGather)
            const Align(
              alignment: Alignment(0, .72),
              child: _Banner(text: 'THEIR LIGHT RETURNS TO THE CORE'),
            ),
          if (stage == SuroyEndgameCinematicStage.tributeRelease)
            const Align(
              alignment: Alignment(0, .72),
              child: _Banner(text: 'THE TRIBUTE IS GIVEN WILLINGLY'),
            ),
          if (stage == SuroyEndgameCinematicStage.goldCoinFocus)
            const Align(
              alignment: Alignment(0, .72),
              child: _Banner(text: 'THE GOLD COIN ANSWERS'),
            ),
          if (stage == SuroyEndgameCinematicStage.legendaryAwakening)
            const Align(
              alignment: Alignment(0, .72),
              child: _Banner(text: 'SOMETHING ANCIENT MANIFESTS'),
            ),
          if (stage == SuroyEndgameCinematicStage.kaptanReveal)
            const Center(
              child: Text(
                'KAPTAN',
                key: Key('m10_kaptan_title'),
                style: TextStyle(fontFamily: 'Cinzel', 
                  color: Color(0xFFFFE58D),
                  fontSize: 44,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 5,
                  shadows: [
                    Shadow(color: Color(0xFFFFD75D), blurRadius: 24),
                    Shadow(color: Color(0xFFFFFFFF), blurRadius: 48),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _TributeLightPainter extends CustomPainter {
  _TributeLightPainter({
    required this.manifestations,
    required this.constraints,
    required this.strong,
  });

  final List<SuroyCourtManifestationProjection> manifestations;
  final BoxConstraints constraints;
  final bool strong;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final beam = Paint()
      ..color = strong ? const Color(0xDDFFE385) : const Color(0x99FFE385)
      ..strokeWidth = strong ? 7 : 3
      ..strokeCap = StrokeCap.round;
    final glow = Paint()
      ..color = strong ? const Color(0x66FFF1A8) : const Color(0x33FFF1A8)
      ..strokeWidth = strong ? 20 : 10
      ..strokeCap = StrokeCap.round;

    for (final manifestation in manifestations) {
      final globalHex = manifestation.globalHex;
      if (globalHex == null) continue;
      final start = _hexPoint(globalHex, constraints);
      canvas.drawLine(start, center, glow);
      canvas.drawLine(start, center, beam);
      canvas.drawCircle(start, strong ? 15 : 9, beam);
    }
    canvas.drawCircle(center, strong ? 34 : 20, glow);
  }

  @override
  bool shouldRepaint(covariant _TributeLightPainter oldDelegate) =>
      oldDelegate.strong != strong ||
      oldDelegate.manifestations != manifestations ||
      oldDelegate.constraints != constraints;
}

class _HolyRainCourtEffect extends StatelessWidget {
  const _HolyRainCourtEffect({required this.presentation});

  final SuroyHolyRainPresentation presentation;

  @override
  Widget build(BuildContext context) {
    final active =
        presentation.stage != SuroyHolyRainVisualStage.ready;

    return IgnorePointer(
      child: Stack(
        key: const Key('m12_holy_rain_effect'),
        fit: StackFit.expand,
        children: [
          AnimatedOpacity(
            duration: const Duration(milliseconds: 420),
            opacity: active ? presentation.rainIntensity : 0,
            child: const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: <double>[0, .32, .72, 1],
                  colors: <Color>[
                    Color(0x00FFF5C8),
                    Color(0x88E9F4FF),
                    Color(0x99DDEAFF),
                    Color(0x33FFFFFF),
                  ],
                ),
              ),
            ),
          ),
          if (presentation.showShroudBreak)
            Align(
              alignment: const Alignment(.58, -.28),
              child: TweenAnimationBuilder<double>(
                key: const Key('m12_shroud_break'),
                tween: Tween<double>(begin: .45, end: 1),
                duration: const Duration(milliseconds: 650),
                curve: Curves.easeOut,
                builder: (context, value, child) => Transform.scale(
                  scale: value,
                  child: Opacity(opacity: value, child: child),
                ),
                child: const Icon(
                  Icons.bolt,
                  size: 92,
                  color: Color(0xE6FFF4B0),
                ),
              ),
            ),
          if (presentation.showDefeatDissolve)
            Align(
              alignment: const Alignment(.70, -.22),
              child: TweenAnimationBuilder<double>(
                key: const Key('m12_leviathan_dissolve'),
                tween: Tween<double>(begin: 0, end: 1),
                duration: const Duration(milliseconds: 950),
                curve: Curves.easeInOut,
                builder: (context, value, child) => Opacity(
                  opacity: value,
                  child: Transform.scale(
                    scale: .8 + (.35 * value),
                    child: child,
                  ),
                ),
                child: const Icon(
                  Icons.auto_awesome,
                  size: 112,
                  color: Color(0xDDF6F1D3),
                ),
              ),
            ),
          if (active)
            Align(
              alignment: Alignment.bottomCenter,
              child: Padding(
                padding: const EdgeInsets.only(bottom: 14),
                child: _Banner(
                  key: const Key('m12_holy_rain_caption'),
                  text: presentation.caption,
                ),
              ),
            ),
        ],
      ),
    );
  }
}

class _LeviathanClimaxVisual extends StatelessWidget {
  const _LeviathanClimaxVisual({required this.state});

  final SuroyLeviathanState? state;

  @override
  Widget build(BuildContext context) {
    final phase = state?.phase ?? SuroyLeviathanPhase.engaged;
    final strikes = state?.holyRainStrikes ?? 0;
    final defeated = phase == SuroyLeviathanPhase.defeated;
    final exposed = phase == SuroyLeviathanPhase.exposed;

    return AnimatedOpacity(
      duration: const Duration(milliseconds: 700),
      opacity: defeated ? .34 : 1,
      child: AnimatedScale(
        duration: const Duration(milliseconds: 520),
        scale: exposed ? 1.08 : defeated ? .82 : 1,
        child: Container(
      key: const Key('m9_leviathan_placeholder'),
      width: 168,
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: SuroyUi.dialogueDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const Icon(
            Icons.storm,
            key: Key('m11_leviathan_visual'),
            color: Color(0xFFC1ADCE),
            size: 42,
          ),
          const SizedBox(height: 2),
          const Text(
            'LEVIATHAN',
            style: TextStyle(
              color: Color(0xFFF1E5C7),
              fontSize: 13,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            '${phase.name.toUpperCase()} • HOLY RAIN $strikes/2',
            key: const Key('m11_leviathan_status'),
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFC7B8D0),
              fontSize: 9,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 3),
          const Text(
            'ANCHOR HEX 20 • OVERSIZED SEA ENTITY',
            style: TextStyle(color: Color(0xFF968B9D), fontSize: 8),
          ),
        ],
          ),
        ),
      ),
    );
  }
}

class _LegendaryOverlay extends StatelessWidget {
  const _LegendaryOverlay({required this.cue});

  final LegendaryPresentationCue? cue;

  @override
  Widget build(BuildContext context) {
    final cueLabel = cue?.name ?? 'legendary';
    return IgnorePointer(
      child: Container(
        key: const Key('m9_legendary_overlay'),
        color: const Color(0x4DFFE184),
        alignment: Alignment.center,
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          decoration: SuroyUi.dialogueDecoration,
          child: Text(
            'KAPTAN — ${_prettyCue(cueLabel)}',
            key: const Key('m9_legendary_cue'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Cinzel', 
              color: Color(0xFFFFE79B),
              fontSize: 18,
              fontWeight: FontWeight.w900,
              letterSpacing: .8,
            ),
          ),
        ),
      ),
    );
  }

  static String _prettyCue(String value) {
    final buffer = StringBuffer();
    for (var i = 0; i < value.length; i++) {
      final char = value[i];
      if (i > 0 && char.toUpperCase() == char && char.toLowerCase() != char) {
        buffer.write(' ');
      }
      buffer.write(char.toUpperCase());
    }
    return buffer.toString();
  }
}

class _LegendaryPlaceholder extends StatelessWidget {
  const _LegendaryPlaceholder({
    required this.label,
    required this.icon,
    super.key,
  });

  final String label;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 118,
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 12),
      decoration: SuroyUi.dialogueDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            icon,
            color: const Color(0xFFFFE590),
            size: 38,
          ),
          const SizedBox(height: 5),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: Color(0xFFF1E5C7),
              fontSize: 12,
              fontWeight: FontWeight.w900,
            ),
          ),
          const SizedBox(height: 2),
          const Text(
            'PLACEHOLDER',
            style: TextStyle(color: Color(0xFFB7AAA0), fontSize: 8),
          ),
        ],
      ),
    );
  }
}

class _Banner extends StatelessWidget {
  const _Banner({required this.text, super.key});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
      decoration: SuroyUi.dialogueDecoration,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: const TextStyle(
          color: Color(0xFFFFE59B),
          fontSize: 11,
          fontWeight: FontWeight.w800,
          letterSpacing: .6,
        ),
      ),
    );
  }
}

class _EndgameControlPanel extends StatelessWidget {
  const _EndgameControlPanel({
    required this.projection,
    required this.phase,
    required this.primaryLabel,
    required this.primaryEnabled,
    required this.failureMessage,
    required this.cinematicRunning,
    required this.onPrimary,
    required this.onPlayCinematic,
    required this.onReset,
    required this.climaxGameplay,
    required this.onForceFailure,
    required this.aftermath,
    required this.campaign,
    required this.storyHud,
    required this.debugHud,
  });

  final SuroyEndgameCourtProjection projection;
  final SuroyEncounterPhase phase;
  final String primaryLabel;
  final bool primaryEnabled;
  final String? failureMessage;
  final bool cinematicRunning;
  final VoidCallback onPrimary;
  final Future<void> Function() onPlayCinematic;
  final VoidCallback onReset;
  final SuroyClimaxGameplayState? climaxGameplay;
  final VoidCallback onForceFailure;
  final SuroyAftermathPresentation aftermath;
  final SuroyCampaignState campaign;
  final SuroyStoryHudViewModel storyHud;
  final bool debugHud;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: SuroyUi.dialogueDecoration,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          _StoryHudCard(viewModel: storyHud),
          const SizedBox(height: 10),
          if (debugHud) ...[
            Container(
              key: const Key('m14_debug_panel'),
              padding: const EdgeInsets.all(10),
              decoration: SuroyUi.dialogueDecoration,
              child: Column(
                children: [
                  _StatusRow(label: 'COURT', value: projection.court.location),
                  _StatusRow(label: 'PHASE', value: phase.name),
                  _StatusRow(
                    label: 'TRIBUTE',
                    value: projection.tributeActionAvailable
                        ? 'ELIGIBLE'
                        : projection.tributeTransitionActive
                            ? 'TRANSITIONING'
                            : '—',
                  ),
                  _StatusRow(
                    label: 'INPUT',
                    value: projection.inputLocked ? 'LOCKED' : 'READY',
                  ),
                  if (projection.legendaryCue != null)
                    _StatusRow(
                      label: 'LEGENDARY CUE',
                      value: projection.legendaryCue!.name,
                    ),
                  if (projection.climaxReady)
                    const _StatusRow(label: 'CLIMAX', value: 'KAPTAN READY'),
                  if (cinematicRunning)
                    const _StatusRow(label: 'CINEMATIC', value: 'PLAYING'),
                  if (aftermath.stage != SuroyAftermathVisualStage.none)
                    _StatusRow(label: 'STORY', value: aftermath.stage.name),
                  if (campaign.epilogueReady)
                    const _StatusRow(label: 'EPILOGUE', value: 'READY'),
                  if (campaign.freeSuroyUnlocked)
                    const _StatusRow(label: 'FREE SUROY', value: 'UNLOCKED'),
                  if (climaxGameplay != null) ...[
                    _StatusRow(
                      label: 'LEVIATHAN',
                      value: climaxGameplay!.leviathan.phase.name,
                    ),
                    _StatusRow(
                      label: 'HOLY RAIN',
                      value: '${climaxGameplay!.leviathan.holyRainStrikes}/2',
                    ),
                  ],
                ],
              ),
            ),
            const SizedBox(height: 10),
          ],
          if (failureMessage != null) ...[
            const SizedBox(height: 8),
            Text(
              failureMessage!,
              style: const TextStyle(color: Color(0xFFFF8F87), fontSize: 11),
            ),
          ],
          const SizedBox(height: 12),
          if (phase == SuroyEncounterPhase.tributeAvailable) ...[
            FilledButton.icon(
              key: const Key('m10_play_cinematic'),
              onPressed: cinematicRunning ? null : () {
                unawaited(onPlayCinematic());
              },
              style: SuroyUi.primaryButton(context),
              icon: const Icon(Icons.movie_filter_outlined),
              label: const Text('BEGIN TRIBUTE SUMMON'),
            ),
            const SizedBox(height: 8),
          ],
          FilledButton(
            key: const Key('m9_primary_action'),
            onPressed: primaryEnabled ? onPrimary : null,
            style: SuroyUi.primaryButton(context),
            child: Text(primaryLabel),
          ),
          if (debugHud &&
              climaxGameplay != null &&
              !climaxGameplay!.finished) ...[
            const SizedBox(height: 8),
            OutlinedButton(
              key: const Key('m11_force_failure'),
              onPressed: onForceFailure,
              style: SuroyUi.secondaryButton(context),
              child: const Text('FORCE FAILURE'),
            ),
          ],
          const SizedBox(height: 8),
          if (debugHud) ...[
            OutlinedButton(
              key: const Key('m9_reset_action'),
              onPressed: onReset,
              style: SuroyUi.secondaryButton(context),
              child: const Text('RESET / REPLAY'),
            ),
            const SizedBox(height: 8),
            const Text(
              'Developer controls',
              style: TextStyle(
                color: MythicColors.muted,
                fontSize: 9,
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StoryHudCard extends StatelessWidget {
  const _StoryHudCard({required this.viewModel});

  final SuroyStoryHudViewModel viewModel;

  @override
  Widget build(BuildContext context) {
    return Container(
      key: const Key('m14_story_hud'),
      padding: const EdgeInsets.all(14),
      decoration: SuroyUi.dialogueDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            viewModel.eyebrow,
            style: const TextStyle(
              color: MythicColors.brassBright,
              fontSize: 9,
              fontWeight: FontWeight.w800,
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            viewModel.title,
            key: const Key('m14_story_title'),
            style: const TextStyle(
              color: MythicColors.brassBright,
              fontSize: 17,
              fontWeight: FontWeight.w900,
              height: 1.05,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            viewModel.body,
            style: const TextStyle(
              color: Color(0xFFD9DED8),
              fontSize: 11,
              height: 1.35,
            ),
          ),
          if (viewModel.showObjective) ...[
            const SizedBox(height: 10),
            Text(
              viewModel.objective,
              key: const Key('m14_story_objective'),
              style: const TextStyle(
                color: Color(0xFFB9CDBF),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          if (viewModel.showFreeSuroyUnlocked) ...[
            const SizedBox(height: 10),
            Container(
              key: const Key('m14_free_suroy_unlock'),
              padding:
                  const EdgeInsets.symmetric(horizontal: 10, vertical: 7),
              decoration: SuroyUi.dialogueDecoration,
              child: const Text(
                'FREE SUROY UNLOCKED',
                style: TextStyle(
                  color: Color(0xFFDDEFAE),
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                  letterSpacing: .7,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _StatusRow extends StatelessWidget {
  const _StatusRow({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          SizedBox(
            width: 94,
            child: Text(
              label,
              style: const TextStyle(
                color: Color(0xFF9CA8A6),
                fontSize: 9,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          Expanded(
            child: Text(
              value.toUpperCase(),
              style: const TextStyle(
                color: Color(0xFFEAD69C),
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

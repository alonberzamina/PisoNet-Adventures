import 'dart:math' as math;

import 'package:flutter/material.dart';
import '../../../../app/mythic_ui.dart';
import '../../presentation/suroy_ui.dart';
import '../../../../app/pisonet_ui_architecture.dart';

import '../../objectives/domain/suroy_objective_definition.dart';
import '../../pve/domain/suroy_player_being.dart';
import '../../pve/domain/suroy_player_party_runtime.dart';
import '../../pve/presentation/suroy_pve_enemy_marker.dart';
import '../../tray/data/suroy_tray_repository.dart';
import '../../tray/domain/suroy_tray_party_bridge.dart';
import '../../court/domain/suroy_court_entry_side.dart';
import '../domain/suroy_replay_court_runtime.dart';
import '../domain/suroy_replay_nanai_feedback.dart';
import '../domain/suroy_replay_outcome.dart';
import '../domain/suroy_replay_runtime.dart';
import '../domain/suroy_replay_score.dart';
import 'suroy_nanai_tactical_overlay.dart';
import 'suroy_replay_objective_presentation.dart';
import '../domain/suroy_replay_skill_runtime.dart';
import '../domain/suroy_replay_session.dart';

class SuroyReplayCourtScreen extends StatefulWidget {
  const SuroyReplayCourtScreen({
    super.key,
    required this.initialSession,
    this.initialParty,
    this.entrySideOverride,
    this.trayRepository = const SuroyTrayRepository(),
  });

  final SuroyReplaySession initialSession;

  /// Test/dev injection only. Production loads the real Suroy tray.
  final SuroyPlayerPartyState? initialParty;

  /// Internal authored/test override. This is never a player-facing Maya/Diego
  /// choice. Null keeps deterministic Replay entry-side resolution.
  final SuroyCourtEntrySide? entrySideOverride;

  final SuroyTrayRepository trayRepository;

  @override
  State<SuroyReplayCourtScreen> createState() => _SuroyReplayCourtScreenState();
}

class _SuroyReplayCourtScreenState extends State<SuroyReplayCourtScreen> {
  static const _runtime = SuroyReplayCourtRuntime();

  SuroyReplayCourtState? _court;
  SuroyNanaiFeedbackState _nanaiFeedbackState =
      const SuroyNanaiFeedbackState();
  SuroyNanaiTacticalFeedback? _nanaiFeedback;
  SuroyReplaySkillId? _targetingSkill;
  Set<int> _legalSkillTargetHexes = const <int>{};
  late SuroyCourtEntryPlacement _entryPlacement;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadParty();
  }

  Future<void> _loadParty() async {
    _entryPlacement = const SuroyReplayEntrySideRuntime().resolve(
      scenarioId: widget.initialSession.scenario.id,
      seed: widget.initialSession.seed,
      override: widget.entrySideOverride,
    );

    final injected = widget.initialParty;
    final party = injected ??
        const SuroyTrayPartyBridge().buildParty(
          tray: await widget.trayRepository.load(),
          startHex: _entryPlacement.startHex,
        );

    if (!mounted) return;
    setState(() {
      _court = _runtime.begin(
        session: widget.initialSession,
        party: party,
      );
      _loading = false;
    });
  }

  void _apply(SuroyReplayCourtState next) {
    setState(() => _court = next);
  }

  void _cancelSkillTargeting() {
    if (_targetingSkill == null) return;
    setState(() {
      _targetingSkill = null;
      _legalSkillTargetHexes = const <int>{};
    });
  }

  void _handleSkill(SuroyReplaySkillId skill) {
    final court = _court;
    if (court == null) return;

    if (_runtime.isTerrainHexTargetSkill(skill)) {
      final legal = _runtime.legalSkillTargetHexes(court, skill);
      setState(() {
        _targetingSkill = skill;
        _legalSkillTargetHexes = legal;
        _court = court.copyWith(
          message: legal.isEmpty
              ? 'No legal exact-hex target is available for ${skill.name.toUpperCase()}.'
              : 'Select one highlighted exact hex for ${skill.name.toUpperCase()}.',
        );
      });
      return;
    }

    setState(() {
      _targetingSkill = null;
      _legalSkillTargetHexes = const <int>{};
      _court = _runtime.useSkill(court, skill);
    });
  }

  void _tapCourtHex(SuroyReplayCourtState court, int hex) {
    final skill = _targetingSkill;
    if (skill == null) {
      _apply(_runtime.moveSelected(court, hex));
      return;
    }

    if (!_legalSkillTargetHexes.contains(hex)) {
      _apply(court.copyWith(message: 'That hex is not a legal skill target.'));
      return;
    }

    setState(() {
      _court = _runtime.useSkillAtHex(court, skill, hex);
      _targetingSkill = null;
      _legalSkillTargetHexes = const <int>{};
    });
  }

  SuroyReplayCourtState _advanceScenarioAfterGaba(
    SuroyReplayCourtState court,
  ) {
    final objective = court.session.scenario.objective;
    const replay = SuroyReplayRuntime();

    switch (objective.kind) {
      case SuroyObjectiveKind.holdGround:
        final holding = court.party.activeBeings.any(
          (being) => objective.holdHexes.contains(being.hex),
        );
        final result = replay.advanceObjectiveRound(
          session: court.session,
          playerHoldingRequiredHex: holding,
        );
        return court.copyWith(session: result.session, message: result.message);

      case SuroyObjectiveKind.survival:
        final result = replay.advanceObjectiveRound(session: court.session);
        return court.copyWith(session: result.session, message: result.message);

      case SuroyObjectiveKind.defense:
        final overrun = court.session.pveState.activeEnemies.any(
          (enemy) => objective.defenseHexes.contains(enemy.hex),
        );
        final result = replay.advanceObjectiveRound(
          session: court.session,
          defenseIntact: !overrun,
        );
        return court.copyWith(session: result.session, message: result.message);

      case SuroyObjectiveKind.escape:
        final result = replay.advanceObjectiveRound(session: court.session);
        return court.copyWith(session: result.session, message: result.message);

      case SuroyObjectiveKind.ritualDisruption:
      case SuroyObjectiveKind.searchRetrieval:
      case SuroyObjectiveKind.hunt:
      case SuroyObjectiveKind.extermination:
      case SuroyObjectiveKind.bossObjective:
        return court;
    }
  }

  void _runObjectiveAction() {
    final court = _court;
    if (court == null || court.session.completed || court.session.failed) {
      return;
    }

    final action =
        SuroyReplayObjectivePresentation.courtAction(court.session);
    switch (action) {
      case SuroyReplayCourtAction.search:
        _apply(_runtime.searchSelectedHex(court));
      case SuroyReplayCourtAction.extract:
        _apply(_runtime.extractSelectedCarrier(court));
      case SuroyReplayCourtAction.escape:
        final id = court.selectedBeingId;
        final being = id == null ? null : court.party.beings[id];
        if (being == null || !being.isActive) {
          _apply(court.copyWith(message: 'Select an active allied Being first.'));
          return;
        }
        final result = const SuroyReplayRuntime().reachEscape(
          session: court.session,
          hex: being.hex,
        );
        _apply(court.copyWith(session: result.session, message: result.message));
      case SuroyReplayCourtAction.disrupt:
        final id = court.selectedBeingId;
        final being = id == null ? null : court.party.beings[id];
        if (being == null || !being.isActive) {
          _apply(court.copyWith(message: 'Select an active allied Being first.'));
          return;
        }
        final result = const SuroyReplayRuntime().disruptRitual(
          session: court.session,
          hex: being.hex,
        );
        _apply(court.copyWith(session: result.session, message: result.message));
      case null:
        return;
    }
  }

  void _runGabaTurnWithNanai() {
    final court = _court;
    if (court == null) return;

    _targetingSkill = null;
    _legalSkillTargetHexes = const <int>{};
    final resolvedTurn = _runtime.runGabaTurn(court);
    var next = _advanceScenarioAfterGaba(resolvedTurn);

    final endedSession = const SuroyReplayOutcomeRuntime()
        .failIfPartyOverwhelmed(
      session: next.session,
      hasActiveAlliedBeing: next.party.activeBeings.isNotEmpty,
    );
    if (!identical(endedSession, next.session)) {
      next = next.copyWith(
        session: endedSession,
        message: 'The allied party was overwhelmed.',
      );
    }

    final resolved = const SuroyReplayNanaiFeedbackRuntime()
        .resolveAfterGabaTurn(
      court: next,
      state: _nanaiFeedbackState,
    );

    setState(() {
      _court = next;
      _nanaiFeedbackState = resolved.state;
      if (resolved.feedback != null) {
        _nanaiFeedback = resolved.feedback;
      }
    });
  }

  void _dismissNanai() {
    setState(() => _nanaiFeedback = null);
  }

  List<Offset> _centers(Size size) {
    const columns = 3;
    const rows = 10;
    final marginX = size.width * .12;
    final marginY = size.height * .055;
    final usableW = size.width - marginX * 2;
    final usableH = size.height - marginY * 2;
    final xStep = usableW / (columns - .45);
    final yStep = usableH / (rows - .15);

    final result = <Offset>[];
    for (var row = 0; row < rows; row++) {
      for (var col = 0; col < columns; col++) {
        final shifted = row.isOdd ? xStep * .44 : 0;
        result.add(
          Offset(
            marginX + col * xStep + shifted,
            marginY + row * yStep,
          ),
        );
      }
    }
    return result;
  }

  @override
  Widget build(BuildContext context) {
    final court = _court;
    if (_loading || court == null) {
      return const PisonetScreenScaffold(
        title: 'SUROY REPLAY', baybayin: '',
        body: Center(child: CircularProgressIndicator()),
      );
    }

    final score = const SuroyReplayScoreRuntime().calculate(court.session);
    final selectedBeing = court.selectedBeingId == null
        ? null
        : court.party.beings[court.selectedBeingId!];
    final selectedBeingHex =
        selectedBeing != null && selectedBeing.isActive
            ? selectedBeing.hex
            : null;
    final nakaugatActive = _runtime.selectedKapreNakaugatActive(court);

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (!didPop) Navigator.pop(context, court.session);
      },
      child: PisonetScreenScaffold(
        key: const Key('m60_replay_court'),
        title: court.session.scenario.title.toUpperCase(), baybayin: '',
        showBack: false,
        actions: [IconButton(
            key: const Key('m60_return_to_replay'),
            icon: const Icon(Icons.arrow_back),
            onPressed: () => Navigator.pop(context, court.session),
          )],
        body: court.party.activeBeings.isEmpty
            ? _NoReplayParty(
                onExit: () => Navigator.pop(context, court.session),
              )
            : LayoutBuilder(
                builder: (context, constraints) {
                  final size = Size(
                    constraints.maxWidth,
                    constraints.maxHeight,
                  );
                  final courtHeight = math.max(360.0, size.height - 172.0);
                  final courtSize = Size(size.width, courtHeight);
                  final centers = _centers(courtSize);
                  final radius =
                      (constraints.maxWidth / 9.2).clamp(24.0, 52.0);

                  return Column(
                    children: [
                      Expanded(
                        child: Stack(
                          key: const Key('m60_exact_hex_stack'),
                          fit: StackFit.expand,
                          children: [
                            Image.asset(
                              'assets/courts/approved_siquijor_map_v2.png',
                              key: const Key('m60_siquijor_replay_map'),
                              fit: BoxFit.cover,
                              errorBuilder: (context, error, stackTrace) =>
                                  const ColoredBox(color: Color(0xFF0B171B)),
                            ),
                            Positioned(
                              key: const Key('m65_entry_edge_indicator'),
                              left: 0,
                              right: 0,
                              top: _entryPlacement.entersFromTop ? 4 : null,
                              bottom:
                                  _entryPlacement.entersFromBottom ? 4 : null,
                              child: IgnorePointer(
                                child: Center(
                                  child: Container(
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                      vertical: 3,
                                    ),
                                    decoration: BoxDecoration(
                                      color: const Color(0x99081210),
                                      borderRadius: BorderRadius.circular(10),
                                      border: Border.all(
                                        color: const Color(0x998FE6B5),
                                      ),
                                    ),
                                    child: const Text(
                                      'ARRIVAL',
                                      style: TextStyle(
                                        color: Color(0xFFDFF6E8),
                                        fontSize: 9,
                                        fontWeight: FontWeight.w900,
                                        letterSpacing: .9,
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            for (var hex = 0; hex < 30; hex++)
                              Positioned(
                                left: centers[hex].dx - radius,
                                top: centers[hex].dy - radius,
                                width: radius * 2,
                                height: radius * 2,
                                child: GestureDetector(
                                  key: Key('m60_hex_$hex'),
                                  behavior: HitTestBehavior.translucent,
                                  onTap: () => _tapCourtHex(court, hex),
                                  child: CustomPaint(
                                    painter: _ReplayHexPainter(
                                      selected: court.party.activeBeings.any(
                                        (being) =>
                                            being.runtimeId ==
                                                court.selectedBeingId &&
                                            being.hex == hex,
                                      ),
                                      role: SuroyReplayObjectivePresentation
                                          .roleForHex(
                                        court.session,
                                        hex,
                                      ),
                                      skillTargetLegal:
                                          _legalSkillTargetHexes.contains(hex),
                                    ),
                                  ),
                                ),
                              ),
                            for (var hex = 0; hex < 30; hex++)
                              if (SuroyReplayObjectivePresentation.roleForHex(
                                    court.session,
                                    hex,
                                  ) !=
                                  SuroyReplayObjectiveHexRole.none)
                                Positioned(
                                  key: Key('m67_objective_marker_$hex'),
                                  left: centers[hex].dx - 24,
                                  top: centers[hex].dy - radius - 8,
                                  width: 48,
                                  child: IgnorePointer(
                                    child: _ObjectiveHexBadge(
                                      role:
                                          SuroyReplayObjectivePresentation
                                              .roleForHex(
                                        court.session,
                                        hex,
                                      ),
                                    ),
                                  ),
                                ),
                            for (final being in court.party.activeBeings)
                              Positioned(
                                left: centers[being.hex].dx - 18,
                                top: centers[being.hex].dy - 18,
                                child: GestureDetector(
                                  key: Key(
                                    'm60_ally_${being.runtimeId}',
                                  ),
                                  onTap: () => _targetingSkill != null
                                      ? _tapCourtHex(court, being.hex)
                                      : _apply(
                                          _runtime.selectBeing(
                                            court,
                                            being.runtimeId,
                                          ),
                                        ),
                                  child: _ReplayAllyMarker(
                                    being: being,
                                    selected: court.selectedBeingId ==
                                        being.runtimeId,
                                    carrier: court.session.carrierBeingId ==
                                        being.runtimeId,
                                  ),
                                ),
                              ),
                            for (final enemy
                                in court.session.pveState.activeEnemies)
                              Positioned(
                                left: centers[enemy.hex].dx - 18,
                                top: centers[enemy.hex].dy - 18,
                                child: GestureDetector(
                                  key: Key(
                                    'm60_enemy_${enemy.runtimeId}',
                                  ),
                                  onTap: () => _targetingSkill != null
                                      ? _tapCourtHex(court, enemy.hex)
                                      : _apply(
                                          _runtime.selectEnemy(
                                            court,
                                            enemy.runtimeId,
                                          ),
                                        ),
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      border: court.selectedEnemyId ==
                                              enemy.runtimeId
                                          ? Border.all(
                                              color: const Color(0xFFFFD36A),
                                              width: 2.5,
                                            )
                                          : null,
                                    ),
                                    child:
                                        SuroyPveEnemyMarker(enemy: enemy),
                                  ),
                                ),
                              ),
                            if (court.session.completed ||
                                court.session.failed)
                              Positioned(
                                key: const Key('m68_run_end_banner'),
                                left: 12,
                                right: 12,
                                top: 12,
                                child: IgnorePointer(
                                  child: Builder(
                                    builder: (context) {
                                      final outcome =
                                          const SuroyReplayOutcomeRuntime()
                                              .present(court.session);
                                      return Container(
                                        padding: const EdgeInsets.symmetric(
                                          horizontal: 12,
                                          vertical: 9,
                                        ),
                                        decoration: BoxDecoration(
                                          color: const Color(0xEE081114),
                                          borderRadius:
                                              BorderRadius.circular(12),
                                          border: Border.all(
                                            color: outcome.kind ==
                                                    SuroyReplayOutcomeKind
                                                        .victory
                                                ? const Color(0xFF8FE6B5)
                                                : const Color(0xFFE07A73),
                                            width: 1.5,
                                          ),
                                        ),
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          children: [
                                            Text(
                                              outcome.title,
                                              key: const Key(
                                                'm68_run_end_title',
                                              ),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: MythicColors.brassBright,
                                                fontSize: 13,
                                                fontWeight: FontWeight.w900,
                                                letterSpacing: .8,
                                              ),
                                            ),
                                            const SizedBox(height: 2),
                                            Text(
                                              outcome.body,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(
                                                color: Color(0xFFCAD6D8),
                                                fontSize: 10,
                                              ),
                                            ),
                                          ],
                                        ),
                                      );
                                    },
                                  ),
                                ),
                              ),
                            if (_nanaiFeedback != null)
                              Positioned(
                                right: 10,
                                bottom: 8,
                                child: SuroyNanaiTacticalOverlay(
                                  feedback: _nanaiFeedback!,
                                  onDismiss: _dismissNanai,
                                ),
                              ),
                          ],
                        ),
                      ),
                      _ReplayCourtControls(
                        court: court,
                        score: score.total,
                        selectedBeingHex: selectedBeingHex,
                        onAttack: () =>
                            _apply(_runtime.attackSelected(court)),
                        onSkill: _handleSkill,
                        targetingSkill: _targetingSkill,
                        onCancelTargeting: _cancelSkillTargeting,
                        nakaugatActive: nakaugatActive,
                        onObjectiveAction: _runObjectiveAction,
                        onGabaTurn: _runGabaTurnWithNanai,
                        onResults: court.session.completed ||
                                court.session.failed
                            ? () => Navigator.pop(context, court.session)
                            : null,
                      ),
                    ],
                  );
                },
              ),
      ),
    );
  }
}

class _NoReplayParty extends StatelessWidget {
  const _NoReplayParty({required this.onExit});

  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) => Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(
                'NO SUROY BEINGS IN TRAY',
                key: Key('m60_no_party'),
                style: TextStyle(
                  color: MythicColors.brassBright,
                  fontWeight: FontWeight.w900,
                ),
              ),
              const SizedBox(height: 10),
              const Text(
                'Replay uses your Suroy tray as a temporary party. Add at least one Being before starting.',
                textAlign: TextAlign.center,
                style: TextStyle(color: MythicColors.muted),
              ),
              const SizedBox(height: 16),
              OutlinedButton(
                style: SuroyUi.secondaryButton(context, compact: true),
                onPressed: onExit,
                child: const Text('RETURN'),
              ),
            ],
          ),
        ),
      );
}

class _ReplayCourtControls extends StatelessWidget {
  const _ReplayCourtControls({
    required this.court,
    required this.score,
    required this.selectedBeingHex,
    required this.onAttack,
    required this.onSkill,
    required this.targetingSkill,
    required this.onCancelTargeting,
    required this.nakaugatActive,
    required this.onObjectiveAction,
    required this.onGabaTurn,
    required this.onResults,
  });

  final SuroyReplayCourtState court;
  final int score;
  final int? selectedBeingHex;
  final VoidCallback onAttack;
  final ValueChanged<SuroyReplaySkillId> onSkill;
  final SuroyReplaySkillId? targetingSkill;
  final VoidCallback onCancelTargeting;
  final bool nakaugatActive;
  final VoidCallback onObjectiveAction;
  final VoidCallback onGabaTurn;
  final VoidCallback? onResults;

  @override
  Widget build(BuildContext context) => Container(
        key: const Key('m60_replay_hud'),
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        color: const Color(0xEE081114),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _HudChip(label: 'ROUND ${court.turn.round}'),
                  _HudChip(
                    label:
                        'GABA ${court.session.pveState.activeEnemies.length}',
                  ),
                  _HudChip(
                    label:
                        SuroyReplayObjectivePresentation.shortHud(court.session),
                  ),
                  _HudChip(label: 'SCORE $score'),
                ],
              ),
            ),
            const SizedBox(height: 6),
            Text(
              SuroyReplayObjectivePresentation.status(court.session),
              key: const Key('m66_court_objective_status'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: MythicColors.brassBright,
                fontSize: 10,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              SuroyReplayObjectivePresentation.tacticalHint(
                court.session,
                selectedBeingHex: selectedBeingHex,
              ),
              key: const Key('m67_objective_hint'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: Color(0xFF8FE6B5),
                fontSize: 10,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              court.message,
              key: const Key('m60_replay_feedback'),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: const TextStyle(
                color: MythicColors.muted,
                fontSize: 11,
              ),
            ),
            const SizedBox(height: 8),
            if (targetingSkill != null)
              Row(
                key: const Key('m71_skill_target_mode'),
                children: [
                  const Expanded(
                    child: Text(
                      'SELECT A HIGHLIGHTED EXACT HEX',
                      style: TextStyle(
                        color: Color(0xFFFFD36A),
                        fontSize: 10,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ),
                  TextButton(
                    style: SuroyUi.secondaryButton(context, compact: true),
                    key: const Key('m71_cancel_skill_target'),
                    onPressed: onCancelTargeting,
                    child: const Text('CANCEL TARGET'),
                  ),
                ],
              ),
            if (nakaugatActive)
              const Align(
                alignment: Alignment.centerLeft,
                child: Chip(
                  key: Key('m71_nakaugat_status'),
                  label: Text('NAKAUGAT +8 / NEW ROUND'),
                  backgroundColor: Color(0xFF173025),
                  side: BorderSide(color: Color(0xFF8FE6B5)),
                ),
              ),
            if (court.selectedBeingId != null &&
                court.party.beings[court.selectedBeingId!]?.isActive == true)
              SingleChildScrollView(
                key: const Key('m61_skill_controls'),
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    for (final skill in SuroyReplaySkillCatalog.forBeing(
                      court.party.beings[court.selectedBeingId!]!.kind,
                    )) ...[
                      OutlinedButton(
                        style: SuroyUi.secondaryButton(context, compact: true),
                        key: Key('m61_skill_${skill.id.name}'),
                        onPressed: court.turn.canAttack(
                          court.selectedBeingId!,
                        )
                            ? () => onSkill(skill.id)
                            : null,
                        child: Text(skill.label),
                      ),
                      const SizedBox(width: 8),
                    ],
                  ],
                ),
              ),
            if (court.selectedBeingId != null &&
                court.party.beings[court.selectedBeingId!]?.kind ==
                    SuroyPlayerBeingKind.sirena)
              const Padding(
                padding: EdgeInsets.only(bottom: 6),
                child: Text(
                  'SIRENA WATER TRAVEL activates automatically on connected Water hexes.',
                  key: Key('m61_water_travel_hint'),
                  style: TextStyle(
                    color: Color(0xFF8FCAD7),
                    fontSize: 10,
                  ),
                ),
              ),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  FilledButton(
                    style: SuroyUi.primaryButton(context, compact: true),
                    key: const Key('m60_attack'),
                    onPressed: onAttack,
                    child: const Text('ATTACK'),
                  ),
                  const SizedBox(width: 8),
                  if (SuroyReplayObjectivePresentation
                          .courtActionLabel(court.session) !=
                      null) ...[
                    OutlinedButton(
                      style: SuroyUi.secondaryButton(context, compact: true),
                      key: const Key('m66_objective_action'),
                      onPressed: SuroyReplayObjectivePresentation.actionReady(
                        court.session,
                        selectedBeingHex: selectedBeingHex,
                      )
                          ? onObjectiveAction
                          : null,
                      child: Text(
                        SuroyReplayObjectivePresentation
                            .courtActionLabel(court.session)!,
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                  OutlinedButton(
                    style: SuroyUi.secondaryButton(context, compact: true),
                    key: const Key('m60_gaba_turn'),
                    onPressed: onGabaTurn,
                    child: const Text('GABA TURN'),
                  ),
                  if (onResults != null) ...[
                    const SizedBox(width: 8),
                    FilledButton(
                      style: SuroyUi.primaryButton(context, compact: true),
                      key: const Key('m60_view_results'),
                      onPressed: onResults,
                      child: const Text('VIEW RESULTS'),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      );
}

class _HudChip extends StatelessWidget {
  const _HudChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(right: 6),
        child: Chip(
          label: Text(label),
          backgroundColor: const Color(0xFF111D20),
          side: const BorderSide(color: Color(0xFF8B6D34)),
          labelStyle: const TextStyle(
            color: MythicColors.brassBright,
            fontSize: 10,
            fontWeight: FontWeight.w800,
          ),
        ),
      );
}

class _ReplayAllyMarker extends StatelessWidget {
  const _ReplayAllyMarker({
    required this.being,
    required this.selected,
    required this.carrier,
  });

  final SuroyPlayerBeing being;
  final bool selected;
  final bool carrier;

  @override
  Widget build(BuildContext context) => Container(
        width: 36,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: const Color(0xDD152126),
          border: Border.all(
            color: carrier
                ? const Color(0xFFFFD36A)
                : selected
                    ? const Color(0xFF89D7E8)
                    : const Color(0xFF7A8D91),
            width: selected || carrier ? 2.5 : 1.2,
          ),
        ),
        child: Text(
          '${being.kind.name.substring(0, 1).toUpperCase()}\n${being.hp}',
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: Color(0xFFF4F7F8),
            fontSize: 8,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

class _ObjectiveHexBadge extends StatelessWidget {
  const _ObjectiveHexBadge({required this.role});

  final SuroyReplayObjectiveHexRole role;

  Color get _accent => switch (role) {
        SuroyReplayObjectiveHexRole.search => const Color(0xFF65D8CE),
        SuroyReplayObjectiveHexRole.hold => const Color(0xFF8FE6B5),
        SuroyReplayObjectiveHexRole.defend => const Color(0xFF78A8FF),
        SuroyReplayObjectiveHexRole.extraction => const Color(0xFFFFD36A),
        SuroyReplayObjectiveHexRole.escape => const Color(0xFFFFA45E),
        SuroyReplayObjectiveHexRole.ritual => const Color(0xFFCF86FF),
        SuroyReplayObjectiveHexRole.none => const Color(0x00000000),
      };

  @override
  Widget build(BuildContext context) {
    final label = SuroyReplayObjectivePresentation.roleLabel(role);
    if (label == null) return const SizedBox.shrink();

    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xD9081114),
        borderRadius: BorderRadius.circular(7),
        border: Border.all(color: _accent, width: 1.1),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x66000000),
            blurRadius: 5,
            offset: Offset(0, 2),
          ),
        ],
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 3, vertical: 2),
        child: Text(
          label,
          textAlign: TextAlign.center,
          maxLines: 1,
          overflow: TextOverflow.fade,
          style: TextStyle(
            color: _accent,
            fontSize: 7,
            fontWeight: FontWeight.w900,
            letterSpacing: .4,
          ),
        ),
      ),
    );
  }
}

class _ReplayHexPainter extends CustomPainter {
  const _ReplayHexPainter({
    required this.selected,
    required this.role,
    required this.skillTargetLegal,
  });

  final bool selected;
  final SuroyReplayObjectiveHexRole role;
  final bool skillTargetLegal;

  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.shortestSide * .44;
    final path = Path();

    for (var i = 0; i < 6; i++) {
      final angle = -math.pi / 2 + math.pi / 3 * i;
      final p = Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    path.close();

    final color = skillTargetLegal
        ? const Color(0xFFFFD36A)
        : switch (role) {
      SuroyReplayObjectiveHexRole.search => const Color(0xFF65D8CE),
      SuroyReplayObjectiveHexRole.hold => const Color(0xFF8FE6B5),
      SuroyReplayObjectiveHexRole.defend => const Color(0xFF78A8FF),
      SuroyReplayObjectiveHexRole.extraction => const Color(0xFFFFD36A),
      SuroyReplayObjectiveHexRole.escape => const Color(0xFFFFA45E),
      SuroyReplayObjectiveHexRole.ritual => const Color(0xFFCF86FF),
      SuroyReplayObjectiveHexRole.none => selected
          ? const Color(0xFF89D7E8)
          : const Color(0x5588A0A6),
    };

    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = skillTargetLegal
            ? 3.2
            : role != SuroyReplayObjectiveHexRole.none || selected
                ? 2.4
                : 1
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(covariant _ReplayHexPainter oldDelegate) =>
      oldDelegate.selected != selected ||
      oldDelegate.role != role ||
      oldDelegate.skillTargetLegal != skillTargetLegal;
}

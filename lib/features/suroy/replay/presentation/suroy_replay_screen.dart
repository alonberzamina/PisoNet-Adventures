import 'package:flutter/material.dart';
import '../../presentation/suroy_ui.dart';
import '../../../../app/mythic_ui.dart';
import '../../../../app/pisonet_ui_architecture.dart';

import '../../objectives/domain/suroy_objective_definition.dart';
import '../../pve/domain/suroy_encounter_difficulty.dart';
import '../domain/suroy_replay_outcome.dart';
import '../domain/suroy_replay_runtime.dart';
import '../domain/suroy_replay_scenario.dart';
import '../domain/suroy_replay_score.dart';
import '../domain/suroy_replay_session.dart';
import 'suroy_replay_court_screen.dart';
import 'suroy_replay_objective_presentation.dart';

class SuroyReplayScreen extends StatefulWidget {
  const SuroyReplayScreen({super.key});

  @override
  State<SuroyReplayScreen> createState() => _SuroyReplayScreenState();
}

class _SuroyReplayScreenState extends State<SuroyReplayScreen> {
  final TextEditingController _seedController =
      TextEditingController(text: '1');

  SuroyEncounterDifficulty _difficulty = SuroyEncounterDifficulty.normal;
  String _scenarioId = SuroyReplayScenarioCatalog.lostKeyId;
  SuroyReplaySession? _session;

  @override
  void dispose() {
    _seedController.dispose();
    super.dispose();
  }

  int get _resolvedSeed {
    final parsed = int.tryParse(_seedController.text.trim());
    if (parsed == null || parsed <= 0) return 1;
    return parsed;
  }

  void _beginRun() {
    final session = const SuroyReplayRuntime().beginById(
      scenarioId: _scenarioId,
      seed: _resolvedSeed,
      difficulty: _difficulty,
    );
    setState(() => _session = session);
  }

  void _retrySameRun() {
    final session = _session;
    if (session == null) return;
    setState(() {
      _session = const SuroyReplayRuntime().retry(session);
    });
  }

  void _newSeed() {
    final current = _resolvedSeed;
    _seedController.text = '${current + 1}';
    _beginRun();
  }

  Future<void> _enterCourt() async {
    final session = _session;
    if (session == null) return;
    final result = await Navigator.push<SuroyReplaySession>(
      context,
      MaterialPageRoute<SuroyReplaySession>(
        builder: (_) => SuroyReplayCourtScreen(initialSession: session),
      ),
    );
    if (!mounted || result == null) return;
    setState(() => _session = result);
  }

  @override
  Widget build(BuildContext context) {
    final session = _session;
    return PisonetScreenScaffold(
      key: const Key('m59_replay_screen'),
      title: 'SUROY REPLAY', baybayin: '',
      body: SafeArea(
        child: session == null
            ? _ReplaySetup(
                seedController: _seedController,
                scenarioId: _scenarioId,
                difficulty: _difficulty,
                onScenarioChanged: (value) {
                  if (value == null) return;
                  setState(() => _scenarioId = value);
                },
                onDifficultyChanged: (value) {
                  if (value == null) return;
                  setState(() => _difficulty = value);
                },
                onBegin: _beginRun,
              )
            : _ReplayRunSummary(
                session: session,
                onEnterCourt: _enterCourt,
                onRetry: _retrySameRun,
                onNewSeed: _newSeed,
                onExit: () => Navigator.maybePop(context),
              ),
      ),
    );
  }
}

class _ReplaySetup extends StatelessWidget {
  const _ReplaySetup({
    required this.seedController,
    required this.scenarioId,
    required this.difficulty,
    required this.onScenarioChanged,
    required this.onDifficultyChanged,
    required this.onBegin,
  });

  final TextEditingController seedController;
  final String scenarioId;
  final SuroyEncounterDifficulty difficulty;
  final ValueChanged<String?> onScenarioChanged;
  final ValueChanged<SuroyEncounterDifficulty?> onDifficultyChanged;
  final VoidCallback onBegin;

  @override
  Widget build(BuildContext context) {
    final presentation =
        SuroyReplayObjectivePresentation.forScenarioId(scenarioId);

    return SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 680),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                _ReplayHeader(
                  title: presentation.setupTitle,
                  subtitle: presentation.setupSubtitle,
                  body: presentation.setupBody,
                ),
                const SizedBox(height: 18),
                _ReplayPanel(
                  key: const Key('m59_replay_setup_panel'),
                  title: 'RUN SETUP',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const Text(
                        'ENCOUNTER',
                        style: _ReplayTextStyles.label,
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<String>(
                        key: const Key('m66_replay_scenario'),
                        initialValue: scenarioId,
                        isExpanded: true,
                        dropdownColor: MythicColors.surfaceRaised,
                        style: _ReplayTextStyles.value,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final id
                              in SuroyReplayScenarioCatalog.expandableScenarioIds)
                            DropdownMenuItem<String>(
                              value: id,
                              child: Text(
                                SuroyReplayScenarioCatalog.byId(id).title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        selectedItemBuilder: (context) => [
                          for (final id
                              in SuroyReplayScenarioCatalog.expandableScenarioIds)
                            Align(
                              alignment: Alignment.centerLeft,
                              child: Text(
                                SuroyReplayScenarioCatalog.byId(id).title,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                        ],
                        onChanged: onScenarioChanged,
                      ),
                      const SizedBox(height: 14),
                      const Text(
                        'DIFFICULTY',
                        style: _ReplayTextStyles.label,
                      ),
                      const SizedBox(height: 6),
                      DropdownButtonFormField<SuroyEncounterDifficulty>(
                        key: const Key('m59_replay_difficulty'),
                        initialValue: difficulty,
                        dropdownColor: MythicColors.surfaceRaised,
                        style: _ReplayTextStyles.value,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                        ),
                        items: [
                          for (final value in SuroyEncounterDifficulty.values)
                            DropdownMenuItem<SuroyEncounterDifficulty>(
                              value: value,
                              child: Text(value.name.toUpperCase()),
                            ),
                        ],
                        onChanged: onDifficultyChanged,
                      ),
                      const SizedBox(height: 14),
                      const Text('SEED', style: _ReplayTextStyles.label),
                      const SizedBox(height: 6),
                      TextField(
                        key: const Key('m59_replay_seed'),
                        controller: seedController,
                        keyboardType: TextInputType.number,
                        style: _ReplayTextStyles.value,
                        decoration: const InputDecoration(
                          border: OutlineInputBorder(),
                          helperText:
                              'Same seed + difficulty recreates the same run.',
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),
                PisonetOrnateButton(
                  key: const Key('m59_begin_replay'), onPressed: onBegin,
                  icon: Icons.play_arrow, primary: true, label: 'BEGIN REPLAY',
                ),
                const SizedBox(height: 12),
                const Text(
                  'Replay does not change Book 1 Story progress and does not consume Coins.',
                  key: Key('m59_story_isolation_notice'),
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: MythicColors.muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ),
      );
  }
}

class _ReplayRunSummary extends StatelessWidget {
  const _ReplayRunSummary({
    required this.session,
    required this.onEnterCourt,
    required this.onRetry,
    required this.onNewSeed,
    required this.onExit,
  });

  final SuroyReplaySession session;
  final VoidCallback onEnterCourt;
  final VoidCallback onRetry;
  final VoidCallback onNewSeed;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context) {
    final score = const SuroyReplayScoreRuntime().calculate(session);
    final activeEnemies = session.pveState.activeEnemies.length;
    final emittedWaves = session.pressureState.emittedWaveIds.length;
    final completed = session.completed;
    final failed = session.failed;
    final presentation =
        SuroyReplayObjectivePresentation.forScenarioId(session.scenario.id);
    final outcome = const SuroyReplayOutcomeRuntime().present(session);

    return SingleChildScrollView(
      padding: const EdgeInsets.all(20),
      child: Center(
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 760),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _ReplayHeader(
                title: completed || failed
                    ? outcome.title
                    : presentation.setupTitle,
                subtitle: presentation.setupSubtitle,
                body: completed || failed
                    ? outcome.body
                    : presentation.setupBody,
              ),
              const SizedBox(height: 16),
              Wrap(
                key: const Key('m59_replay_status_hud'),
                spacing: 8,
                runSpacing: 8,
                children: [
                  _ReplayChip(
                    label:
                        'DIFFICULTY ${session.difficulty.name.toUpperCase()}',
                  ),
                  _ReplayChip(label: 'SEED ${session.seed}'),
                  _ReplayChip(label: 'WAVES $emittedWaves'),
                  _ReplayChip(label: 'GABA $activeEnemies'),
                  _ReplayChip(label: 'SCORE ${score.total}'),
                  if (completed || failed)
                    _ReplayChip(
                      label: completed ? 'RESULT VICTORY' : 'RESULT FAILED',
                    ),
                ],
              ),
              const SizedBox(height: 16),
              _ReplayPanel(
                key: const Key('m59_replay_objective_hud'),
                title: 'OBJECTIVE',
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      presentation.courtObjectiveLabel,
                      key: const Key('m66_replay_objective_title'),
                      style: _ReplayTextStyles.value,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      SuroyReplayObjectivePresentation.status(session),
                      key: const Key('m66_replay_objective_status'),
                      style: _ReplayTextStyles.body,
                    ),
                    if (!completed && !failed) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Enter the exact-hex Replay Court to continue this active run.',
                        key: Key('m59_replay_court_handoff_status'),
                        style: _ReplayTextStyles.body,
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 16),
              if (completed || failed)
                _ReplayPanel(
                  key: const Key('m59_replay_results'),
                  title: 'RESULTS',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ScoreLine(
                        label: 'OBJECTIVE',
                        value: score.objectiveBonus,
                      ),
                      if (session.scenario.objective.kind ==
                          SuroyObjectiveKind.searchRetrieval)
                        _ScoreLine(label: 'KEY', value: score.keyBonus),
                      _ScoreLine(label: 'WAVES', value: score.waveBonus),
                      _ScoreLine(
                        label: 'ELIMINATIONS',
                        value: score.eliminationBonus,
                      ),
                      const Divider(),
                      _ScoreLine(label: 'TOTAL', value: score.total),
                    ],
                  ),
                ),
              if (completed || failed) ...[
                const SizedBox(height: 12),
                _ReplayPanel(
                  key: const Key('m68_nanai_result_feedback'),
                  title: 'NANAI',
                  child: Text(
                    outcome.nanaiLine,
                    key: const Key('m68_nanai_result_line'),
                    style: _ReplayTextStyles.body,
                  ),
                ),
              ],
              if (completed || failed) const SizedBox(height: 16),
              if (!completed && !failed) ...[
                PisonetOrnateButton(
                  key: const Key('m60_enter_replay_court'), onPressed: onEnterCourt,
                  icon: Icons.grid_view_outlined, primary: true, label: 'ENTER REPLAY COURT',
                ),
                const SizedBox(height: 8),
              ],
              PisonetOrnateButton(
                  key: const Key('m59_retry_same_run'), onPressed: onRetry,
                  icon: Icons.replay, primary: true, label: 'RETRY SAME RUN',
                ),
              const SizedBox(height: 8),
              PisonetOrnateButton(
                  key: const Key('m59_new_seed'), onPressed: onNewSeed,
                  icon: Icons.casino_outlined, label: 'NEW SEED',
                ),
              const SizedBox(height: 8),
              TextButton(
                style: SuroyUi.secondaryButton(context),
                key: const Key('m59_exit_replay'),
                onPressed: onExit,
                child: const Text('EXIT REPLAY'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ReplayHeader extends StatelessWidget {
  const _ReplayHeader({
    required this.title,
    required this.subtitle,
    required this.body,
  });

  final String title;
  final String subtitle;
  final String body;

  @override
  Widget build(BuildContext context) => _ReplayPanel(
        title: title,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(subtitle, style: _ReplayTextStyles.title),
            const SizedBox(height: 8),
            Text(body, style: _ReplayTextStyles.body),
          ],
        ),
      );
}

class _ReplayPanel extends StatelessWidget {
  const _ReplayPanel({
    super.key,
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) => OrnateFrame(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: _ReplayTextStyles.label),
            const SizedBox(height: 10),
            child,
          ],
        ),
      );
}

class _ReplayChip extends StatelessWidget {
  const _ReplayChip({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) => Chip(
        label: Text(label),
        backgroundColor: const Color(0xFF111D20),
        side: const BorderSide(color: Color(0xFF8B6D34)),
        labelStyle: _ReplayTextStyles.chip,
      );
}

class _ScoreLine extends StatelessWidget {
  const _ScoreLine({
    required this.label,
    required this.value,
  });

  final String label;
  final int value;

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Expanded(child: Text(label, style: _ReplayTextStyles.body)),
            Text('+$value', style: _ReplayTextStyles.value),
          ],
        ),
      );
}

abstract final class _ReplayTextStyles {
  static const title = TextStyle(fontFamily: 'Cinzel',
    color: MythicColors.brassBright,
    fontSize: 22,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.2,
  );

  static const label = TextStyle(fontFamily: 'Cinzel',
    color: MythicColors.brassBright,
    fontSize: 11,
    fontWeight: FontWeight.w900,
    letterSpacing: 1.1,
  );

  static const value = TextStyle(
    color: MythicColors.brassBright,
    fontWeight: FontWeight.w800,
  );

  static const body = TextStyle(
    color: MythicColors.ink,
    height: 1.35,
  );

  static const chip = TextStyle(
    color: MythicColors.brassBright,
    fontSize: 11,
    fontWeight: FontWeight.w700,
  );
}

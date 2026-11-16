import 'package:flutter/material.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../../app/mythic_ui.dart';

import '../data/suroy_persistence_repository.dart';
import '../data/suroy_chapter16_story_start_service.dart';
import 'suroy_chapter16_start_screen.dart';
import '../data/suroy_chapter20_completion_service.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_chapter20_ending_progress.dart';
import '../domain/suroy_chapter_route.dart';
import '../domain/suroy_encounter_state.dart';
import '../domain/suroy_post_battle_story.dart';
import '../domain/suroy_story_entry.dart';
import 'suroy_free_mode_entry.dart';
import 'suroy_journey_resume_screen.dart';
import 'suroy_endgame_court_screen.dart';
import 'suroy_chapter20_credits.dart';

Future<void> openSuroyStoryMode(
  BuildContext context, {
  SuroyPersistenceRepository repository = const SuroyPersistenceRepository(),
  Widget Function(BuildContext context, String destinationId)? journeyBuilder,
}) async {
  try {
    await const SuroyChapter16StoryStartService().recover();
  } on Object {
    if (context.mounted) {
      ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
        content: Text('Story progress could not be recovered. Please retry.')));
    }
    return;
  }
  final restore = await repository.loadForStartup();
  if (!context.mounted) return;
  if (restore.campaign == null && journeyBuilder != null) {
    // An empty slot starts only after the player presses START CHAPTER 16.
    await openSuroyChapter16Start(context, journeyBuilder: journeyBuilder);
    return;
  }

  final decision = const SuroyStoryEntryResolver().resolve(restore);

  switch (decision.kind) {
    case SuroyStoryEntryKind.endgame:
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SuroyEndgameCourtScreen(
            initialCheckpoint: decision.checkpoint,
            storyMode: true,
            persistenceRepository: repository,
          ),
        ),
      );
    case SuroyStoryEntryKind.chapter20:
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => _PersistedChapter20Screen(
            campaign: decision.campaign!,
            repository: repository,
          ),
        ),
      );
    case SuroyStoryEntryKind.epilogue:
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => _EpilogueReadyScreen(
            campaign: decision.campaign!,
          ),
        ),
      );
    case SuroyStoryEntryKind.recovery:
      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (_) => SuroyJourneyResumeScreen(
            campaign: decision.campaign,
            repository: repository,
            journeyBuilder: journeyBuilder,
            recoveryMessage:
                decision.message ?? 'Saved Suroy progress needs recovery.',
          ),
        ),
      );
    case SuroyStoryEntryKind.currentJourney:
      final campaign = decision.campaign;
      final builder = journeyBuilder;
      final route = const SuroyChapterRouteRegistry().resolve(campaign);

      if (!route.launchable || builder == null) {
        await Navigator.push(
          context,
          MaterialPageRoute<void>(
            builder: (_) => SuroyJourneyResumeScreen(
              campaign: campaign,
              repository: repository,
              journeyBuilder: journeyBuilder,
              recoveryMessage:
                  'No playable Story surface is registered for this chapter.',
            ),
          ),
        );
        return;
      }

      await Navigator.push(
        context,
        MaterialPageRoute<void>(
          builder: (context) => builder(context, route.destinationId),
        ),
      );
  }
}

/// Explicit start/restart preserves the prior Story owners in a restorable archive.
Future<void> openSuroyChapter16Start(BuildContext context, {
  required Widget Function(BuildContext, String) journeyBuilder,
}) => Navigator.push<void>(context, MaterialPageRoute<void>(
  builder: (_) => SuroyChapter16StartScreen(journeyBuilder: journeyBuilder)));

/// Continue from the reached live Court after its Chapter 19 victory commit.
/// Uses the same persisted Chapter 20 surface as Continue Story.
Future<void> openSuroyChapter20FromCourt(
  BuildContext context, {
  required SuroyCampaignState campaign,
  SuroyPersistenceRepository repository = const SuroyPersistenceRepository(),
  bool ephemeralQa = false,
}) => Navigator.of(context).pushReplacement<void, void>(
      MaterialPageRoute<void>(
        builder: (_) => _PersistedChapter20Screen(
          campaign: campaign, repository: repository,
          ephemeralQa: ephemeralQa,
        ),
      ),
    );

class _PersistedChapter20Screen extends StatefulWidget {
  const _PersistedChapter20Screen({
    required this.campaign,
    required this.repository,
    this.ephemeralQa = false,
  });

  final SuroyCampaignState campaign;
  final SuroyPersistenceRepository repository;
  final bool ephemeralQa;

  @override
  State<_PersistedChapter20Screen> createState() =>
      _PersistedChapter20ScreenState();
}

class _PersistedChapter20ScreenState extends State<_PersistedChapter20Screen> {
  late SuroyCampaignState _campaign;
  String? _failure;
  bool _saving = false;

  SuroyChapter20EndingProgress get _progress =>
      SuroyChapter20EndingProgress.read(_campaign);

  @override
  void initState() {
    super.initState();
    _campaign = widget.ephemeralQa
        ? widget.campaign.copyWith(
            currentChapterId: 'chapter_20',
            currentStoryNodeId: 'chapter_20_aftermath',
            storyFlags: <String>{
              ...widget.campaign.storyFlags,
              'chapter_20_ready',
              '${SuroyChapter20EndingProgress.prefix}'
                  '${SuroyChapter20EndingProgress.farewellCount}',
            },
            endgameResult: 'leviathan_defeated',
          )
        : widget.campaign;
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precacheNearPanels();
  }

  void _precacheNearPanels() {
    final current = _progress.creditPanel;
    for (final index in <int>[current, current + 1]) {
      if (index < SuroyChapter20CreditsCatalog.assets.length) {
        precacheImage(
          AssetImage(SuroyChapter20CreditsCatalog.assets[index]), context);
      }
    }
  }

  Future<void> _advanceCredits() async {
    if (_saving || !mounted) return;
    final progress = _progress;
    if (progress.creditsComplete) {
      await _completeAftermath();
      return;
    }
    setState(() { _saving = true; _failure = null; });
    try {
      if (!widget.ephemeralQa) {
        final stored = (await widget.repository.loadCampaign()).value;
        if (stored == null || stored.campaignId != _campaign.campaignId ||
            stored.currentChapterId != 'chapter_20' ||
            stored.endgameResult != _campaign.endgameResult ||
            SuroyChapter20EndingProgress.read(stored).step != progress.step) {
          throw StateError('The saved Chapter 20 scene changed.');
        }
      }
      final next = progress.advance(_campaign);
      if (!widget.ephemeralQa) await widget.repository.saveCampaign(next);
      if (!mounted) return;
      setState(() { _campaign = next; _saving = false; });
      _precacheNearPanels();
      if (SuroyChapter20EndingProgress.read(next).creditsComplete) {
        await _completeAftermath();
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _failure = 'The credits could not be saved. Tap to retry.';
      });
    }
  }

  Future<void> _completeAftermath() async {
    if (_saving || !_progress.creditsComplete) return;
    setState(() { _saving = true; _failure = null; });
    if (widget.ephemeralQa) {
      final preview = _campaign.copyWith(
        currentChapterId: 'epilogue', currentStoryNodeId: 'epilogue_ready');
      if (!mounted) return;
      await Navigator.pushReplacement(context, MaterialPageRoute<void>(
        builder: (_) => _EpilogueReadyScreen(campaign: preview)));
      return;
    }
    final resultId = _campaign.endgameResult;
    if (resultId == null) {
      setState(() { _saving = false; _failure = 'The saved victory result is missing.'; });
      return;
    }
    final encounter = SuroyEncounterState(
      encounterId: 'leviathan_endgame',
      courtId: 'court_endgame_prototype',
      locationId: 'leviathan_climax',
      phase: SuroyEncounterPhase.resolved,
      completed: true,
      result: resultId,
    );
    final outcome = const SuroyPostBattleStoryService().completeVictoryAftermath(
      definition: suroyEndgamePostBattleStoryDefinition,
      campaign: _campaign,
      encounter: encounter,
    );
    if (!outcome.succeeded) {
      setState(() { _saving = false; _failure = outcome.failures.first.message; });
      return;
    }
    try {
      await SuroyChapter20CompletionService(repository: widget.repository)
          .commit(expected: _campaign, completed: outcome.campaign);
    } on Object {
      if (!mounted) return;
      setState(() { _saving = false; _failure = 'Chapter 20 could not be saved.'; });
      return;
    }
    if (!mounted) return;
    await Navigator.pushReplacement(context, MaterialPageRoute<void>(
      builder: (_) => _EpilogueReadyScreen(campaign: outcome.campaign)));
  }

  @override
  Widget build(BuildContext context) => SuroyChapter20Credits(
    panel: _progress.creditPanel,
    saving: _saving,
    error: _failure,
    onContinue: _advanceCredits,
  );
}

class _EpilogueReadyScreen extends StatelessWidget {
  const _EpilogueReadyScreen({required this.campaign});

  final SuroyCampaignState campaign;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
    title: 'SUROY · BOOK 1', baybayin: '',
    body: MythicPageBody(maxWidth: 680, child: OrnateFrame(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.auto_awesome, color: MythicColors.brassBright, size: 56),
        const SizedBox(height: 16),
        const Text('THE END — BOOK 1', key: Key('m15_epilogue_ready'),
          textAlign: TextAlign.center,
          style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright,
            fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 10),
        Text(campaign.freeSuroyUnlocked
          ? 'Siquijor is at peace. Free Suroy is unlocked.'
          : 'QA preview complete. Story progress was not saved.',
          textAlign: TextAlign.center,
          style: const TextStyle(color: MythicColors.ink, height: 1.5)),
        const SizedBox(height: 20),
        if (campaign.freeSuroyUnlocked && campaign.campaignCompleted) ...[
          PisonetOrnateButton(key: const Key('m69_enter_free_suroy'), primary: true,
            onPressed: () => openFreeSuroy(context, campaign: campaign),
            icon: Icons.explore_outlined, label: 'ENTER FREE SUROY'),
          const SizedBox(height: 10),
        ] else ...[
          const Text('Complete Book 1 Story Mode to unlock Free Suroy.',
            key: Key('m69_free_suroy_locked'), textAlign: TextAlign.center,
            style: TextStyle(color: MythicColors.muted, height: 1.5)),
          const SizedBox(height: 10),
        ],
        PisonetOrnateButton(key: const Key('m69_return_to_suroy'),
          onPressed: () => Navigator.pop(context), label: 'RETURN TO SUROY'),
      ]),
    )),
  );
}

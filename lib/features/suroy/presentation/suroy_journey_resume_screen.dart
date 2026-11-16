import 'package:flutter/material.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../../app/mythic_ui.dart';

import '../data/suroy_persistence_repository.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_chapter_route.dart';
import '../domain/suroy_journey_resume.dart';

class SuroyJourneyResumeScreen extends StatefulWidget {
  const SuroyJourneyResumeScreen({
    super.key,
    required this.campaign,
    required this.repository,
    required this.journeyBuilder,
    this.recoveryMessage,
  });

  final SuroyCampaignState? campaign;
  final SuroyPersistenceRepository repository;
  final Widget Function(BuildContext context, String destinationId)?
      journeyBuilder;
  final String? recoveryMessage;

  @override
  State<SuroyJourneyResumeScreen> createState() =>
      _SuroyJourneyResumeScreenState();
}

class _SuroyJourneyResumeScreenState extends State<SuroyJourneyResumeScreen> {
  late SuroyCampaignState? _campaign;
  late String? _recoveryMessage;
  bool _repairing = false;
  String? _failure;

  @override
  void initState() {
    super.initState();
    _campaign = widget.campaign;
    _recoveryMessage = widget.recoveryMessage;
  }

  SuroyJourneyResumeSnapshot get _snapshot =>
      SuroyJourneyResumeSnapshot.fromCampaign(
        campaign: _campaign,
        recoveryMessage: _recoveryMessage,
      );

  SuroyChapterRoute get _route =>
      const SuroyChapterRouteRegistry().resolve(_campaign);

  Future<void> _continueJourney() async {
    final route = _route;
    final builder = widget.journeyBuilder;

    if (!route.launchable || builder == null) {
      setState(() {
        _failure =
            'No playable Story surface is registered for this chapter.';
      });
      return;
    }

    await Navigator.pushReplacement(
      context,
      MaterialPageRoute<void>(
        builder: (context) => builder(context, route.destinationId),
      ),
    );
  }

  Future<void> _repairCheckpoint() async {
    final campaign = _campaign;
    if (campaign == null || _repairing) return;

    setState(() {
      _repairing = true;
      _failure = null;
    });

    final repaired =
        SuroyJourneyResumeSnapshot.clearStaleCheckpoint(campaign);

    try {
      await widget.repository.saveCampaign(repaired);
      await widget.repository.clearEndgameCheckpoint();
    } on Object catch (_) {
      if (!mounted) return;
      setState(() {
        _repairing = false;
        _failure = 'Saved journey recovery could not be completed.';
      });
      return;
    }

    if (!mounted) return;
    setState(() {
      _campaign = repaired;
      _recoveryMessage = null;
      _repairing = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final snapshot = _snapshot;
    return PisonetScreenScaffold(
      title: 'CONTINUE JOURNEY', baybayin: '',
      body: MythicPageBody(maxWidth: 680, child: OrnateFrame(
        key: const Key('m16_journey_resume'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const Icon(Icons.explore_outlined, color: MythicColors.brassBright, size: 50),
          const SizedBox(height: 14),
          Text(snapshot.chapterLabel, key: const Key('m16_resume_chapter'),
            textAlign: TextAlign.center,
            style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright,
              fontSize: 22, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          Text(snapshot.storyNodeLabel, key: const Key('m16_resume_story_node'),
            textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.ink, height: 1.5)),
          const SizedBox(height: 14),
          Text('${snapshot.completedNodeCount} STORY NODES COMPLETED',
            textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted)),
          if (snapshot.kind == SuroyJourneyResumeKind.checkpointRecovery) ...[
            const SizedBox(height: 18),
            OrnateFrame(key: const Key('m16_recovery_notice'), child: Text(
              snapshot.recoveryMessage ?? 'The saved endgame checkpoint needs recovery.',
              style: const TextStyle(color: MythicColors.ink, height: 1.5))),
            const SizedBox(height: 12),
            PisonetOrnateButton(key: const Key('m16_recover_journey'),
              onPressed: _repairing ? null : _repairCheckpoint, icon: Icons.restore,
              label: _repairing ? 'RECOVERING...' : 'RECOVER SAVED JOURNEY'),
          ],
          if (_failure != null) ...[
            const SizedBox(height: 12),
            Text(_failure!, textAlign: TextAlign.center,
              style: const TextStyle(color: MythicColors.danger)),
          ],
          const SizedBox(height: 20),
          PisonetOrnateButton(key: const Key('m17_continue_destination'), primary: true,
            onPressed: snapshot.kind == SuroyJourneyResumeKind.checkpointRecovery || !_route.launchable
              ? null : _continueJourney,
            icon: Icons.play_arrow,
            label: _route.launchable ? 'CONTINUE' : 'JOURNEY UNAVAILABLE'),
          const SizedBox(height: 10),
          PisonetOrnateButton(key: const Key('m16_return_suroy_hub'),
            onPressed: () => Navigator.pop(context), icon: Icons.arrow_back,
            label: 'RETURN TO SUROY HUB'),
        ]),
      )),
    );
  }
}

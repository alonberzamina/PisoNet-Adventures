import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../data/suroy_chapter16_story_start_service.dart';
import '../data/suroy_persistence_repository.dart';

class SuroyChapter16StartScreen extends StatefulWidget {
  const SuroyChapter16StartScreen({super.key, required this.journeyBuilder});
  final Widget Function(BuildContext, String) journeyBuilder;
  @override
  State<SuroyChapter16StartScreen> createState() => _SuroyChapter16StartScreenState();
}

class _SuroyChapter16StartScreenState extends State<SuroyChapter16StartScreen> {
  static const _service = SuroyChapter16StoryStartService();
  bool _loading = true;
  bool _saving = false;
  bool _hasArchive = false;
  String? _chapter;
  String? _error;

  @override
  void initState() { super.initState(); _load(); }

  Future<void> _load() async {
    try {
      await _service.recover();
      final load = await const SuroyPersistenceRepository().loadCampaign();
      if (!load.succeeded) throw StateError('The current Story save needs recovery.');
      final hasArchive = await _service.hasArchive;
      if (!mounted) return;
      setState(() {
        _hasArchive = hasArchive;
        _chapter = load.value?.currentChapterId.replaceAll('_', ' ').toUpperCase();
        _loading = false;
        _error = null;
      });
    } on Object {
      if (!mounted) return;
      setState(() { _error = 'Story progress could not be read. Tap RETRY.'; });
    }
  }

  Future<void> _start({bool restore = false}) async {
    if (_saving || _loading) return;
    setState(() { _saving = true; _error = null; });
    try {
      if (restore) {
        await _service.restorePrevious();
        if (!mounted) return;
        Navigator.pop(context);
        return;
      }
      await _service.start();
      if (!mounted) return;
      await Navigator.pushReplacement(context, MaterialPageRoute<void>(
        builder: (context) => widget.journeyBuilder(context, 'siquijor')));
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Story progress could not be saved. Tap again to retry.';
      });
    }
  }

  Widget _storyArtwork({required bool wide}) => SizedBox(
    height: wide ? 420 : 210,
    child: Stack(fit: StackFit.expand, children: [
      Image.asset('assets/ui/mockup_graphics/play/suroy.jpg',
        fit: BoxFit.cover, alignment: Alignment.center,
        errorBuilder: (_, error, stackTrace) => const ColoredBox(
          color: MythicColors.surfaceRaised,
          child: Icon(Icons.auto_stories_outlined, size: 92,
            color: MythicColors.brassBright))),
      const DecoratedBox(decoration: BoxDecoration(
        gradient: LinearGradient(begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0x1005090B), Color(0xDD050A0D)]))),
      Positioned(left: 26, right: 26, bottom: 26,
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SUROY · STORY MODE', style: TextStyle(
            color: MythicColors.ink, fontSize: 12,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 8),
          Text('BOOK 1', style: TextStyle(fontFamily: 'Cinzel',
            color: MythicColors.brassBright, fontSize: wide ? 46 : 34,
            fontWeight: FontWeight.w700, letterSpacing: 2)),
          const SizedBox(height: 8),
          const SizedBox(width: 64, child: Divider(
            height: 1, color: MythicColors.brass, thickness: 2)),
        ])),
    ]),
  );

  Widget _storyActions() => Padding(
    padding: const EdgeInsets.all(26),
    child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min, children: [
        const Text('CHAPTERS 16–20', style: TextStyle(
          fontFamily: 'Cinzel', color: MythicColors.brassBright,
          fontSize: 24, fontWeight: FontWeight.w700)),
        const SizedBox(height: 14),
        const Text('Begin at Chapter 16 and follow the story to the end of Book 1. '
          'Continue will return you to your saved progress.',
          style: TextStyle(color: MythicColors.ink, fontSize: 15, height: 1.55)),
        if (_chapter != null) ...[
          const SizedBox(height: 20),
          Container(padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(color: MythicColors.surface,
              border: Border.all(color: MythicColors.border)),
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              Text('CURRENT SAVE · $_chapter', style: const TextStyle(
                color: MythicColors.brassBright, fontWeight: FontWeight.w700,
                fontSize: 12, letterSpacing: .7)),
              const SizedBox(height: 8),
              const Text('Starting again keeps a copy of your current Story. '
                'Restore Previous Story brings it back.',
                style: TextStyle(color: MythicColors.ink, height: 1.45)),
            ])),
        ],
        const SizedBox(height: 24),
        if (_loading && _error == null) ...[
          const Center(child: CircularProgressIndicator()),
          const SizedBox(height: 16),
        ],
        PisonetOrnateButton(key: const Key('ch16_start_story'),
          primary: true, icon: Icons.play_arrow_rounded,
          label: _saving ? 'SAVING…' : 'START CHAPTER 16',
          onPressed: _loading || _saving ? null : () => _start()),
        if (_hasArchive) ...[
          const SizedBox(height: 12),
          PisonetOrnateButton(key: const Key('ch16_restore_previous_story'),
            icon: Icons.history_rounded, label: 'RESTORE PREVIOUS STORY',
            onPressed: _loading || _saving ? null : () => _start(restore: true)),
        ],
        if (_error != null) ...[
          const SizedBox(height: 16),
          Text(_error!, style: const TextStyle(color: MythicColors.ink)),
          if (_loading) Padding(padding: const EdgeInsets.only(top: 12),
            child: PisonetOrnateButton(label: 'RETRY',
              icon: Icons.refresh, onPressed: _load)),
        ],
      ]),
  );

  @override
  Widget build(BuildContext context) => PopScope(canPop: !_saving,
    child: PisonetScreenScaffold(title: 'BOOK 1', baybayin: '',
      showBack: !_saving,
      body: MythicPageBody(maxWidth: 1120,
        child: LayoutBuilder(builder: (context, constraints) {
          final wide = constraints.maxWidth >= 760;
          return OrnateFrame(padding: EdgeInsets.zero,
            child: wide
              ? Row(children: [
                  Expanded(child: _storyArtwork(wide: true)),
                  Expanded(child: _storyActions()),
                ])
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [_storyArtwork(wide: false), _storyActions()]),
          );
        }),
      ),
    ));
}

import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';

import '../domain/suroy_tiyanak_defeat_progress.dart';

/// Suroy-only manual panel presentation, following the existing Kapre scene.
/// Campaign IO belongs to the caller; QA supplies an in-memory callback.
class SuroyTiyanakDefeatCinematic extends StatefulWidget {
  const SuroyTiyanakDefeatCinematic({
    super.key,
    required this.progress,
    required this.saveProgress,
  });

  final SuroyTiyanakDefeatProgress progress;
  final Future<void> Function(SuroyTiyanakDefeatProgress) saveProgress;

  static const assets = <String>[
    'assets/ui/mockup_graphics/suroy_k30_tiyanak_01_defeat.png',
    'assets/ui/mockup_graphics/suroy_k30_tiyanak_02_silence.png',
    'assets/ui/mockup_graphics/suroy_k30_tiyanak_03_aswang.png',
    'assets/ui/mockup_graphics/suroy_k30_tiyanak_04_displacement.png',
  ];

  @override
  State<SuroyTiyanakDefeatCinematic> createState() => _SuroyTiyanakDefeatCinematicState();
}

class _SuroyTiyanakDefeatCinematicState extends State<SuroyTiyanakDefeatCinematic> {
  late SuroyTiyanakDefeatProgress _progress;
  bool _saving = false;
  bool _blackout = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  Future<void> _advance() async {
    if (_saving || _blackout) return;
    setState(() { _saving = true; _error = null; });
    final next = _progress.advance();
    try {
      await widget.saveProgress(next);
      if (!mounted) return;
      setState(() { _progress = next; _saving = false; _blackout = next.complete; });
      if (next.complete) {
        final reducedMotion = MediaQuery.of(context).disableAnimations;
        await Future<void>.delayed(Duration(milliseconds: reducedMotion ? 1 : 850));
        if (mounted) Navigator.of(context).pop(true);
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'Progress could not be saved. Try Continue again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).height < 500;
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    final panel = _progress.complete ? 3 : _progress.panel;
    return PopScope(
      canPop: false,
      child: Material(
        key: const Key('k30_tiyanak_cinematic'),
        color: Colors.black,
        child: Stack(fit: StackFit.expand, children: <Widget>[
          // Contain keeps every approved figure visible in portrait and landscape.
          AnimatedSwitcher(
            duration: Duration(milliseconds: reducedMotion ? 0 : 420),
            child: Image.asset(
              SuroyTiyanakDefeatCinematic.assets[panel],
              key: ValueKey<String>('k30_panel_$panel'),
              fit: BoxFit.contain,
              filterQuality: FilterQuality.high,
              gaplessPlayback: true,
            ),
          ),
          IgnorePointer(
            child: AnimatedOpacity(
              key: const Key('k30_blackout'),
              opacity: _blackout ? 1 : 0,
              duration: Duration(milliseconds: reducedMotion ? 0 : 700),
              child: const ColoredBox(color: Colors.black),
            ),
          ),
          if (!_blackout) SafeArea(child: Stack(children: <Widget>[
            Positioned(
              top: 8, left: 12,
              child: IconButton.filledTonal(
                key: const Key('k30_scene_exit'),
                onPressed: _saving ? null : () => Navigator.of(context).pop(false),
                icon: const Icon(Icons.arrow_back),
                tooltip: 'Return to Court',
              ),
            ),
            Positioned(
              left: 18, bottom: compact ? 12 : 20,
              child: DecoratedBox(
                decoration: SuroyUi.dialogueDecoration,
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
                  child: Text('${panel + 1} / 4', key: const Key('k30_panel_counter'),
                    style: const TextStyle(color: MythicColors.brassBright, fontWeight: FontWeight.w900)),
                ),
              ),
            ),
            if (_error != null) Positioned(
              left: 16, right: 16, bottom: compact ? 62 : 78,
              child: Material(color: const Color(0xED141718), child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(_error!, key: const Key('k30_save_error'),
                  textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.ink)),
              )),
            ),
            Positioned(
              right: 18, bottom: compact ? 10 : 18,
              child: FilledButton.tonalIcon(
                style: SuroyUi.primaryButton(context),
                key: const Key('k30_scene_continue'),
                onPressed: _saving ? null : _advance,
                icon: const Icon(Icons.chevron_right),
                label: Text(_saving ? 'SAVING...' : 'CONTINUE'),
              ),
            ),
          ])),
        ]),
      ),
    );
  }
}

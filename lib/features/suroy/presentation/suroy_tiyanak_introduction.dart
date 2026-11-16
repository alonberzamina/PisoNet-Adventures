import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';

import '../domain/suroy_tiyanak_introduction_progress.dart';

/// Dialogue-only presentation. The Court supplies its existing portrait frame
/// and campaign save callback. No combat state or encounter logic is owned here.
class SuroyTiyanakIntroduction extends StatefulWidget {
  const SuroyTiyanakIntroduction({
    super.key,
    required this.progress,
    required this.backgroundAsset,
    required this.portraitBuilder,
    required this.saveProgress,
  });
  final SuroyTiyanakIntroductionProgress progress;
  final String backgroundAsset;
  final Widget Function(BuildContext, int) portraitBuilder;
  final Future<void> Function(SuroyTiyanakIntroductionProgress) saveProgress;

  static const portraits = <String>[
    'assets/ui/mockup_graphics/suroy_k32_nanai_closeup.png',
    'assets/ui/mockup_graphics/suroy_ch16_boy_scene1_closeup.png',
    'assets/ui/mockup_graphics/suroy_k32_aswang_closeup.png',
    'assets/ui/mockup_graphics/suroy_k32_tiyanak_gaba_closeup.png',
  ];
  static const speakers = <String>['Nanai', 'Boy', 'Aswang', 'Tiyanak'];
  static const dialogue = <String>[
    'The forest falls quiet. Then a small cry breaks the silence.',
    'A child... out here?',
    'Stay behind me. That is no ordinary child.',
    'A soft whimper turns into a sharp, piercing cry.',
  ];

  @override
  State<SuroyTiyanakIntroduction> createState() => _SuroyTiyanakIntroductionState();
}

class _SuroyTiyanakIntroductionState extends State<SuroyTiyanakIntroduction> {
  late SuroyTiyanakIntroductionProgress _progress;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    _progress = widget.progress;
  }

  Future<void> _advance() async {
    if (_saving) return;
    setState(() { _saving = true; _error = null; });
    final next = _progress.advance();
    try {
      await widget.saveProgress(next);
      if (!mounted) return;
      if (next.complete) {
        Navigator.of(context).pop();
      } else {
        setState(() { _progress = next; _saving = false; });
      }
    } on Object {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = 'The dialogue could not be saved. Try Continue again.';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final line = _progress.line.clamp(0, 3).toInt();
    final reducedMotion = MediaQuery.of(context).disableAnimations;
    return PopScope(
      canPop: false,
      child: Material(
        key: const Key('k32_tiyanak_introduction'),
        color: const Color(0xFF050809),
        child: Stack(fit: StackFit.expand, children: <Widget>[
          Image.asset(widget.backgroundAsset, fit: BoxFit.cover),
          const ColoredBox(color: Color(0xCC060809)),
          SafeArea(child: Padding(
            padding: const EdgeInsets.all(16),
            child: LayoutBuilder(builder: (context, constraints) {
              final landscape = constraints.maxWidth > constraints.maxHeight;
              final portrait = AnimatedSwitcher(
                duration: Duration(milliseconds: reducedMotion ? 0 : 250),
                child: SizedBox.expand(key: ValueKey<int>(line),
                  child: widget.portraitBuilder(context, line)),
              );
              final text = Column(crossAxisAlignment: CrossAxisAlignment.start, children: <Widget>[
                const Text('CHAPTER 16 · DAVAO', style: TextStyle(
                  color: MythicColors.brassBright, fontSize: 13, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                Expanded(child: SingleChildScrollView(child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(SuroyTiyanakIntroduction.speakers[line], key: const Key('k32_speaker'),
                      style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 24, fontWeight: FontWeight.w800)),
                    const SizedBox(height: 12),
                    Text(SuroyTiyanakIntroduction.dialogue[line], key: const Key('k32_dialogue'),
                      style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.ink, fontSize: 20, height: 1.4,
                        fontStyle: line == 3 ? FontStyle.italic : FontStyle.normal)),
                    if (_error != null) Padding(padding: const EdgeInsets.only(top: 12),
                      child: Text(_error!, key: const Key('k32_save_error'),
                        style: const TextStyle(color: Color(0xFFFFC6A5)))),
                  ],
                ))),
                const SizedBox(height: 8),
                Row(children: <Widget>[
                  Text('${line + 1} / 4', style: const TextStyle(color: MythicColors.brassBright)),
                  const Spacer(),
                  FilledButton.tonalIcon(
                    style: SuroyUi.primaryButton(context),
                    key: const Key('k32_intro_continue'),
                    onPressed: _saving ? null : _advance,
                    icon: const Icon(Icons.chevron_right),
                    label: Text(_saving ? 'SAVING...' : line == 3 ? 'BEGIN BATTLE' : 'CONTINUE'),
                  ),
                ]),
              ]);
              return Column(children: <Widget>[
                Align(alignment: Alignment.centerLeft, child: IconButton.filledTonal(
                  key: const Key('k32_intro_exit'),
                  onPressed: _saving ? null : () => Navigator.of(context).pop(),
                  tooltip: 'Return to Court', icon: const Icon(Icons.arrow_back))),
                const SizedBox(height: 8),
                Expanded(child: landscape
                  ? Row(children: <Widget>[
                      Expanded(flex: 3, child: text), const SizedBox(width: 20),
                      Expanded(flex: 2, child: portrait),
                    ])
                  : Column(children: <Widget>[
                      Expanded(flex: 5, child: portrait), const SizedBox(height: 14),
                      Expanded(flex: 4, child: text),
                    ])),
              ]);
            }),
          )),
        ]),
      ),
    );
  }
}

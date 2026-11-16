import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';

import '../domain/suroy_kaptan_victory_scene_progress.dart';
import '../pixel_parity/presentation/b1_forest_terrain_prototype_screen.dart'
    show SuroyPixelCourtOverlayGeometry;
import 'suroy_revealed_court_refusal_dialogue.dart';

/// Four illustrated narrative panels; Court dialogue then resumes in place.
class SuroyKaptanVictoryPanels extends StatelessWidget {
  const SuroyKaptanVictoryPanels({
    super.key,
    required this.panel,
    required this.saving,
    required this.onContinue,
    this.error,
  });

  final int panel;
  final bool saving;
  final VoidCallback onContinue;
  final String? error;

  static const panelAssets = <String>[
    'assets/courts/suroy_ch19_victory_01_lightning.png',
    'assets/courts/suroy_ch19_victory_02_storm_breaks.png',
    'assets/courts/suroy_ch19_victory_03_boy_waits.png',
    'assets/courts/suroy_ch19_victory_04_kaptan_boy.png',
  ];

  @override
  Widget build(BuildContext context) {
    final step = panel.clamp(0, SuroyKaptanVictorySceneProgress.panelCount - 1).toInt();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return PopScope(
      canPop: false,
      child: Material(
        key: const Key('ch19_kaptan_victory_cinematic'),
        color: Colors.black,
        child: Stack(fit: StackFit.expand, children: <Widget>[
          AnimatedSwitcher(
            duration: Duration(milliseconds: reduceMotion ? 0 : 500),
            child: Image.asset(panelAssets[step],
              key: ValueKey<int>(step), fit: BoxFit.contain),
          ),
          const Positioned(left: 16, top: 12,
            child: Text('CHAPTER 19 · THE STORM BREAKS',
              style: TextStyle(color: MythicColors.brassBright, fontSize: 13,
                fontWeight: FontWeight.bold))),
          Positioned(left: 18, right: 18, bottom: 14,
            child: DecoratedBox(decoration: SuroyUi.dialogueDecoration,
              child: Padding(padding: const EdgeInsets.all(12),
                child: Row(children: <Widget>[
                  Text('${step + 1} / 4', key: const Key('ch19_victory_panel_counter'),
                    style: const TextStyle(color: MythicColors.brassBright)),
                  const SizedBox(width: 16),
                  Expanded(child: Text(switch (step) {
                    1 => 'The storm finally broke.',
                    3 => 'KAPTAN: You stood with them.',
                    _ => '',
                  }, style: const TextStyle(color: MythicColors.ink))),
                  FilledButton(
                    style: SuroyUi.primaryButton(context),
                    key: const Key('ch19_victory_panel_continue'),
                    onPressed: saving ? null : onContinue,
                    child: const Text('CONTINUE')),
                ]))),
          ),
          if (error != null) Center(child: Text(error!,
            style: const TextStyle(color: Color(0xFFFFB9A6)))),
        ]),
      ),
    );
  }
}

/// Court dialogue follows the panels with Kaptan at his live battle hex.
class SuroyKaptanVictoryCourtDialogue extends StatelessWidget {
  const SuroyKaptanVictoryCourtDialogue({
    super.key,
    required this.geometry,
    required this.kaptanHex,
    required this.line,
    this.dialogueSpeakers = speakers,
    this.dialogueMessages = messages,
  });

  final SuroyPixelCourtOverlayGeometry geometry;
  final int kaptanHex;
  final int line;
  final List<String> dialogueSpeakers;
  final List<String> dialogueMessages;

  static const speakers = <String>['BOY', 'NANAI', 'KAPTAN'];
  static const messages = <String>[
    'I heard them.',
    'And they heard you.',
    'Remember that.',
  ];

  @override
  Widget build(BuildContext context) {
    final index = line.clamp(0, dialogueMessages.length - 1).toInt();
    final speaker = dialogueSpeakers[index];
    final anchor = kaptanHex >= 0 && kaptanHex < geometry.centers.length
        ? geometry.centers[kaptanHex] : Offset.zero;
    final card = ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 420),
      child: DecoratedBox(decoration: SuroyUi.dialogueDecoration,
              child: Padding(padding: const EdgeInsets.all(12),
                child: Row(mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    if (speaker != 'KAPTAN') ...<Widget>[
                      Image.asset(speaker == 'BOY'
                        ? SuroyRevealedCourtRefusalOverlay.boyPortraitAsset
                        : SuroyRevealedCourtRefusalOverlay.nanaiPortraitAsset,
                        width: 42, height: 52, fit: BoxFit.cover),
                      const SizedBox(width: 10),
                    ],
                    Flexible(child: Column(mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(speaker, style: const TextStyle(
                          color: MythicColors.brassBright, fontWeight: FontWeight.bold)),
                        Text(dialogueMessages[index], style: const TextStyle(
                          color: MythicColors.ink)),
                      ])),
                  ]))),
    );
    if (speaker != 'KAPTAN') {
      return Align(
        alignment: speaker == 'NANAI' ? Alignment.topCenter : Alignment.bottomCenter,
        child: Padding(
          padding: EdgeInsets.fromLTRB(16, speaker == 'NANAI' ? 54 : 0,
            16, speaker == 'NANAI' ? 0 : 84),
          child: card,
        ),
      );
    }
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth.clamp(0.0, 350.0).toDouble();
      final left = (anchor.dx - width / 2)
          .clamp(8.0, (constraints.maxWidth - width - 8).clamp(8.0, double.infinity))
          .toDouble();
      final top = (anchor.dy - 118)
          .clamp(48.0, (constraints.maxHeight - 104).clamp(48.0, double.infinity))
          .toDouble();
      return Stack(children: <Widget>[
        Positioned(left: left, top: top, width: width, child: card),
      ]);
    });
  }
}

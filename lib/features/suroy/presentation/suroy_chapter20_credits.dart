import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

/// Approved five-panel visual epilogue. All lettering stays outside the art.
abstract final class SuroyChapter20CreditsCatalog {
  static const assets = <String>[
    'assets/courts/suroy_ch20_credits_01_clear_sky.png',
    'assets/courts/suroy_ch20_credits_02_quiet_court.png',
    'assets/courts/suroy_ch20_credits_03_boy_alone.png',
    'assets/courts/suroy_ch20_credits_04_trio_reunion.png',
    'assets/courts/suroy_ch20_credits_05_together.png',
  ];
  static const titles = <String>[
    'THE STORM HAS PASSED',
    'THE COURT RESTS',
    'THE WAY HOME',
    'THEY ARE HERE',
    'TOGETHER',
  ];
}

class SuroyChapter20Credits extends StatelessWidget {
  const SuroyChapter20Credits({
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

  @override
  Widget build(BuildContext context) {
    final index = panel.clamp(0,
        SuroyChapter20CreditsCatalog.assets.length - 1).toInt();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return PopScope(
      canPop: !saving,
      child: Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: Stack(fit: StackFit.expand, children: <Widget>[
            AnimatedSwitcher(
              duration: Duration(milliseconds: reduceMotion ? 0 : 850),
              child: Image.asset(
                SuroyChapter20CreditsCatalog.assets[index],
                key: ValueKey<int>(index),
                fit: BoxFit.contain,
                gaplessPlayback: true,
              ),
            ),
            const Positioned(left: 16, right: 16, top: 12,
              child: OrnateFrame(padding: EdgeInsets.all(9),
                child: Text('CREDITS\nPISONET ADVENTURES · SUROY · BOOK 1',
                  style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright,
                    fontSize: 12, fontWeight: FontWeight.w700)))),
            Positioned(left: 16, right: 16, bottom: 12,
              child: OrnateFrame(padding: const EdgeInsets.all(12),
                child: Wrap(alignment: WrapAlignment.spaceBetween,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 12, runSpacing: 10, children: <Widget>[
                    Text('${index + 1} / 5',
                      style: const TextStyle(color: MythicColors.brassBright)),
                    Text(index == 4 ? 'TOGETHER · THANK YOU FOR PLAYING'
                        : SuroyChapter20CreditsCatalog.titles[index],
                      style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.ink,
                        fontWeight: FontWeight.w700)),
                    PisonetOrnateButton(key: const Key('ch20_credits_continue'), primary: true,
                      onPressed: saving ? null : onContinue,
                      label: index == 4 ? 'FINISH BOOK 1' : 'CONTINUE'),
                  ]))),
            if (error != null)
              Center(child: DecoratedBox(
                decoration: const BoxDecoration(color: Color(0xEE101519)),
                child: Padding(padding: const EdgeInsets.all(12),
                  child: Text(error!,
                    style: const TextStyle(color: Color(0xFFFFB9A6))))),
              ),
          ]),
        ),
      ),
    );
  }
}

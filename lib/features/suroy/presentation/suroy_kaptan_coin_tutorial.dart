import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

import '../domain/suroy_kaptan_coin_tutorial_progress.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_battle_chrome.dart';
import 'suroy_gold_kaptan_coin_art.dart';
import 'suroy_nanai_tutorial_alitaptap_guide.dart';

/// Guided tray surface. Each button advances exactly one durable cursor.
class SuroyKaptanCoinTutorial extends StatelessWidget {
  const SuroyKaptanCoinTutorial({
    super.key,
    required this.progress,
    required this.tray,
    required this.saving,
    required this.onAdvance,
    required this.onClose,
    this.error,
  });

  final SuroyKaptanCoinTutorialProgress progress;
  final SuroyTraySnapshot tray;
  final bool saving;
  final VoidCallback onAdvance;
  final VoidCallback onClose;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final step = progress.step;
    final title = switch (step) {
      0 => 'THE BATTLE TRAY',
      1 => 'GOLD KAPTAN COIN',
      2 => 'TRIBUTE SUMMON',
      3 => 'YOUR CHOICE',
      _ => 'TRIBUTE ARMED',
    };
    final instruction = switch (step) {
      0 => 'Nanai: Open the Battle Tray. The Coin we found is here.',
      1 => 'Nanai: Select the Gold Kaptan Coin.',
      2 => 'Nanai: Choose Tribute Summon. The three have offered to carry the call.',
      3 => 'The Boy makes the choice. Offering the Coin will arm Tribute.',
      _ => 'The Coin is offered. Kaptan has not yet appeared.',
    };
    final action = switch (step) {
      0 => 'OPEN BATTLE TRAY',
      1 => 'SELECT GOLD KAPTAN COIN',
      2 => 'TRIBUTE SUMMON',
      3 => 'SELECT THE THREE BEINGS',
      _ => '',
    };
    return ColoredBox(
      color: const Color(0xE8051014),
      child: SafeArea(
        child: SingleChildScrollView(child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: OrnateFrame(
              padding: EdgeInsets.zero,
              child: Padding(
                padding: const EdgeInsets.all(22),
                child: Column(mainAxisSize: MainAxisSize.min, children: <Widget>[
                  Text(title, style: const TextStyle(fontFamily: 'Cinzel', 
                    color: MythicColors.brassBright, fontSize: 20,
                    fontWeight: FontWeight.bold,
                  )),
                  const SizedBox(height: 14),
                  if (step > 0)
                    const SuroyGoldKaptanCoinArt(
                      surface: SuroyGoldKaptanCoinSurface.battleTray,
                    ),
                  if (step > 0)
                    SuroyBattleTrayStrip(
                      tray: tray,
                      selectedCoinKey: step >= 2
                          ? SuroyKaptanCoinTutorialProgress.coinKey : null,
                      onCoinTap: step == 1 && !saving
                          ? (key) {
                              if (key == SuroyKaptanCoinTutorialProgress.coinKey) {
                                onAdvance();
                              }
                            }
                          : null,
                    ),
                  const SizedBox(height: 12),
                  Text(instruction, textAlign: TextAlign.center,
                    style: const TextStyle(color: MythicColors.ink)),
                  const SizedBox(height: 18),
                  if (error != null) Text(error!, textAlign: TextAlign.center,
                    style: const TextStyle(color: Color(0xFFFFA8A8))),
                  if (!progress.armed && step != 1)
                    Stack(alignment: Alignment.center, children: <Widget>[
                      const SizedBox.square(dimension: 94,
                        child: IgnorePointer(child:
                          SuroyNanaiTutorialAlitaptapGuide(clearCenter: true))),
                      FilledButton(
                        style: SuroyUi.primaryButton(context),
                        key: Key('k1071_tutorial_step_$step'),
                        onPressed: saving ? null : onAdvance,
                        child: Text(saving ? 'SAVING…' : action),
                      ),
                    ]),
                  if (step == 1)
                    const SizedBox.square(dimension: 48,
                      child: IgnorePointer(child:
                        SuroyNanaiTutorialAlitaptapGuide())),
                  if (progress.armed)
                    TextButton(
                      style: SuroyUi.secondaryButton(context),
                      key: const Key('k1071_tutorial_done'),
                      onPressed: onClose,
                      child: const Text('RETURN TO COURT'),
                    ),
                ]),
              ),
            ),
          ),
        )),
      ),
    );
  }
}

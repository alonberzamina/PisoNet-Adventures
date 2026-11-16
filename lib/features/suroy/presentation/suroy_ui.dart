import 'package:flutter/material.dart';

import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

/// Suroy chrome follows the existing app palette and approved Story panel.
/// The compact variant is reserved for controls fitted into the live Court HUD.
abstract final class SuroyUi {
  static const panelWidth = 440.0;
  static const panelPadding = EdgeInsets.symmetric(horizontal: 24, vertical: 22);
  static const heading = TextStyle(
    fontFamily: 'Cinzel', color: MythicColors.brassBright,
    fontSize: 28, fontWeight: FontWeight.w700, letterSpacing: 2,
  );
  static const dialogueDecoration = BoxDecoration(
    gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
      colors: [Color(0xF212242C), Color(0xF8071116)]),
    border: Border.fromBorderSide(BorderSide(color: MythicColors.brass)),
    borderRadius: BorderRadius.all(Radius.circular(3)),
  );
  static const body = TextStyle(color: MythicColors.ink, height: 1.5);
  static const muted = TextStyle(color: MythicColors.muted, height: 1.4);

  static ButtonStyle primaryButton(BuildContext context, {bool compact = false}) =>
    (Theme.of(context).filledButtonTheme.style ?? FilledButton.styleFrom(
      backgroundColor: const Color(0xFF4B3A18), foregroundColor: MythicColors.ink,
      side: const BorderSide(color: MythicColors.brass),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
    )).merge(_metrics(compact));

  static ButtonStyle secondaryButton(BuildContext context, {bool compact = false}) =>
    (Theme.of(context).outlinedButtonTheme.style ?? OutlinedButton.styleFrom(
      backgroundColor: Colors.transparent, foregroundColor: MythicColors.brassBright,
      side: const BorderSide(color: MythicColors.border),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(3)),
    )).merge(_metrics(compact));

  // Inherit the app's normal/high-contrast colors and disabled/focus states.
  static ButtonStyle _metrics(bool compact) => FilledButton.styleFrom(
    minimumSize: Size(48, compact ? 28 : 48),
    padding: EdgeInsets.symmetric(horizontal: 12, vertical: compact ? 4 : 11),
    textStyle: TextStyle(fontSize: compact ? 12 : 14, height: 1.1,
      fontWeight: FontWeight.w800, letterSpacing: compact ? 0 : .8),
  );

}

/// Exact approved Story defeat structure, reused for all battle outcomes.
/// The caller owns the retained Court, input barrier, pause and save behavior.
class SuroyBattlePanel extends StatelessWidget {
  const SuroyBattlePanel({super.key, required this.title, required this.message,
    required this.actions, this.titleKey, this.status, this.error});

  final String title;
  final Key? titleKey;
  final String message;
  final String? status;
  final String? error;
  final List<Widget> actions;

  @override
  Widget build(BuildContext context) => Material(type: MaterialType.transparency,
    child: SafeArea(child: Center(child: SingleChildScrollView(
      padding: const EdgeInsets.all(24),
      child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: SuroyUi.panelWidth),
        child: OrnateFrame(singleTopRail: true, padding: SuroyUi.panelPadding,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min, children: [
            Text(title, key: titleKey, textAlign: TextAlign.center, style: SuroyUi.heading),
            const SizedBox(height: 16),
            Text(message, textAlign: TextAlign.center, style: SuroyUi.body),
            if (status != null) ...[
              const SizedBox(height: 12),
              Text(status!, textAlign: TextAlign.center, style: SuroyUi.muted),
            ],
            const SizedBox(height: 24),
            for (var i = 0; i < actions.length; i++) ...[
              if (i > 0) const SizedBox(height: 12),
              actions[i],
            ],
            if (error != null) ...[
              const SizedBox(height: 16),
              Text(error!, textAlign: TextAlign.center,
                style: const TextStyle(color: MythicColors.ink, height: 1.4)),
            ],
          ]),
        ),
      ),
    ))),
  );
}

import 'package:flutter/material.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../../app/mythic_ui.dart';

class SuroyMarkerEncounterScreen extends StatelessWidget {
  const SuroyMarkerEncounterScreen({
    super.key,
    required this.encounterId,
    required this.title,
  });

  final String encounterId;
  final String title;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
    title: 'SUROY ENCOUNTER', baybayin: '',
    body: MythicPageBody(maxWidth: 620, child: OrnateFrame(
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Icon(Icons.shield_moon_outlined, color: MythicColors.brassBright, size: 54),
        const SizedBox(height: 14),
        Text(title, key: const Key('m21_encounter_title'), textAlign: TextAlign.center,
          style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright,
            fontSize: 22, fontWeight: FontWeight.w700)),
        const SizedBox(height: 18),
        const Text('Explore the Court and stand against the GABA.',
          textAlign: TextAlign.center,
          style: TextStyle(color: MythicColors.ink, height: 1.5)),
        const SizedBox(height: 20),
        PisonetOrnateButton(key: const Key('m21_complete_encounter'), primary: true,
          onPressed: () => Navigator.pop(context, true), label: 'COMPLETE ENCOUNTER'),
      ]),
    )),
  );
}

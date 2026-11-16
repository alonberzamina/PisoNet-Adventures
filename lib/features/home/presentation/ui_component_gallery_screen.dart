import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

class UiComponentGalleryScreen extends StatefulWidget {
  const UiComponentGalleryScreen({super.key});
  @override
  State<UiComponentGalleryScreen> createState() => _UiComponentGalleryScreenState();
}

class _UiComponentGalleryScreenState extends State<UiComponentGalleryScreen> {
  double slider = .72;
  bool toggle = true;
  int section = 0;
  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'UI WORKSHOP',
        baybayin: 'ᜇᜒᜐᜒᜈ᜔ᜌᜓ',
        body: PisonetResponsiveBuilder(builder: (context, spec) => SingleChildScrollView(
          padding: EdgeInsets.all(spec.pagePadding),
          child: Center(child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1120), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [Expanded(child: Text(spec.layout.name.toUpperCase(), style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20))), StatusBadge(label: '${spec.size.width.round()} × ${spec.size.height.round()}', icon: Icons.aspect_ratio)]),
            SizedBox(height: spec.gap),
            LayoutBuilder(builder: (context, c) {
              final rail = MythicSectionRail(items: const [(Icons.volume_up_outlined, 'AUDIO'), (Icons.sports_esports, 'GAMEPLAY'), (Icons.accessibility_new, 'ACCESSIBILITY')], selectedIndex: section, onSelected: (value) => setState(() => section = value));
              final controls = OrnateFrame(child: Column(children: [MythicSlider(label: 'MUSIC', icon: Icons.music_note, value: slider, onChanged: (value) => setState(() => slider = value)), MythicToggle(label: 'HAPTIC FEEDBACK', subtitle: 'Mechanical UI confirmation', value: toggle, onChanged: (value) => setState(() => toggle = value)), const SizedBox(height: 10), const Wrap(spacing: 8, runSpacing: 8, children: [StatusBadge(label: 'READY', icon: Icons.check_circle_outline), StatusBadge(label: 'WARNING', color: MythicColors.warning, icon: Icons.warning_amber), StatusBadge(label: 'OFFLINE', color: MythicColors.danger, icon: Icons.cloud_off)]), const SizedBox(height: 16), const Wrap(spacing: 10, runSpacing: 10, children: [PisonetOrnateButton(label: 'PRIMARY ACTION', icon: Icons.play_arrow, primary: true, onPressed: _noop), PisonetOrnateButton(label: 'SECONDARY', onPressed: _noop), PisonetOrnateButton(label: 'REMOVE', destructive: true, onPressed: _noop)])]));
              return c.maxWidth >= 760 ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 255, child: rail), const SizedBox(width: 14), Expanded(child: controls)]) : Column(children: [controls, const SizedBox(height: 14), rail]);
            }),
            SizedBox(height: spec.gap),
            GridView.count(crossAxisCount: spec.preferredColumns, childAspectRatio: 1.25, mainAxisSpacing: spec.gap, crossAxisSpacing: spec.gap, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(), children: const [
              OrnateCard(child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.person_outline, color: MythicColors.brassBright, size: 36), SizedBox(height: 8), Text('ORNATE CARD', style: TextStyle(fontFamily: 'Cinzel'))])),
              OrnateCard(selected: true, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.star, color: MythicColors.brassBright, size: 36), SizedBox(height: 8), Text('SELECTED', style: TextStyle(fontFamily: 'Cinzel'))])),
              OrnateCard(enabled: false, child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [Icon(Icons.lock_outline, size: 36), SizedBox(height: 8), Text('DISABLED', style: TextStyle(fontFamily: 'Cinzel'))])),
              Row(mainAxisAlignment: MainAxisAlignment.spaceEvenly, children: [PlayerMedallion(initials: 'MP', size: 88), Expanded(child: RankCrest(rank: 'UNRANKED'))]),
            ]),
            SizedBox(height: spec.gap),
            const MythicEmptyState(title: 'NO RESULTS', message: 'Try another name or filter.'),
            SizedBox(height: spec.gap),
            const MythicConfirmationPanel(title: 'ABANDON DULA?', message: 'This is a component preview. No match will be affected.', confirmLabel: 'ABANDON', destructive: true, onConfirm: _noop, onCancel: _noop),
            SizedBox(height: spec.gap),
            const SizedBox(height: 110, child: MythicLoadingState()),
          ]))),
        )),
      );
  static void _noop() {}
}

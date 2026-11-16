import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../domain/suroy_free_battle.dart';
import '../pve/domain/suroy_encounter_difficulty.dart';
import 'suroy_adventure_hex_map_screen.dart';

/// Player-facing Free Suroy selection. No QA route or legacy replay engine.
class SuroyFreeBattleScreen extends StatefulWidget {
  const SuroyFreeBattleScreen({super.key});
  @override
  State<SuroyFreeBattleScreen> createState() => _SuroyFreeBattleScreenState();
}

class _SuroyFreeBattleScreenState extends State<SuroyFreeBattleScreen> {
  SuroyEncounterDifficulty _difficulty = SuroyEncounterDifficulty.normal;
  bool _opening = false;

  Future<void> _start(SuroyFreeBattle battle) async {
    if (_opening) return;
    setState(() => _opening = true);
    final seed = DateTime.now().microsecondsSinceEpoch & 0x7fffffff;
    try {
      await Navigator.push<void>(context, MaterialPageRoute<void>(
        builder: (_) => SuroyAdventureHexMapScreen(
          mapId: battle.mapId, storyFacing: true, freeBattle: battle,
          encounterDifficulty: _difficulty, objectiveSeed: seed,
          bossSpawnRandom: math.Random(seed))));
    } finally {
      if (mounted) setState(() => _opening = false);
    }
  }

  Widget _difficultyControl() => OrnateFrame(
    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
    child: DropdownButtonFormField<SuroyEncounterDifficulty>(
      key: const Key('free_battle_difficulty'), initialValue: _difficulty,
      isExpanded: true, isDense: true,
      dropdownColor: MythicColors.surfaceRaised,
      style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.ink,
        fontSize: 14, fontWeight: FontWeight.w700),
      decoration: const InputDecoration(labelText: 'DIFFICULTY', isDense: true,
        border: InputBorder.none, contentPadding: EdgeInsets.zero),
      items: [for (final difficulty in SuroyEncounterDifficulty.values)
        DropdownMenuItem(value: difficulty,
          child: Text(difficulty.name.toUpperCase()))],
      onChanged: _opening ? null : (value) {
        if (value != null) setState(() => _difficulty = value);
      },
    ),
  );

  Widget _encounterCard(SuroyFreeBattle battle, {required bool horizontal}) {
    final details = Column(mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.start, children: [
      Text(battle.title, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 20,
        color: MythicColors.brassBright, fontWeight: FontWeight.w700)),
      const SizedBox(height: 4),
      Text('Boss: ${battle.bossName}',
        style: const TextStyle(color: MythicColors.ink, fontSize: 13, height: 1.4)),
    ]);
    final start = PisonetOrnateButton(key: Key('free_battle_start_${battle.name}'),
      label: horizontal ? 'PLAY' : 'BEGIN ENCOUNTER', primary: true,
      icon: Icons.play_arrow,
      onPressed: _opening ? null : () => _start(battle));
    return OrnateFrame(key: Key('free_battle_card_${battle.name}'),
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
      child: horizontal
        ? Row(children: [Expanded(child: details), const SizedBox(width: 12), start])
        : Column(mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            details, const SizedBox(height: 12), start,
          ]),
    );
  }

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
    title: 'FREE SUROY', baybayin: '',
    body: LayoutBuilder(builder: (context, viewport) {
      final pagePadding = viewport.maxWidth < 600 ? 12.0 : 20.0;
      return Align(alignment: Alignment.topCenter,
        child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 1100),
          child: SingleChildScrollView(
            padding: EdgeInsets.all(pagePadding),
            child: LayoutBuilder(builder: (context, content) {
              final width = content.maxWidth;
              final textScale = (MediaQuery.textScalerOf(context).scale(14) / 14)
                  .clamp(1.0, 1.8).toDouble();
              final minCardWidth = 280 * textScale;
              const gap = 12.0;
              final columns = width >= minCardWidth * 3 + gap * 2 ? 3
                  : width >= minCardWidth * 2 + gap ? 2 : 1;
              final cardWidth = (width - gap * (columns - 1)) / columns;
              final sideDifficulty = width >= 720 * textScale;
              const introduction = Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text('HOLD THE GROUND', style: TextStyle(fontFamily: 'Cinzel',
                  color: MythicColors.brassBright, fontSize: 22,
                  fontWeight: FontWeight.w700)),
                SizedBox(height: 6),
                Text('Survive the GABA waves, then defeat the boss.',
                  style: TextStyle(color: MythicColors.ink, fontSize: 14, height: 1.4)),
              ]);
              return Column(mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                if (sideDifficulty)
                  Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Expanded(child: introduction),
                    const SizedBox(width: 20),
                    SizedBox(width: 220 * textScale, child: _difficultyControl()),
                  ])
                else ...[
                  introduction, const SizedBox(height: 10), _difficultyControl(),
                ],
                const SizedBox(height: 12),
                Wrap(spacing: gap, runSpacing: gap, children: [
                  for (final battle in SuroyFreeBattle.values)
                    SizedBox(width: cardWidth, child: _encounterCard(battle,
                      horizontal: columns == 1 && cardWidth >= 280 * textScale)),
                ]),
                const SizedBox(height: 12),
                const Text('Pause to resume. Retry starts fresh. Leaving ends the run. '
                  'Story progress and Coins stay unchanged.',
                  style: TextStyle(color: MythicColors.muted, fontSize: 12, height: 1.4)),
              ]);
            }),
          ),
        ),
      );
    }),
  );
}

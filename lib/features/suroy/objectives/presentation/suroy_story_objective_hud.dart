import 'package:flutter/material.dart';
import '../../../../app/mythic_ui.dart';
import '../../presentation/suroy_ui.dart';

import '../domain/suroy_objective_definition.dart';
import '../domain/suroy_objective_engine.dart';

class SuroyStoryObjectiveHud extends StatelessWidget {
  const SuroyStoryObjectiveHud({
    super.key,
    required this.definition,
    required this.state,
    required this.currentHex,
    required this.onInteract,
    required this.onHoldPosition,
    required this.onRetry,
  });

  final SuroyObjectiveDefinition definition;
  final SuroyObjectiveState state;
  final int currentHex;
  final VoidCallback onInteract;
  final VoidCallback onHoldPosition;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    final complete = state.status == SuroyObjectiveStatus.completed;
    final failed = state.status == SuroyObjectiveStatus.failed;

    return Material(
      key: const Key('m29_objective_hud'),
      color: const Color(0xE80A1215),
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: SuroyUi.dialogueDecoration,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                const Icon(
                  Icons.flag_outlined,
                  color: Color(0xFFFFD86B),
                  size: 18,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    definition.title.toUpperCase(),
                    key: const Key('m29_objective_title'),
                    style: const TextStyle(
                      color: MythicColors.brassBright,
                      fontWeight: FontWeight.w900,
                      fontSize: 11,
                    ),
                  ),
                ),
                Text(
                  complete
                      ? 'COMPLETE'
                      : failed
                          ? 'FAILED'
                          : _progressLabel(),
                  key: const Key('m29_objective_progress'),
                  style: TextStyle(
                    color: complete
                        ? const Color(0xFF91D7A1)
                        : failed
                            ? const Color(0xFFFF9C8F)
                            : const Color(0xFFD9DED8),
                    fontWeight: FontWeight.w800,
                    fontSize: 9,
                  ),
                ),
              ],
            ),
            if (!complete && !failed) ...[
              const SizedBox(height: 8),
              if (definition.kind == SuroyObjectiveKind.searchRetrieval)
                FilledButton.tonal(
                  style: SuroyUi.primaryButton(context, compact: true),
                  key: const Key('m29_search_here'),
                  onPressed: onInteract,
                  child: Text(
                    definition.extractionHex == currentHex &&
                            state.foundItems.isNotEmpty
                        ? 'EXTRACT ITEM'
                        : 'SEARCH HERE',
                  ),
                ),
              if (definition.kind == SuroyObjectiveKind.holdGround)
                FilledButton.tonal(
                  style: SuroyUi.primaryButton(context, compact: true),
                  key: const Key('m29_hold_position'),
                  onPressed: onHoldPosition,
                  child: const Text('HOLD POSITION'),
                ),
            ],
            if (failed) ...[
              const SizedBox(height: 8),
              OutlinedButton(
                style: SuroyUi.secondaryButton(context, compact: true),
                key: const Key('m29_retry_objective'),
                onPressed: onRetry,
                child: const Text('RETRY OBJECTIVE'),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _progressLabel() {
    switch (definition.kind) {
      case SuroyObjectiveKind.holdGround:
        return '${state.heldRounds}/${definition.holdRounds} ROUNDS';
      case SuroyObjectiveKind.searchRetrieval:
        final required = definition.requiredItemCount <= 0
            ? 1
            : definition.requiredItemCount;
        return '${state.foundItems.length}/$required FOUND';
      case SuroyObjectiveKind.survival:
      case SuroyObjectiveKind.defense:
        return '${state.survivalRounds}/${definition.requiredSurvivalRounds} ROUNDS';
      case SuroyObjectiveKind.hunt:
      case SuroyObjectiveKind.extermination:
        return '${state.eliminations}/${definition.requiredEliminations} TARGETS';
      case SuroyObjectiveKind.ritualDisruption:
        return '${state.ritualsDisrupted}/${definition.requiredRitualDisruptions} RITUALS';
      case SuroyObjectiveKind.escape:
        return 'FIND EXIT';
      case SuroyObjectiveKind.bossObjective:
        return 'ACTIVE';
    }
  }
}

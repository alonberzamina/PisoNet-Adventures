import 'package:flutter/material.dart';

import 'being_runtime/being_battle_art.dart';

/// Suroy-owned state adapter for the production animated Being presentation.
///
/// Suroy owns this Being presentation runtime. The approved animation behavior
/// was copied into Suroy-owned files so Story/Replay/QA do not depend on Dula.
class SuroyEndgameBeingFigure extends StatelessWidget {
  const SuroyEndgameBeingFigure({
    super.key,
    required this.beingId,
    required this.hp,
    required this.maxHp,
    required this.size,
    this.selected = false,
  });

  final String beingId;
  final int hp;
  final int maxHp;
  final double size;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    return SuroyBeingBattleFigure(
      beingId: beingId,
      facesRight: true,
      hp: hp,
      maxHp: maxHp,
      selected: selected,
      summonOnMount: true,
      size: size,
    );
  }
}

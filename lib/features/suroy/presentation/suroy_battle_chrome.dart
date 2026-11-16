import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';

import '../../coins/presentation/coin_art.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import '../domain/suroy_kaptan_coin_tutorial_progress.dart';
import 'suroy_gold_kaptan_coin_art.dart';

/// Reusable Suroy Battle Tray chrome for Story, Replay and QA encounters.
///
/// Suroy-owned battle chrome. The full Suroy HUD is intentionally developed
/// here without importing or wrapping Dula presentation code.
class SuroyBattleTrayStrip extends StatelessWidget {
  const SuroyBattleTrayStrip({
    super.key,
    required this.tray,
    this.selectedCoinKey,
    this.onCoinTap,
  });

  final SuroyTraySnapshot tray;
  final String? selectedCoinKey;
  final ValueChanged<String>? onCoinTap;

  @override
  Widget build(BuildContext context) {
    final entries = tray.coinQuantities.entries
        .where((entry) => entry.value > 0)
        .toList(growable: false);

    return SizedBox(
      key: const Key('m76_9_persistent_battle_tray'),
      height: 74,
      child: Row(
        children: <Widget>[
          Container(
            width: 76,
            margin: const EdgeInsets.only(left: 8, right: 6, top: 15),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: const Color(0xAA0B171B),
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: const Color(0x668B6D34)),
            ),
            child: Text(
              'BATTLE\nTRAY\n${tray.totalCount - tray.quantityFor(SuroyKaptanCoinTutorialProgress.coinKey)}/${SuroyTraySnapshot.capacity}',
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: MythicColors.brassBright,
                fontSize: 9,
                height: 1.08,
                fontWeight: FontWeight.w900,
                letterSpacing: .5,
              ),
            ),
          ),
          Expanded(
            child: entries.isEmpty
                ? const Align(
                    alignment: Alignment.bottomLeft,
                    child: Padding(
                      padding: EdgeInsets.only(bottom: 12),
                      child: Text(
                        'NO COINS IN SUROY TRAY',
                        style: TextStyle(
                          color: Color(0xFF9BA8A5),
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  )
                : ListView.separated(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(
                      left: 2,
                      right: 10,
                      top: 2,
                      bottom: 4,
                    ),
                    itemCount: entries.length,
                    separatorBuilder: (_, _) => const SizedBox(width: 8),
                    itemBuilder: (context, index) {
                      final entry = entries[index];
                      final selected = selectedCoinKey == entry.key;
                      return Align(
                        alignment: Alignment.bottomCenter,
                        child: GestureDetector(
                          behavior: HitTestBehavior.opaque,
                          onTap: onCoinTap == null
                              ? null
                              : () => onCoinTap!(entry.key),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            width: selected ? 68 : 58,
                            height: selected ? 68 : 58,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: const Color(0xFF121C18),
                              border: Border.all(
                                color: selected
                                    ? const Color(0xFFD0A84E)
                                    : const Color(0xFF596C63),
                                width: selected ? 2.6 : 1.2,
                              ),
                              boxShadow: selected
                                  ? const <BoxShadow>[
                                      BoxShadow(
                                        color: Color(0x55D0A84E),
                                        blurRadius: 9,
                                      ),
                                    ]
                                  : null,
                            ),
                            child: Stack(
                              alignment: Alignment.center,
                              children: <Widget>[
                                Positioned.fill(
                                  child: ClipOval(
                                    child: entry.key ==
                                            SuroyKaptanCoinTutorialProgress.coinKey
                                        ? const SuroyGoldKaptanCoinArt(
                                            surface: SuroyGoldKaptanCoinSurface.battleTray,
                                          )
                                        : CoinArt(coinKey: entry.key),
                                  ),
                                ),
                                Positioned.fill(
                                  child: IgnorePointer(
                                    child: DecoratedBox(
                                      decoration: BoxDecoration(
                                        shape: BoxShape.circle,
                                        gradient: const LinearGradient(
                                          begin: Alignment.topCenter,
                                          end: Alignment.bottomCenter,
                                          colors: <Color>[
                                            Colors.transparent,
                                            Colors.transparent,
                                            Color(0xD9000000),
                                          ],
                                          stops: <double>[0, .54, 1],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                                Positioned(
                                  left: 3,
                                  right: 3,
                                  bottom: 5,
                                  child: Text(
                                    '${_labelFor(entry.key)} ×${entry.value}',
                                    maxLines: 1,
                                    textAlign: TextAlign.center,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      color: selected
                                          ? MythicColors.brassBright
                                          : const Color(0xFFCBD5CF),
                                      fontSize: selected ? 8 : 7,
                                      fontWeight: FontWeight.w900,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }

  static String _labelFor(String coinKey) {
    final value = coinKey.contains(':') ? coinKey.split(':').last : coinKey;
    return value.replaceAll('_', ' ').toUpperCase();
  }
}

/// Suroy-owned combat status strip.
///
/// Suroy-owned runtime status strip used by the final independent Suroy HUD.
/// It remains usable by older Suroy screens without importing Dula UI code.
class SuroyCombatStatusHud extends StatelessWidget {
  const SuroyCombatStatusHud({
    super.key,
    required this.round,
    required this.playerPhase,
    required this.actions,
    required this.partyStatus,
    this.actionSummary,
    required this.gabaStatus,
  });

  final int round;
  final bool playerPhase;
  final int actions;
  final String partyStatus;
  final String? actionSummary;
  final String gabaStatus;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(54, 6, 54, 0),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xD90A1512),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(color: const Color(0x667B8F82)),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              children: <Widget>[
                Expanded(
                  child: _SuroyHudCell(
                    label: 'PARTY',
                    value: partyStatus,
                    align: TextAlign.left,
                  ),
                ),
                _SuroyHudDivider(),
                _SuroyHudCell(
                  label: 'ROUND',
                  value: '$round',
                ),
                const SizedBox(width: 14),
                _SuroyHudCell(
                  label: playerPhase ? 'PLAYER PHASE' : 'GABA PHASE',
                  value: actionSummary ??
                      '$actions ACTION${actions == 1 ? '' : 'S'}',
                ),
                _SuroyHudDivider(),
                Expanded(
                  child: _SuroyHudCell(
                    label: 'GABA',
                    value: gabaStatus,
                    align: TextAlign.right,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SuroyHudDivider extends StatelessWidget {
  const _SuroyHudDivider();

  @override
  Widget build(BuildContext context) => Container(
        width: 1,
        height: 30,
        margin: const EdgeInsets.symmetric(horizontal: 12),
        color: const Color(0x447B8F82),
      );
}

class _SuroyHudCell extends StatelessWidget {
  const _SuroyHudCell({
    required this.label,
    required this.value,
    this.align = TextAlign.center,
  });

  final String label;
  final String value;
  final TextAlign align;

  @override
  Widget build(BuildContext context) => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: align == TextAlign.left
            ? CrossAxisAlignment.start
            : align == TextAlign.right
                ? CrossAxisAlignment.end
                : CrossAxisAlignment.center,
        children: <Widget>[
          Text(
            label,
            textAlign: align,
            style: const TextStyle(
              color: Color(0xFF8FA39A),
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: .7,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: align,
            style: const TextStyle(
              color: MythicColors.brassBright,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      );
}

/// Immutable presentation row for the independent Suroy endgame HUD.
class SuroyHudBeingEntry {
  const SuroyHudBeingEntry({
    required this.runtimeId,
    required this.label,
    required this.hp,
    required this.maxHp,
    required this.selected,
    this.alliedAi = false,
  });

  final String runtimeId;
  final String label;
  final int hp;
  final int maxHp;
  final bool selected;
  final bool alliedAi;
}

/// One Suroy-owned skill command exposed by the endgame HUD.
class SuroyHudSkillAction {
  const SuroyHudSkillAction({
    required this.id,
    required this.label,
    this.onPressed,
    this.active = false,
  });

  final String id;
  final String label;
  final VoidCallback? onPressed;
  final bool active;
}

/// Compact Suroy objective projection used inside the final combat HUD.
class SuroyHudObjective {
  const SuroyHudObjective({
    required this.title,
    required this.progress,
    required this.stateLabel,
    this.actionLabel,
    this.onAction,
  });

  final String title;
  final String progress;
  final String stateLabel;
  final String? actionLabel;
  final VoidCallback? onAction;
}

/// M76.16 player-facing Suroy HUD.
///
/// This widget owns presentation only. Every value and callback is supplied by
/// the Suroy runtime. It does not manufacture rounds, action budgets, targets,
/// tray state, or objective progress, and it contains no Dula dependency.
class SuroyEndgameHud extends StatefulWidget {
  const SuroyEndgameHud({
    super.key,
    required this.round,
    required this.playerPhase,
    required this.partyStatus,
    required this.gabaStatus,
    required this.party,
    required this.onSelectBeing,
    required this.selectedBeingLabel,
    required this.selectedBeingHp,
    required this.selectedMoveReady,
    required this.selectedAttackReady,
    required this.selectedAlliedAi,
    required this.moveMode,
    required this.onMove,
    required this.attackLabel,
    required this.onAttack,
    required this.onPass,
    required this.skills,
    required this.tray,
    required this.selectedBeingCenter,
    required this.selectedBeingFigureSize,
    required this.onExit,
    this.targetLabel,
    this.targetHp,
    this.objective,
    this.warning,
    this.qaLabel,
    this.onDetails,
  });

  final int round;
  final bool playerPhase;
  final String partyStatus;
  final String gabaStatus;
  final List<SuroyHudBeingEntry> party;
  final ValueChanged<String> onSelectBeing;
  final String selectedBeingLabel;
  final String selectedBeingHp;
  final bool selectedMoveReady;
  final bool selectedAttackReady;
  final bool selectedAlliedAi;
  final bool moveMode;
  final VoidCallback? onMove;
  final String attackLabel;
  final VoidCallback? onAttack;
  final VoidCallback? onPass;
  final List<SuroyHudSkillAction> skills;
  final SuroyTraySnapshot tray;
  final Offset? selectedBeingCenter;
  final double selectedBeingFigureSize;
  final VoidCallback onExit;
  final String? targetLabel;
  final String? targetHp;
  final SuroyHudObjective? objective;
  final String? warning;
  final String? qaLabel;
  final VoidCallback? onDetails;

  @override
  State<SuroyEndgameHud> createState() => _SuroyEndgameHudState();
}

class _SuroyEndgameHudState extends State<SuroyEndgameHud> {
  bool _attackChoicesOpen = false;
  bool _trayExpanded = false;

  @override
  void didUpdateWidget(covariant SuroyEndgameHud oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.selectedBeingLabel != widget.selectedBeingLabel ||
        oldWidget.playerPhase != widget.playerPhase) {
      _attackChoicesOpen = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      key: const Key('m76_16_suroy_endgame_hud'),
      fit: StackFit.expand,
      children: <Widget>[
        Positioned(
          left: 18,
          top: 2,
          child: IconButton.filledTonal(
            key: const Key('m76_16_2_back'),
            onPressed: widget.onExit,
            icon: const Icon(Icons.arrow_back),
          ),
        ),
        Positioned(
          left: 64,
          right: 58,
          top: 4,
          child: _SuroyDulaLookTopHud(
            round: widget.round,
            playerPhase: widget.playerPhase,
            partyStatus: widget.partyStatus,
            gabaStatus: widget.gabaStatus,
            selectedBeingLabel: widget.selectedBeingLabel,
            selectedBeingHp: widget.selectedBeingHp,
            moveReady: widget.selectedMoveReady,
            attackReady: widget.selectedAttackReady,
            alliedAi: widget.selectedAlliedAi,
          ),
        ),
        if (widget.qaLabel != null)
          Positioned(
            right: 18,
            top: 48,
            child: _SuroyFloatingChip(
              key: const Key('m76_16_2_qa_label'),
              label: widget.qaLabel!,
            ),
          ),
        if (widget.objective != null)
          Positioned(
            right: 18,
            top: widget.qaLabel == null ? 48 : 80,
            child: _SuroyObjectiveFloat(objective: widget.objective!),
          ),
        if (widget.warning != null && widget.warning!.isNotEmpty)
          Positioned(
            left: 90,
            right: 90,
            top: 52,
            child: _SuroyFloatingChip(
              key: const Key('m76_16_persistence_warning'),
              label: widget.warning!,
              warning: true,
            ),
          ),
        if (widget.selectedBeingCenter != null && widget.playerPhase)
          _buildBeingActionOverlay(context),
        Positioned(
          left: 18,
          right: 18,
          bottom: 14,
          child: _SuroyDulaLookBottomHud(
            tray: widget.tray,
            moveReady: widget.selectedMoveReady && !widget.selectedAlliedAi,
            attackReady: widget.selectedAttackReady && !widget.selectedAlliedAi,
            selectedAlliedAi: widget.selectedAlliedAi,
            expanded: _trayExpanded,
            onToggleTray: () => setState(() => _trayExpanded = !_trayExpanded),
            onPass: widget.onPass,
          ),
        ),
      ],
    );
  }

  Widget _buildBeingActionOverlay(BuildContext context) {
    final center = widget.selectedBeingCenter!;
    final width = MediaQuery.sizeOf(context).width;
    final height = MediaQuery.sizeOf(context).height;
    final ringWidth = _attackChoicesOpen ? 280.0 : 220.0;
    final ringHeight = _attackChoicesOpen ? 190.0 : 150.0;
    final left = (center.dx - ringWidth / 2)
        .clamp(8.0, width - ringWidth - 8.0)
        .toDouble();
    final preferredTop = center.dy - widget.selectedBeingFigureSize * .9 - ringHeight * .55;
    final top = preferredTop.clamp(54.0, height - ringHeight - 92.0).toDouble();

    return Positioned(
      key: const Key('m76_16_2_being_action_ring'),
      left: left,
      top: top,
      width: ringWidth,
      height: ringHeight,
      child: _attackChoicesOpen
          ? _SuroyAttackChoiceRing(
              basicAttackLabel: widget.attackLabel,
              onBasicAttack: widget.onAttack,
              skills: widget.skills,
              onClose: () => setState(() => _attackChoicesOpen = false),
            )
          : _SuroyBeingActionRing(
              moveMode: widget.moveMode,
              canMove: widget.selectedMoveReady && !widget.selectedAlliedAi,
              canAttack: widget.selectedAttackReady && !widget.selectedAlliedAi,
              alliedAi: widget.selectedAlliedAi,
              onMove: widget.onMove,
              onAttack: widget.selectedAttackReady && !widget.selectedAlliedAi
                  ? () => setState(() => _attackChoicesOpen = true)
                  : null,
              onDetails: widget.onDetails,
            ),
    );
  }
}

class _SuroyDulaLookTopHud extends StatelessWidget {
  const _SuroyDulaLookTopHud({
    required this.round,
    required this.playerPhase,
    required this.partyStatus,
    required this.gabaStatus,
    required this.selectedBeingLabel,
    required this.selectedBeingHp,
    required this.moveReady,
    required this.attackReady,
    required this.alliedAi,
  });

  final int round;
  final bool playerPhase;
  final String partyStatus;
  final String gabaStatus;
  final String selectedBeingLabel;
  final String selectedBeingHp;
  final bool moveReady;
  final bool attackReady;
  final bool alliedAi;

  Widget _panel(String title, String value, {TextAlign align = TextAlign.left}) {
    final cross = align == TextAlign.right
        ? CrossAxisAlignment.end
        : CrossAxisAlignment.start;
    return Container(
      constraints: const BoxConstraints(minWidth: 150),
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: const Color(0xC9101A16),
        borderRadius: BorderRadius.circular(9),
        border: Border.all(color: const Color(0x8842564C)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: cross,
        children: <Widget>[
          Text(
            title,
            textAlign: align,
            style: const TextStyle(
              color: Color(0xFF9EAEA5),
              fontSize: 8,
              fontWeight: FontWeight.w900,
              letterSpacing: .5,
            ),
          ),
          Text(
            value,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            textAlign: align,
            style: const TextStyle(
              color: MythicColors.brassBright,
              fontSize: 10,
              fontWeight: FontWeight.w900,
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final phase = playerPhase ? 'PLAYER TURN' : 'GABA TURN';
    final actions = alliedAi
        ? 'ALLIED AI · ANCHOR'
        : 'M:${moveReady ? "READY" : "USED"}  A:${attackReady ? "READY" : "USED"}';
    return Row(
      key: const Key('m76_16_2_dula_look_top_hud'),
      children: <Widget>[
        Expanded(child: _panel('PARTY', partyStatus)),
        const SizedBox(width: 8),
        _panel('ROUND $round · $phase', '$selectedBeingLabel · $selectedBeingHp'),
        const SizedBox(width: 8),
        _panel('ACTIONS', actions),
        const SizedBox(width: 8),
        Expanded(child: _panel('GABA', gabaStatus, align: TextAlign.right)),
      ],
    );
  }
}

class _SuroyDulaLookBottomHud extends StatelessWidget {
  const _SuroyDulaLookBottomHud({
    required this.tray,
    required this.moveReady,
    required this.attackReady,
    required this.selectedAlliedAi,
    required this.expanded,
    required this.onToggleTray,
    required this.onPass,
  });

  final SuroyTraySnapshot tray;
  final bool moveReady;
  final bool attackReady;
  final bool selectedAlliedAi;
  final bool expanded;
  final VoidCallback onToggleTray;
  final VoidCallback? onPass;

  @override
  Widget build(BuildContext context) {
    final entries = tray.coinQuantities.entries
        .where((entry) => entry.value > 0)
        .toList(growable: false);
    return SizedBox(
      key: const Key('m76_16_2_dula_look_bottom_hud'),
      height: expanded ? 92 : 72,
      child: Stack(
        clipBehavior: Clip.none,
        children: <Widget>[
          Positioned(
            left: 4,
            bottom: 3,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    _SuroyActionOrb(charged: moveReady, glyph: 'M'),
                    const SizedBox(width: 4),
                    _SuroyActionOrb(charged: attackReady, glyph: 'A'),
                  ],
                ),
                const SizedBox(height: 4),
                Text(
                  selectedAlliedAi ? 'ALLIED AI' : 'TURN ACTIONS',
                  style: const TextStyle(
                    color: Color(0xFFB7C2BC),
                    fontSize: 7,
                    fontWeight: FontWeight.w900,
                  ),
                ),
              ],
            ),
          ),
          Positioned(
            left: 112,
            right: 112,
            bottom: 0,
            top: 0,
            child: Align(
              alignment: Alignment.bottomCenter,
              child: GestureDetector(
                onTap: onToggleTray,
                behavior: HitTestBehavior.opaque,
                child: SizedBox(
                  height: expanded ? 92 : 72,
                  child: entries.isEmpty
                      ? const Center(
                          child: Text(
                            'NO COINS IN SUROY TRAY',
                            style: TextStyle(
                              color: Color(0xFF9BA8A5),
                              fontSize: 9,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        )
                      : ListView.separated(
                          scrollDirection: Axis.horizontal,
                          shrinkWrap: true,
                          padding: const EdgeInsets.symmetric(horizontal: 8),
                          itemCount: entries.length,
                          separatorBuilder: (_, _) => const SizedBox(width: 9),
                          itemBuilder: (context, index) {
                            final entry = entries[index];
                            final size = expanded ? 70.0 : 58.0;
                            return Align(
                              alignment: Alignment.bottomCenter,
                              child: Tooltip(
                                message: '${_trayLabel(entry.key)} ×${entry.value}',
                                child: Container(
                                  width: size,
                                  height: size,
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    color: const Color(0xFF121C18),
                                    border: Border.all(
                                      color: const Color(0xFF7A8B82),
                                      width: 1.2,
                                    ),
                                    boxShadow: const <BoxShadow>[
                                      BoxShadow(
                                        color: Color(0x44000000),
                                        blurRadius: 7,
                                        offset: Offset(0, 3),
                                      ),
                                    ],
                                  ),
                                  child: ClipOval(
                                    child: CoinArt(coinKey: entry.key),
                                  ),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ),
            ),
          ),
          Positioned(
            right: 4,
            bottom: 4,
            child: SizedBox(
              width: 88,
              height: 34,
              child: FilledButton.tonal(
                style: SuroyUi.primaryButton(context, compact: true),
                key: const Key('m76_16_pass'),
                onPressed: onPass,
                child: const Text(
                  'PASS',
                  style: TextStyle(fontWeight: FontWeight.w900),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  static String _trayLabel(String key) {
    final value = key.contains(':') ? key.split(':').last : key;
    return value.replaceAll('_', ' ').toUpperCase();
  }
}

class _SuroyActionOrb extends StatelessWidget {
  const _SuroyActionOrb({required this.charged, required this.glyph});
  final bool charged;
  final String glyph;

  @override
  Widget build(BuildContext context) => Container(
        width: 22,
        height: 22,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: charged
              ? const RadialGradient(
                  colors: <Color>[
                    Color(0xFFFFE0D6),
                    Color(0xFFFF6B4A),
                    Color(0xFFE42922),
                    Color(0xFF7E0E12),
                  ],
                )
              : const RadialGradient(
                  colors: <Color>[Color(0xFF4B4F4D), Color(0xFF171B19)],
                ),
          border: Border.all(
            color: charged ? const Color(0xFFFF8B6E) : const Color(0xFF5D6762),
          ),
          boxShadow: charged
              ? const <BoxShadow>[
                  BoxShadow(color: Color(0x88FF3A2F), blurRadius: 7),
                ]
              : null,
        ),
        child: Text(
          glyph,
          style: TextStyle(
            color: charged ? MythicColors.ink : const Color(0xFF89918D),
            fontSize: 9,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

class _SuroyBeingActionRing extends StatelessWidget {
  const _SuroyBeingActionRing({
    required this.moveMode,
    required this.canMove,
    required this.canAttack,
    required this.alliedAi,
    required this.onMove,
    required this.onAttack,
    required this.onDetails,
  });

  final bool moveMode;
  final bool canMove;
  final bool canAttack;
  final bool alliedAi;
  final VoidCallback? onMove;
  final VoidCallback? onAttack;
  final VoidCallback? onDetails;

  Widget _button(IconData icon, String label, VoidCallback? onTap, {Key? key}) => Opacity(
        opacity: onTap == null ? .42 : 1,
        child: Material(
          key: key,
          color: const Color(0xFF101B16),
          shape: const CircleBorder(),
          elevation: 8,
          child: InkWell(
            customBorder: const CircleBorder(),
            onTap: onTap,
            child: SizedBox(
              width: 60,
              height: 60,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(icon, color: const Color(0xFFE7CA78), size: 22),
                  Text(
                    label,
                    style: TextStyle(
                      color: MythicColors.ink,
                      fontSize: label.length > 7 ? 7.5 : 10.5,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) => Stack(
        alignment: Alignment.center,
        children: <Widget>[
          Positioned(
            left: 0,
            top: 36,
            child: _button(
              Icons.directions_run,
              moveMode ? 'CANCEL' : 'MOVE',
              alliedAi || !canMove ? null : onMove,
              key: const Key('m76_16_move'),
            ),
          ),
          Positioned(
            right: 0,
            top: 36,
            child: _button(
              Icons.flash_on,
              'ATTACK',
              alliedAi || !canAttack ? null : onAttack,
              key: const Key('m76_16_attack'),
            ),
          ),
          Positioned(
            left: 79,
            top: 0,
            child: _button(Icons.info_outline, 'DETAILS', onDetails, key: const Key('m76_16_details')),
          ),
          if (alliedAi)
            const Positioned(
              left: 66,
              top: 70,
              child: _SuroyFloatingChip(label: 'ALLIED AI · ANCHOR'),
            ),
        ],
      );
}

class _SuroyAttackChoiceRing extends StatelessWidget {
  const _SuroyAttackChoiceRing({
    required this.basicAttackLabel,
    required this.onBasicAttack,
    required this.skills,
    required this.onClose,
  });

  final String basicAttackLabel;
  final VoidCallback? onBasicAttack;
  final List<SuroyHudSkillAction> skills;
  final VoidCallback onClose;

  Widget _choice(String label, VoidCallback? onTap, {bool active = false, Key? key}) =>
      Material(
        key: key,
        color: active ? const Color(0xFF243B2D) : const Color(0xFF101B16),
        borderRadius: BorderRadius.circular(18),
        elevation: 7,
        child: InkWell(
          borderRadius: BorderRadius.circular(18),
          onTap: onTap,
          child: Container(
            width: 118,
            height: 48,
            padding: const EdgeInsets.symmetric(horizontal: 7),
            alignment: Alignment.center,
            child: Text(
              label.toUpperCase(),
              textAlign: TextAlign.center,
              style: TextStyle(
                color: onTap == null ? const Color(0xFF68736D) : MythicColors.ink,
                fontSize: 8,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
        ),
      );

  @override
  Widget build(BuildContext context) {
    final choices = <({String label, VoidCallback? onTap, bool active})>[
      (label: basicAttackLabel, onTap: onBasicAttack, active: false),
      for (final skill in skills)
        (label: skill.label, onTap: skill.onPressed, active: skill.active),
    ];
    return Stack(
      alignment: Alignment.center,
      children: <Widget>[
        for (var i = 0; i < choices.length && i < 4; i++)
          Positioned(
            left: i.isEven ? 0 : null,
            right: i.isEven ? null : 0,
            top: 8 + (i ~/ 2) * 58,
            child: _choice(
              choices[i].label,
              choices[i].onTap == null
                  ? null
                  : () {
                      choices[i].onTap!();
                      onClose();
                    },
              active: choices[i].active,
              key: Key(i == 0 ? 'm76_16_basic_attack' : 'm76_16_skill_${i - 1}'),
            ),
          ),
        Positioned(
          top: 68,
          left: 121,
          child: IconButton.filledTonal(
            onPressed: onClose,
            icon: const Icon(Icons.close, size: 15),
          ),
        ),
      ],
    );
  }
}

class _SuroyObjectiveFloat extends StatelessWidget {
  const _SuroyObjectiveFloat({required this.objective});
  final SuroyHudObjective objective;

  @override
  Widget build(BuildContext context) => Material(
        key: const Key('m76_16_objective'),
        color: const Color(0xD90D1915),
        borderRadius: BorderRadius.circular(10),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 330),
          padding: const EdgeInsets.fromLTRB(10, 7, 8, 7),
          decoration: BoxDecoration(
            border: Border.all(color: const Color(0x888B6D34)),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              const Icon(Icons.flag_outlined, size: 15, color: Color(0xFFE7CA78)),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  '${objective.title.toUpperCase()} · ${objective.progress}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    color: Color(0xFFE6ECE8),
                    fontSize: 8.5,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
              const SizedBox(width: 6),
              Text(
                objective.stateLabel,
                style: const TextStyle(
                  color: MythicColors.brassBright,
                  fontSize: 8,
                  fontWeight: FontWeight.w900,
                ),
              ),
              if (objective.actionLabel != null) ...<Widget>[
                const SizedBox(width: 6),
                SizedBox(
                  height: 28,
                  child: FilledButton.tonal(
                    style: SuroyUi.primaryButton(context, compact: true),
                    key: const Key('m76_16_objective_action'),
                    onPressed: objective.onAction,
                    child: Text(
                      objective.actionLabel!,
                      style: const TextStyle(fontSize: 8),
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      );
}

class _SuroyFloatingChip extends StatelessWidget {
  const _SuroyFloatingChip({
    super.key,
    required this.label,
    this.warning = false,
  });
  final String label;
  final bool warning;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 5),
        decoration: BoxDecoration(
          color: warning ? const Color(0xDD351D16) : const Color(0xD9101A16),
          borderRadius: BorderRadius.circular(9),
          border: Border.all(
            color: warning ? const Color(0xFF975347) : const Color(0x8842564C),
          ),
        ),
        child: Text(
          label,
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
          style: TextStyle(
            color: warning ? const Color(0xFFFFC6A5) : MythicColors.brassBright,
            fontSize: 8,
            fontWeight: FontWeight.w900,
          ),
        ),
      );
}

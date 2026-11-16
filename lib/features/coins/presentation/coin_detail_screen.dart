import 'package:flutter/material.dart';
import '../../../app/app_state.dart';
import '../../../app/accessibility_text.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../../core/models/being.dart';
import '../../../core/models/trap_coin.dart';
import '../../../data/prototype_beings.dart';
import '../../../data/prototype_traps.dart';
import '../../../data/prototype_combat_profiles.dart';
import '../../dula/presentation/being_battle_art.dart';
import 'coin_art.dart';

class CoinDetailScreen extends StatelessWidget {
  const CoinDetailScreen({super.key, required this.coinKey});
  final String coinKey;

  @override
  Widget build(BuildContext context) {
    final parts = coinKey.split(':');
    if (parts.length != 2) {
      return const Scaffold(body: Center(child: Text('COIN NOT FOUND')));
    }
    if (parts[0] == 'being') {
      final being = prototypeBeings.firstWhere((b) => b.id == parts[1]);
      return _BeingCoinDetails(coinKey: coinKey, being: being);
    }
    final trap = prototypeTraps.firstWhere((t) => t.id == parts[1]);
    return _TrapCoinDetails(coinKey: coinKey, trap: trap);
  }
}

class _BeingCoinDetails extends StatelessWidget {
  const _BeingCoinDetails({required this.coinKey, required this.being});
  final String coinKey;
  final Being being;

  @override
  Widget build(BuildContext context) {
    final profile = combatProfileFor(being.id);
    return _DetailShell(
      coinKey: coinKey,
      name: being.name,
      children: [
        _InfoLine(label: 'ALN COST', value: '${being.chargeCost}'),
        _InfoLine(label: 'HP', value: '${profile.maxHp}'),
        _InfoLine(label: 'MOVE', value: '+${profile.move}'),
        _InfoLine(label: 'ORIGIN', value: being.originalLocation),
        _InfoLine(
          label: 'ZONE AFFINITY',
          value: being.primaryBiome.name.toUpperCase(),
        ),
        const SizedBox(height: 16),
        const _SectionTitle('ATTACKS'),
        ...profile.attacks.map(
          (attack) => _AttackPanel(
            beingId: being.id,
            attackId: attack.id,
            maxHp: profile.maxHp,
            name: attack.name,
            summary: 'Damage ${attack.damage} · Range ${attack.range.name}',
            description: attack.description,
          ),
        ),
        const SizedBox(height: 12),
        _LoreLink(
          coinName: being.name,
          summary: being.traits.join(' · '),
        ),
      ],
    );
  }
}

class _TrapCoinDetails extends StatelessWidget {
  const _TrapCoinDetails({required this.coinKey, required this.trap});
  final String coinKey;
  final TrapCoinDefinition trap;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final p = paletteFor(state.design);
    return _DetailShell(
      coinKey: coinKey,
      name: trap.name,
      children: [
        const _InfoLine(label: 'TYPE', value: 'TRAP'),
        _InfoLine(label: 'TRIGGER', value: trap.eventType.name.toUpperCase()),
        _InfoLine(label: 'ACTIVATION', value: trap.triggerMode.name),
        _InfoLine(
          label: 'ALN COST',
          value: trap.deploymentCost.amount.toString(),
        ),
        const SizedBox(height: 12),
        const _SectionTitle('EFFECT'),
        Text(trap.description, style: TextStyle(color: p.muted)),
        const SizedBox(height: 14),
        _LoreLink(coinName: trap.name, summary: trap.description),
      ],
    );
  }
}

class _LoreLink extends StatelessWidget {
  const _LoreLink({required this.coinName, required this.summary});
  final String coinName;
  final String summary;
  @override
  Widget build(BuildContext context) => OrnateCard(
        onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => _CoinLoreScreen(name: coinName, summary: summary),
          ),
        ),
        child: const Padding(
          padding: EdgeInsets.symmetric(vertical: 4),
          child: Row(children: [
            Expanded(child: _SectionTitle('DESCRIPTION / LORE')),
            Text('OPEN', style: TextStyle(color: MythicColors.brassBright, fontWeight: FontWeight.w800)),
            Icon(Icons.chevron_right, color: MythicColors.brass),
          ]),
        ),
      );
}

class _CoinLoreScreen extends StatelessWidget {
  const _CoinLoreScreen({required this.name, required this.summary});
  final String name;
  final String summary;
  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: PisonetScreenHeader(title: '$name LORE'.toUpperCase(), baybayin: 'ᜃᜓᜏᜒᜈ᜔ᜆᜓ'),
        body: MythicBackdrop(child: MythicPageBody(
          maxWidth: 760,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            _loreSection('TRADITION', summary),
            _loreSection('REGIONAL ACCOUNT', 'Regional versions may differ. Cultural group and place should be recorded whenever verified.'),
            _loreSection('PISONET STORY', 'Gameplay adaptation is separated from verified Philippine tradition.'),
            _loreSection('SOURCES', 'Research citations and regional attribution will appear here, including major approved research collections where applicable.'),
          ]),
        )),
      );

  Widget _loreSection(String title, String body) => Padding(
        padding: const EdgeInsets.only(bottom: 14),
        child: OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w800)), const SizedBox(height: 8), AccessibilityTextScope(role:AccessibilityTextRole.reading,child:Text(body,style:const TextStyle(color:MythicColors.muted,height:1.5)))])),
      );
}

class _DetailShell extends StatelessWidget {
  const _DetailShell({
    required this.coinKey,
    required this.name,
    required this.children,
  });
  final String coinKey;
  final String name;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    return Scaffold(
      appBar: PisonetScreenHeader(title: name.toUpperCase(), baybayin: 'ᜉᜒᜐᜓ'),
      body: MythicBackdrop(child: AnimatedBuilder(
        animation: state,
        builder: (context, _) {
          final p = paletteFor(state.design);
          return PisonetResponsiveBuilder(builder: (context, spec) {
            final coinSize = spec.isLandscape ? 210.0 : 180.0;
            final preview = OrnateFrame(child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox(
                  key: ValueKey('coin-detail-art-$coinKey'),
                  width: coinSize,
                  height: coinSize + (coinSize * .055).clamp(4.0, 12.0).toDouble(),
                  child: DepthCoinArt(
                    coinKey: coinKey,
                    size: coinSize,
                    child: CoinArt(coinKey: coinKey, filterQuality: FilterQuality.high),
                  ),
                ),
              const SizedBox(height: 12),
              Text(
                  'OWNED ×${state.ownedQty(coinKey)} · '
                  'IN TRAY ×${state.trayQty(coinKey)}',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: p.muted, fontWeight: FontWeight.w800),
                ),
            ]));
            final information = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ...children,
              SizedBox(height: spec.gap),
              PisonetOrnateButton(
                onPressed: state.canAdd(coinKey) ? () => state.add(coinKey) : null,
                primary: state.canAdd(coinKey),
                icon: Icons.add_circle_outline,
                label:
                  state.trayQty(coinKey) >= AppState.duplicateLimit
                      ? 'MAX 2 IN TRAY'
                      : 'ADD TO TRAY',
              ),
            ]);
            return Center(child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 1040),
              child: ListView(
                padding: EdgeInsets.all(spec.pagePadding),
                children: [spec.isLandscape
                    ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [SizedBox(width: 300, child: preview), SizedBox(width: spec.gap), Expanded(child: information)])
                    : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [preview, SizedBox(height: spec.gap), information])],
              ),
            ));
          });
        },
      )),
    );
  }
}

class _InfoLine extends StatelessWidget {
  const _InfoLine({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(AppStateScope.of(context).design);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(color: p.muted, fontWeight: FontWeight.w700),
          ),
          const SizedBox(width: 18),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(color: p.ink, fontWeight: FontWeight.w800),
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);
  final String text;

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(AppStateScope.of(context).design);
    return Text(
      text,
      style: TextStyle(
        color: p.ink,
        fontWeight: FontWeight.w900,
        fontSize: 18,
      ),
    );
  }
}

class _AttackPanel extends StatelessWidget {
  const _AttackPanel({
    required this.beingId,
    required this.attackId,
    required this.maxHp,
    required this.name,
    required this.summary,
    required this.description,
  });
  final String beingId;
  final String attackId;
  final int maxHp;
  final String name;
  final String summary;
  final String? description;

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(AppStateScope.of(context).design);
    return OrnateFrame(
      padding: const EdgeInsets.all(10),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: TextStyle(color: p.ink, fontWeight: FontWeight.w900),
                  ),
                  Text(summary, style: TextStyle(color: p.muted)),
                  if (description != null)
                    Text(description!, style: TextStyle(color: p.muted)),
                ],
              ),
            ),
            TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (dialogContext) => _AttackPreviewDialog(
                  beingId:beingId,
                  attackId:attackId,
                  attackName:name,
                  maxHp:maxHp,
                ),
              ),
              child: const Text('PREVIEW'),
            ),
          ],
        ),
      ),
    );
  }
}

class _AttackPreviewDialog extends StatefulWidget {
  const _AttackPreviewDialog({
    required this.beingId,
    required this.attackId,
    required this.attackName,
    required this.maxHp,
  });

  final String beingId;
  final String attackId;
  final String attackName;
  final int maxHp;

  @override
  State<_AttackPreviewDialog> createState()=>_AttackPreviewDialogState();
}

class _AttackPreviewDialogState extends State<_AttackPreviewDialog> {
  int _attackPulse=0;

  @override
  void initState(){
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_){
      if(mounted)setState(()=>_attackPulse++);
    });
  }

  @override
  Widget build(BuildContext context)=>AlertDialog(
    title:Text('${widget.attackName} Preview'),
    content:AspectRatio(
      aspectRatio:16/9,
      child:DecoratedBox(
        decoration:const BoxDecoration(
          gradient:RadialGradient(
            colors:[Color(0xFF354035),Color(0xFF111813)],
          ),
        ),
        child:Center(
          child:BeingBattleFigure(
            beingId:widget.beingId,
            ownerId:'player_a',
            hp:widget.maxHp,
            maxHp:widget.maxHp,
            attackPulse:_attackPulse,
            attackId:widget.attackId,
            showHpGauge:false,
            size:150,
          ),
        ),
      ),
    ),
    actions:[
      TextButton(
        onPressed:()=>setState(()=>_attackPulse++),
        child:const Text('REPLAY'),
      ),
      TextButton(
        onPressed:()=>Navigator.pop(context),
        child:const Text('CLOSE'),
      ),
    ],
  );
}

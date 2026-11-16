import 'package:flutter/material.dart';
import '../../coins/presentation/coin_art.dart';
import '../../coins/presentation/coin_detail_screen.dart';
import '../../dula/presentation/b1_forest_terrain_prototype_screen.dart';
import '../../dula/domain/hex_engagement_rules.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';

class TutorialTrayScreen extends StatefulWidget {
  const TutorialTrayScreen({super.key});
  @override
  State<TutorialTrayScreen> createState() => _TutorialTrayScreenState();
}

class _TutorialTrayScreenState extends State<TutorialTrayScreen> {
  static const tray = <String, int>{
    'being:duwende': 2,
    'being:aswang': 1,
    'being:tikbalang': 1,
    'trap:snare_wire': 1,
    'power:ipo_ipo': 1,
    'trap:guardian_veil': 1,
  };

  static const _allanCost = <String, int>{
    'being:duwende': 1,
    'being:aswang': 2,
    'being:tikbalang': 2,
    'trap:snare_wire': 0,
    'power:ipo_ipo': 2,
    'trap:guardian_veil': 2,
  };

  int step = 0;
  String? focused;
  String? actionRingKey;

  String get _title => switch (step) {
        0 => 'MEET DUWENDE',
        1 => 'WAKE ITS CHOICES',
        2 => 'CALL YOUR FRIEND',
        _ => 'THE COURT IS READY!',
      };

  String get _instruction => switch (step) {
        0 => 'Nanai’s alitaptap found a friend. Tap Duwende.',
        1 => 'Good! Hold Duwende to see its choices.',
        2 => 'Tap SUMMON. Duwende will join you.',
        _ => 'Great job! Follow the alitaptap into Court 15.',
      };

  String get _hint => switch (step) {
        0 => 'Tap the firefly-lit Duwende Coin',
        1 => 'Hold Duwende',
        2 => 'Tap SUMMON',
        _ => 'START TUTORIAL is ready',
      };

  bool _isTarget(String key) => step<3 && key=='being:duwende';

  void _tapCoin(String key) {
    setState(() {
      focused = key;
      if (step == 0 && key == 'being:duwende') step = 1;
    });
  }

  void _holdCoin(String key) {
    if (step == 1 && key == 'being:duwende') {
      setState(() {
        focused = key;
        actionRingKey = key;
        step = 2;
      });
      return;
    }
    // Outside the required step we still teach the real long-press behavior.
    setState(() {
      focused = key;
      actionRingKey = key;
    });
  }

  Future<void> _openDetails(String key) async {
    setState(() => actionRingKey = null);
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => CoinDetailScreen(coinKey: key)),
    );
    if (!mounted) return;
  }

  void _primaryAction(String key) {
    if (key == 'being:duwende' && step == 2) {
      setState(() {
        actionRingKey = null;
        step = 3;
      });
      return;
    }
    setState(() => actionRingKey = null);
  }

  String _name(String key) =>
      key.split(':').last.replaceAll('_', ' ').toUpperCase();

  String _primaryLabel(String key) {
    if (key.startsWith('being:')) return 'SUMMON';
    if (key == 'trap:guardian_veil') return 'REACTIVE';
    return 'DEPLOY';
  }

  IconData _primaryIcon(String key) {
    if (key.startsWith('being:')) return Icons.auto_awesome;
    if (key == 'trap:guardian_veil') return Icons.shield_outlined;
    return Icons.location_on_outlined;
  }

  @override
  Widget build(BuildContext context) {
    return PisonetScreenScaffold(
      title:'HOW TO PLAY',
      baybayin:'ᜀᜇᜎ᜔',
      actions:[Padding(
        padding:const EdgeInsets.only(right:18),
        child:Center(child:Text(
          'LESSON ${step >= 2 ? 3 : step + 1} OF 3',
          style:const TextStyle(color:MythicColors.brassBright,fontSize:11,fontWeight:FontWeight.w900,letterSpacing:.8),
        )),
      )],
      body:PisonetResponsiveBuilder(builder:(context,spec)=>LayoutBuilder(
        builder:(context,constraints){
          final landscape=constraints.maxWidth>constraints.maxHeight;
          final coinSize=(landscape?constraints.maxHeight*.205:constraints.maxWidth*.26).clamp(104.0,148.0);
          return Stack(children:[
            Center(child:ConstrainedBox(
              constraints:const BoxConstraints(maxWidth:1160),
              child:Padding(
                padding:EdgeInsets.fromLTRB(spec.gap,14,spec.gap,16),
                child:Column(children:[
                  _CoachCard(
                    key:const ValueKey('tutorial-tray-coach'),
                    step:step,title:_title,instruction:_instruction,hint:_hint,
                  ),
                  const SizedBox(height:14),
                  Expanded(child:OrnateFrame(
                    singleTopRail:true,
                    padding:const EdgeInsets.fromLTRB(16,14,16,10),
                    child:Column(children:[
                      const Text('PRACTICE BATTLE TRAY',style:TextStyle(fontFamily:'Cinzel',color:MythicColors.brassBright,fontSize:13,fontWeight:FontWeight.w800,letterSpacing:1.1)),
                      const SizedBox(height:5),
                      Text(step>=3?'READY FOR COURT 15':'FOLLOW NANAI’S ALITAPTAP',style:const TextStyle(color:MythicColors.muted,fontSize:10,letterSpacing:.8)),
                      const SizedBox(height:8),
                      Expanded(child:Center(child:SingleChildScrollView(
                        scrollDirection:landscape?Axis.horizontal:Axis.vertical,
                        child:Wrap(
                          alignment:WrapAlignment.center,
                          runAlignment:WrapAlignment.center,
                          spacing:landscape?22:16,
                          runSpacing:16,
                          children:[for(final e in tray.entries)_TutorialCoin(
                            coinKey:e.key,name:_name(e.key),quantity:e.value,
                            allanCost:_allanCost[e.key]??0,size:coinSize,
                            selected:focused==e.key,target:_isTarget(e.key),
                            deemphasized:step<3 && !_isTarget(e.key),
                            onTap:()=>_tapCoin(e.key),onLongPress:()=>_holdCoin(e.key),
                          )],
                        ),
                      ))),
                      const SizedBox(height:8),
                      Row(mainAxisAlignment:MainAxisAlignment.center,children:[
                        for(var i=0;i<3;i++)Container(
                          width:i==step?22:8,height:8,margin:const EdgeInsets.symmetric(horizontal:4),
                          decoration:BoxDecoration(
                            color:i<step?MythicColors.brassBright:i==step?MythicColors.brass:MythicColors.border,
                            borderRadius:BorderRadius.circular(5),
                            boxShadow:i==step?const [BoxShadow(color:Color(0x88D69A32),blurRadius:8)]:null,
                          ),
                        ),
                      ]),
                    ]),
                  )),
                  const SizedBox(height:12),
                  SizedBox(width:landscape?330:double.infinity,child:PisonetOrnateButton(
                    key:const ValueKey('start-tutorial-button'),
                    label:step>=3?'START COURT 15 TUTORIAL':'FOLLOW THE ALITAPTAP',
                    icon:step>=3?Icons.play_arrow_rounded:Icons.auto_awesome,
                    primary:step>=3,
                    onPressed:step>=3?()=>Navigator.push(context,MaterialPageRoute(
                      builder:(_)=>const B1ForestTerrainPrototypeScreen(
                        battleTray: tray,
                        liveGameplay: true,
                        tutorialMode: true,
                        courtId: HexEngagementRules.courtId,
                      ),
                    )):null,
                  )),
                ]),
              ),
            )),
            if(actionRingKey!=null)Positioned.fill(child:_CoinActionOverlay(
              coinKey:actionRingKey!,primaryLabel:_primaryLabel(actionRingKey!),
              primaryIcon:_primaryIcon(actionRingKey!),
              onPrimary:()=>_primaryAction(actionRingKey!),
              onDetails:()=>_openDetails(actionRingKey!),
              onClose:()=>setState(()=>actionRingKey=null),
            )),
          ]);
        },
      )),
    );
  }
}

class _CoachCard extends StatelessWidget {
  const _CoachCard({
    super.key,
    required this.step,
    required this.title,
    required this.instruction,
    required this.hint,
  });
  final int step;
  final String title;
  final String instruction;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: double.infinity,
      child: OrnateFrame(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
        selected: true,
        singleTopRail: true,
        child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: MythicColors.brass.withValues(alpha: .14),
              shape: BoxShape.circle,
              border: Border.all(color: MythicColors.brassBright.withValues(alpha: .62)),
            ),
            child: Text(
              step >= 3 ? '✓' : '${step + 1}',
              style: const TextStyle(
                color: MythicColors.brassBright,
                fontSize: 18,
                fontWeight: FontWeight.w900,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.ink,
                    fontSize: 13,
                    fontWeight: FontWeight.w900,
                    letterSpacing: .5,
                  ),
                ),
                const SizedBox(height: 2),
                Text(instruction, style: const TextStyle(color: MythicColors.ink, fontWeight: FontWeight.w700)),
                const SizedBox(height: 3),
                Row(
                  children: [
                    const Icon(Icons.touch_app_outlined, size: 15, color: MythicColors.brassBright),
                    const SizedBox(width: 5),
                    Text(
                      hint,
                      style: const TextStyle(
                        color: MythicColors.brassBright,
                        fontSize: 11,
                        fontWeight: FontWeight.w900,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
        ),
      ),
    );
  }
}

class _TutorialCoin extends StatelessWidget {
  const _TutorialCoin({
    required this.coinKey,
    required this.name,
    required this.quantity,
    required this.allanCost,
    required this.size,
    required this.selected,
    required this.target,
    required this.deemphasized,
    required this.onTap,
    required this.onLongPress,
  });

  final String coinKey;
  final String name;
  final int quantity;
  final int allanCost;
  final double size;
  final bool selected;
  final bool target;
  final bool deemphasized;
  final VoidCallback onTap;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    return AnimatedOpacity(
      opacity: deemphasized ? .62 : 1,
      duration: const Duration(milliseconds: 220),
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: target ? 1 : 0),
        duration: const Duration(milliseconds: 800),
        curve: Curves.easeInOut,
        builder: (context, pulse, child) => Transform.scale(
          scale: target ? .985 + pulse * .03 : 1,
          child: child,
        ),
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          onLongPress: onLongPress,
          child: SizedBox(
            width: size,
            height: size + 24,
            child: Column(
              children: [
                Expanded(
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 180),
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: target
                            ? MythicColors.brassBright
                            : selected
                                ? MythicColors.brass
                                : Colors.transparent,
                        width: target || selected ? 3 : 0,
                      ),
                      boxShadow: target
                          ? [
                              BoxShadow(
                                color: MythicColors.brassBright.withValues(alpha: .32),
                                blurRadius: 16,
                                spreadRadius: 2,
                              ),
                            ]
                          : null,
                    ),
                    padding: const EdgeInsets.all(5),
                    child: ClipOval(
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          CoinArt(coinKey: coinKey),
                          Align(
                            alignment: Alignment.topCenter,
                            child: Padding(
                              padding: const EdgeInsets.only(top: 8),
                              child: Row(
                                mainAxisSize: MainAxisSize.min,
                                children: List.generate(5, (i) {
                                  final required = i < allanCost;
                                  return Container(
                                    width: 7,
                                    height: 7,
                                    margin: const EdgeInsets.symmetric(horizontal: 1.2),
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      color: required
                                          ? const Color(0xFF54C7FF)
                                          : Colors.black.withValues(alpha: .46),
                                      border: Border.all(
                                        color: required
                                            ? const Color(0xFFBFEFFF)
                                            : Colors.white38,
                                      ),
                                      boxShadow: required
                                          ? const [
                                              BoxShadow(
                                                color: Color(0x8854C7FF),
                                                blurRadius: 5,
                                              ),
                                            ]
                                          : null,
                                    ),
                                  );
                                }),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  '$name  ×$quantity',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: MythicColors.ink, fontSize: 10, fontWeight: FontWeight.w900),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _CoinActionOverlay extends StatelessWidget {
  const _CoinActionOverlay({
    required this.coinKey,
    required this.primaryLabel,
    required this.primaryIcon,
    required this.onPrimary,
    required this.onDetails,
    required this.onClose,
  });

  final String coinKey;
  final String primaryLabel;
  final IconData primaryIcon;
  final VoidCallback onPrimary;
  final VoidCallback onDetails;
  final VoidCallback onClose;

  Widget _action(
    BuildContext context,
    IconData icon,
    String label,
    VoidCallback onTap,
  ) {
    return Material(
      color: const Color(0xFF101B16),
      shape: const CircleBorder(),
      elevation: 12,
      shadowColor: Colors.black87,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: onTap,
        child: SizedBox(
          width: 88,
          height: 88,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(icon, color: const Color(0xFFE7CA78), size: 28),
              const SizedBox(height: 4),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w900,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.black.withValues(alpha: .34),
      child: Center(
        child: SizedBox(
          width: 330,
          height: 210,
          child: Stack(
            alignment: Alignment.center,
            children: [
              Positioned(
                left: 16,
                top: 42,
                child: _action(context, primaryIcon, primaryLabel, onPrimary),
              ),
              Positioned(
                right: 16,
                top: 42,
                child: _action(context, Icons.info_outline, 'DETAILS', onDetails),
              ),
              Container(
                width: 102,
                height: 102,
                clipBehavior: Clip.antiAlias,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: const Color(0xFFD0A84E), width: 3),
                  boxShadow: const [
                    BoxShadow(color: Color(0x663A2A0A), blurRadius: 18, spreadRadius: 2),
                  ],
                ),
                child: CoinArt(coinKey: coinKey),
              ),
              Positioned(
                bottom: 4,
                child: IconButton.filledTonal(
                  tooltip: 'Close',
                  onPressed: onClose,
                  icon: const Icon(Icons.close),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

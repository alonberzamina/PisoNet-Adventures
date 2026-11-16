import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import '../../../app/app_state.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../../app/accessibility_text.dart';
import '../../../data/prototype_beings.dart';
import '../../../data/prototype_traps.dart';
import 'coin_art.dart';
import 'coin_widgets.dart';
import 'coin_detail_screen.dart';
import '../../home/presentation/play_screen.dart';
import '../../home/presentation/settings_screen.dart';
import '../../home/presentation/approved_screens.dart';

enum _CollectionFilter { all, beings, traps, power }

class CollectionScreen extends StatefulWidget {
  const CollectionScreen({super.key});

  @override
  State<CollectionScreen> createState() => _CollectionScreenState();
}

class _CollectionScreenState extends State<CollectionScreen> {
  _CollectionFilter _filter = _CollectionFilter.all;

  String _name(String key) {
    final parts=key.split(':');
    if(parts[0]=='being') return prototypeBeings.firstWhere((b)=>b.id==parts[1]).name;
    return prototypeTraps.firstWhere((t)=>t.id==parts[1]).name;
  }

  void _open(BuildContext context,String key) {
    Navigator.push(context,MaterialPageRoute(builder:(_)=>CoinDetailScreen(coinKey:key)));
  }

  void _quick(BuildContext context,String key) {
    final state=AppStateScope.of(context);
    showGeneralDialog<void>(
      context:context,
      barrierDismissible:true,
      barrierLabel:'Close Coin Action Ring',
      barrierColor:Colors.black.withValues(alpha:.72),
      transitionDuration:const Duration(milliseconds:180),
      pageBuilder:(ringContext,animation,secondaryAnimation)=>Center(
        child:_CollectionCoinActionRing(
          coinKey:key,
          name:_name(key),
          owned:state.ownedQty(key),
          inTray:state.trayQty(key),
          canAddOne:state.canAdd(key),
          canAddTwo:state.canAdd(key,2),
          onDetails:(){Navigator.pop(ringContext);_open(context,key);},
          onAddOne:(){state.add(key);Navigator.pop(ringContext);},
          onAddTwo:(){state.add(key,2);Navigator.pop(ringContext);},
        ),
      ),
      transitionBuilder:(context,animation,secondaryAnimation,child)=>FadeTransition(
        opacity:animation,
        child:ScaleTransition(scale:Tween<double>(begin:.92,end:1).animate(animation),child:child),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final state=AppStateScope.of(context);
    final p=paletteFor(state.design);
    return AccessibilityTextScope(role:AccessibilityTextRole.interface,child:Scaffold(
      appBar:PisonetScreenHeader(
        title:'COLLECTION',
        baybayin:'ᜆᜒᜉᜓᜈ᜔',
        actions:[if (kDebugMode) TextButton.icon(
          onPressed:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const TrayScreen(testTray:true))),
          icon:const Icon(Icons.back_hand_outlined,size:18),
          label:const Text("DEV'S TRAY",style:TextStyle(fontWeight:FontWeight.w900)),
        ),const SizedBox(width:6)],
      ),
      bottomNavigationBar:_CollectionBottomNav(
        onAccount:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const AccountScreen())),
        onTray:()=>Navigator.pushReplacement(context,MaterialPageRoute(builder:(_)=>const TrayScreen(testTray:false))),
        onSettings:()=>Navigator.push(context,MaterialPageRoute(builder:(_)=>const SettingsScreen())),
      ),
      body:MythicBackdrop(child:AnimatedBuilder(animation:state,builder:(context,_){
        final entries = state.inventory.entries.where((entry) {
          if (_filter == _CollectionFilter.beings) {
            return entry.key.startsWith('being:');
          }
          if (_filter == _CollectionFilter.traps) return entry.key.startsWith('trap:');
          if (_filter == _CollectionFilter.power) return entry.key.startsWith('power:');
          return true;
        }).toList();
        return PisonetResponsiveBuilder(builder:(context,spec){
          final columns = switch(spec.layout) {
            PisonetLayoutClass.smallPhone || PisonetLayoutClass.phone => 2,
            PisonetLayoutClass.largePhone => 3,
            PisonetLayoutClass.tabletPortrait => 4,
            PisonetLayoutClass.compactLandscape => 5,
            PisonetLayoutClass.tabletLandscape => 6,
            PisonetLayoutClass.wideLandscape => 7,
          };
          final coinSize = spec.isPhone ? 108.0 : (spec.layout == PisonetLayoutClass.tabletPortrait ? 118.0 : 104.0);
          final textScale=(MediaQuery.textScalerOf(context).scale(12)/12).clamp(1.0,1.5).toDouble();
          final coinLabelAllowance=(textScale-1)*40;
          return Padding(
          padding:EdgeInsets.all(spec.pagePadding),
          child:Column(crossAxisAlignment:CrossAxisAlignment.start,children:[
            OrnateFrame(padding:const EdgeInsets.all(10),child:Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                ChoiceChip(
                  label: const Text('ALL'),
                  selected: _filter == _CollectionFilter.all,
                  onSelected: (_) => setState(() => _filter = _CollectionFilter.all),
                ),
                ChoiceChip(
                  label: const Text('BEINGS'),
                  selected: _filter == _CollectionFilter.beings,
                  onSelected: (_) => setState(() => _filter = _CollectionFilter.beings),
                ),
                ChoiceChip(
                  label: const Text('TRAPS'),
                  selected: _filter == _CollectionFilter.traps,
                  onSelected: (_) => setState(() => _filter = _CollectionFilter.traps),
                ),
                ChoiceChip(
                  label: const Text('POWER'),
                  selected: _filter == _CollectionFilter.power,
                  onSelected: (_) => setState(() => _filter = _CollectionFilter.power),
                ),
              ],
            )),
            const SizedBox(height:18),
            Text('YOUR COINS',style:TextStyle(color:p.ink,fontWeight:FontWeight.w900,fontSize:18)),
            const SizedBox(height:6),
            Text('Collected Coins only',style:TextStyle(color:p.muted)),
            const SizedBox(height:20),
            Expanded(child:entries.isEmpty
              ? const MythicEmptyState(title:'NO COINS FOUND',message:'Try another Collection filter.',icon:Icons.toll_outlined)
              :GridView.builder(
              key:PageStorageKey<String>('collection-grid-${_filter.name}'),
              gridDelegate:SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount:columns,mainAxisExtent:coinSize+54+coinLabelAllowance,crossAxisSpacing:12,mainAxisSpacing:16),
              itemCount:entries.length,
              itemBuilder:(context,i){
                final e=entries[i];
                return FlatCoin(coinKey:e.key,name:_name(e.key),quantity:e.value,
                  size:coinSize,onTap:()=>_open(context,e.key),onLongPress:()=>_quick(context,e.key));
              },
            )),
          ]),
        );});
      })),
    ));
  }
}

class _CollectionCoinActionRing extends StatelessWidget {
  const _CollectionCoinActionRing({
    required this.coinKey,
    required this.name,
    required this.owned,
    required this.inTray,
    required this.canAddOne,
    required this.canAddTwo,
    required this.onDetails,
    required this.onAddOne,
    required this.onAddTwo,
  });

  final String coinKey;
  final String name;
  final int owned;
  final int inTray;
  final bool canAddOne;
  final bool canAddTwo;
  final VoidCallback onDetails;
  final VoidCallback onAddOne;
  final VoidCallback onAddTwo;

  @override
  Widget build(BuildContext context) {
    final phone=MediaQuery.sizeOf(context).shortestSide<600;
    final coinSize=phone?132.0:158.0;
    final ringSize=phone?310.0:360.0;
    return Material(
      type:MaterialType.transparency,
      child:Semantics(
        label:'$name Coin Action Ring. Owned $owned. In Battle Tray $inTray.',
        child:SizedBox(
          width:ringSize,
          height:ringSize,
          child:Stack(alignment:Alignment.center,children:[
            Column(mainAxisSize:MainAxisSize.min,children:[
              DepthCoinArt(
                coinKey:coinKey,
                size:coinSize,
                child:CoinArt(coinKey: coinKey),
              ),
              const SizedBox(height:7),
              Text(name.toUpperCase(),style:const TextStyle(fontFamily:'Cinzel',color:MythicColors.ink,fontWeight:FontWeight.w800)),
              Text('OWNED ×$owned · IN TRAY ×$inTray',style:const TextStyle(color:MythicColors.muted,fontSize:10,fontWeight:FontWeight.w700)),
            ]),
            Align(alignment:const Alignment(-.92,-.05),child:_CollectionRingAction(icon:Icons.info_outline,label:'DETAILS',onTap:onDetails)),
            Align(alignment:const Alignment(.92,-.05),child:_CollectionRingAction(icon:Icons.add,label:'ADD 1',onTap:canAddOne?onAddOne:null)),
            Align(alignment:const Alignment(0,.97),child:_CollectionRingAction(icon:Icons.exposure_plus_2,label:'ADD 2',onTap:canAddTwo?onAddTwo:null)),
          ]),
        ),
      ),
    );
  }
}

class _CollectionRingAction extends StatelessWidget {
  const _CollectionRingAction({required this.icon,required this.label,required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final enabled=onTap!=null;
    final color=enabled?MythicColors.brassBright:MythicColors.muted.withValues(alpha:.45);
    return Semantics(
      button:true,
      enabled:enabled,
      label:label,
      child:Material(
        color:const Color(0xFF09171D),
        elevation:enabled?10:2,
        shadowColor:const Color(0xCC000000),
        shape:CircleBorder(side:BorderSide(color:color,width:1.5)),
        child:InkWell(
          customBorder:const CircleBorder(),
          onTap:onTap,
          splashColor:color.withValues(alpha:.18),
          child:SizedBox(width:68,height:68,child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[
            Icon(icon,color:color,size:23),
            const SizedBox(height:2),
            Text(label,style:TextStyle(color:color,fontSize:8,fontWeight:FontWeight.w900)),
          ])),
        ),
      ),
    );
  }
}


class _CollectionBottomNav extends StatelessWidget {
  const _CollectionBottomNav({required this.onAccount,required this.onTray,required this.onSettings});
  final VoidCallback onAccount,onTray,onSettings;
  @override Widget build(BuildContext context){
    final p=paletteFor(AppStateScope.of(context).design);
    final textScale=(MediaQuery.textScalerOf(context).scale(9)/9).clamp(1.0,1.5).toDouble();
    Widget item(IconData icon,String text,VoidCallback tap,{bool active=false})=>Expanded(child:InkWell(onTap:tap,child:Container(
      margin:const EdgeInsets.symmetric(horizontal:6,vertical:5),
      decoration:active?BoxDecoration(color:p.primary.withValues(alpha:.10),borderRadius:BorderRadius.circular(14),border:Border.all(color:p.primary.withValues(alpha:.55))):null,
      child:Column(mainAxisAlignment:MainAxisAlignment.center,children:[Icon(icon,size:text=='TRAY'?27:24,color:active?p.primary:p.muted),const SizedBox(height:2),Text(text,style:TextStyle(fontSize:9,fontWeight:FontWeight.w900,color:active?p.primary:p.muted))]),
    )));
    final compact=MediaQuery.orientationOf(context)==Orientation.landscape;
    final navHeight=(compact?54.0:70.0)+(textScale-1)*36;
    return SafeArea(top:false,child:Container(height:navHeight,decoration:const BoxDecoration(color:MythicColors.surface,border:Border(top:BorderSide(color:MythicColors.border))),child:Row(children:[item(Icons.person_outline,'ACCOUNT',onAccount),item(Icons.back_hand_outlined,'BATTLE TRAY',onTray,active:true),item(Icons.settings_outlined,'SETTING',onSettings)])));
  }
}

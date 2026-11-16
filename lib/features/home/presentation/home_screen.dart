import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/orientation_policy.dart';
import '../../../app/pisonet_ui_architecture.dart';
import 'approved_screens.dart';
import 'play_screen.dart';
import 'settings_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});
  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => OrientationPolicy.applyMenuPolicy());
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        body: MythicBackdrop(
          child: SafeArea(
            child: PisonetResponsiveBuilder(builder: (context, spec) {
              final landscape = spec.isLandscape;
              final compact = spec.layout == PisonetLayoutClass.smallPhone || spec.layout == PisonetLayoutClass.compactLandscape;
              final panels = _homePanels(context, compact: compact);
              if (!landscape) {
                return Center(child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 620),
                  child: SingleChildScrollView(
                  padding: EdgeInsets.fromLTRB(spec.pagePadding, spec.pagePadding, spec.pagePadding, 28),
                  child: Column(children: [
                    const PisonetBrand(compact: true),
                    SizedBox(height: spec.layout == PisonetLayoutClass.tabletPortrait ? 34 : 24),
                    GridView.count(
                      crossAxisCount: 2,
                      childAspectRatio: spec.layout == PisonetLayoutClass.tabletPortrait ? .78 : .68,
                      mainAxisSpacing: spec.gap,
                      crossAxisSpacing: spec.gap,
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      children: panels,
                    ),
                    const SizedBox(height: 18),
                    const _HomeFooter(),
                  ]),
                )));
              }
              return Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 1380),
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: spec.pagePadding, vertical: compact ? 14 : 28),
                    child: Column(children: [
                      PisonetBrand(compact: compact),
                      SizedBox(height: compact ? 16 : 28),
                      Expanded(
                        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                          for (var i = 0; i < panels.length; i++) ...[
                            Expanded(child: panels[i]),
                            if (i != panels.length - 1) SizedBox(width: compact ? 10 : 18),
                          ],
                        ]),
                      ),
                      SizedBox(height: compact ? 10 : 16),
                      const _HomeFooter(),
                    ]),
                  ),
                ),
              );
            }),
          ),
        ),
      );

  List<Widget> _homePanels(BuildContext context, {required bool compact}) => [
        IllustratedDestinationPanel(key: const ValueKey('home-play'), imageAsset: 'assets/ui/mockup_graphics/home/play.jpg', title: 'PLAY', subtitle: 'Choose Dula, Suroy or guided play', compact: compact, onTap: () => _open(context, const PlayScreen())),
        IllustratedDestinationPanel(key: const ValueKey('home-account'), imageAsset: 'assets/ui/mockup_graphics/home/account.jpg', title: 'ACCOUNT', subtitle: 'Identity, rank and records', compact: compact, onTap: () => _open(context, const AccountScreen())),
        IllustratedDestinationPanel(key: const ValueKey('home-battle-tray'), imageAsset: 'assets/ui/mockup_graphics/home/battle_tray.jpg', title: 'BATTLE TRAY', subtitle: 'Coins and summoning device', compact: compact, onTap: () => _open(context, const BattleTrayHubScreen())),
        IllustratedDestinationPanel(key: const ValueKey('home-setting'), imageAsset: 'assets/ui/mockup_graphics/home/setting.jpg', title: 'SETTING', subtitle: 'Audio, controls and accessibility', compact: compact, onTap: () => _open(context, const SettingsScreen())),
      ];

  void _open(BuildContext context, Widget page) => Navigator.push(context, MaterialPageRoute(builder: (_) => page));
}

class _HomeFooter extends StatelessWidget {
  const _HomeFooter();
  @override
  Widget build(BuildContext context) => const Row(mainAxisAlignment: MainAxisAlignment.center, children: [
        Icon(Icons.circle, color: MythicColors.success, size: 7),
        SizedBox(width: 8),
        Text('LOCAL ADVENTURE READY', style: TextStyle(color: MythicColors.muted, fontSize: 9, letterSpacing: 1.8, fontWeight: FontWeight.w700)),
      ]);
}

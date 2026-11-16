import 'package:flutter/foundation.dart';
import '../domain/dev_tray_rules.dart';
import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import '../../../app/app_state.dart';
import '../../../app/accessibility_text.dart';
import '../../../app/ui_sfx.dart';
import '../../../app/pisonet_ui_architecture.dart';
import '../../coins/presentation/collection_screen.dart';
import 'play_screen.dart' show TrayScreen;
import 'tutorial_tray_screen.dart';
import '../../dula/domain/pisonet_court_services.dart';
import '../../dula/domain/hex_engagement_rules.dart';
import '../../dula/local/local_dula_lobby_screen.dart';
import '../../dula/presentation/b1_forest_terrain_prototype_screen.dart';
import '../../dula/presentation/b2_35_gameplay_migration_lab_screen.dart';
import '../../dula/ai/dula_ai_state.dart';
import '../../suroy/presentation/suroy_endgame_court_screen.dart';
import '../../suroy/presentation/suroy_endgame_qa_launcher.dart';
import '../../suroy/presentation/suroy_story_mode_entry.dart';
import '../../suroy/data/suroy_persistence_repository.dart';
import '../../suroy/domain/suroy_campaign_state.dart';
import '../../suroy/presentation/suroy_free_mode_entry.dart';
import '../../suroy/presentation/suroy_ui.dart';
import '../../suroy/presentation/suroy_adventure_hex_map_screen.dart';
import '../../suroy/tray/presentation/suroy_tray_editor_screen.dart';

void openPage(BuildContext context, Widget page) => Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => page),
    );

const _accountArtworkAssets = <String, String>{
  'avatar': 'assets/ui/mockup_graphics/account/account_avatar.png',
  'rank': 'assets/ui/mockup_graphics/account/rank_emblem.png',
  'profile': 'assets/ui/mockup_graphics/account/profile_emblem.png',
  'record': 'assets/ui/mockup_graphics/account/record_emblem.png',
  'achievements': 'assets/ui/mockup_graphics/account/achievements_emblem.png',
  'manage': 'assets/ui/mockup_graphics/account/manage_emblem.png',
  'cloud': 'assets/ui/mockup_graphics/account/cloud_emblem.png',
};

class _AccountArtwork extends StatelessWidget {
  const _AccountArtwork({required this.assetKey, required this.size, required this.fallback, this.semanticLabel});
  final String assetKey;
  final double size;
  final IconData fallback;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final fallbackWidget = Icon(fallback, color: MythicColors.brassBright, size: size * .62);
    return Semantics(
      image: true,
      label: semanticLabel ?? '$assetKey account emblem',
      child: ExcludeSemantics(
        child: SizedBox.square(
          dimension: size,
          child: Image.asset(
            _accountArtworkAssets[assetKey]!,
            fit: BoxFit.contain,
            filterQuality: FilterQuality.high,
            errorBuilder: (context, error, stackTrace) => Center(child: fallbackWidget),
          ),
        ),
      ),
    );
  }
}
class AccountScreen extends StatelessWidget {
  const AccountScreen({
    super.key,
    this.playerName = 'LOCAL PLAYER',
    this.playerId = '0000-0000',
    this.avatar,
  });
  final String playerName;
  final String playerId;
  final ImageProvider? avatar;

  @override
  Widget build(BuildContext context) {
    final size = MediaQuery.sizeOf(context);
    final spec = PisonetResponsiveSpec.fromConstraints(BoxConstraints.tight(size));
    final landscape = spec.isLandscape;
    final identity = _AccountIdentity(
      playerName: playerName,
      playerId: playerId,
      avatar: avatar,
      compact: spec.isPhone,
    );
    const rank = _AccountRankCard();
    return Scaffold(
      appBar: const PisonetScreenHeader(title: 'ACCOUNT', baybayin: 'ᜀᜃᜂᜈ᜔'),
      body: MythicBackdrop(
        child: MythicPageBody(
          maxWidth: 1120,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (landscape)
              Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(flex: 3, child: identity),
                SizedBox(width: spec.gap),
                const Expanded(flex: 2, child: rank),
              ])
            else
              Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [identity, SizedBox(height: spec.gap), rank]),
            SizedBox(height: spec.gap),
            GridView.count(
              crossAxisCount: landscape ? 4 : 2,
              childAspectRatio: landscape ? 1.38 : (spec.layout == PisonetLayoutClass.tabletPortrait ? 1.45 : 1.12),
              mainAxisSpacing: spec.gap,
              crossAxisSpacing: spec.gap,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              children: [
                _AccountDestination(assetKey: 'profile', fallback: Icons.person_outline, label: 'PLAYER PROFILE', onTap: () => openPage(context, const AccountAccessScreen())),
                _AccountDestination(assetKey: 'record', fallback: Icons.sports_martial_arts, label: 'DULA RECORD', onTap: () => openPage(context, const DulaRecordScreen())),
                _AccountDestination(assetKey: 'achievements', fallback: Icons.emoji_events_outlined, label: 'ACHIEVEMENTS', onTap: () => openPage(context, const AchievementsScreen())),
                _AccountDestination(assetKey: 'manage', fallback: Icons.settings_outlined, label: 'MANAGE ACCOUNT', onTap: () => openPage(context, const ManageAccountScreen())),
              ],
            ),
            SizedBox(height: spec.gap),
            const _DulaRecordStrip(),
          ]),
        ),
      ),
    );
  }
}

class _AccountOrnatePanel extends StatelessWidget {
  const _AccountOrnatePanel({required this.child, this.padding = const EdgeInsets.all(16)});
  final Widget child;
  final EdgeInsets padding;
  @override
  Widget build(BuildContext context) => Container(
        decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight, colors: [Color(0xFF12242C), Color(0xFF071116)]),
          border: Border.all(color: MythicColors.brass, width: 1.2),
          boxShadow: const [BoxShadow(color: Color(0x99000000), blurRadius: 16, offset: Offset(0, 7))],
        ),
        padding: const EdgeInsets.all(4),
        child: Container(
          padding: padding,
          decoration: BoxDecoration(border: Border.all(color: const Color(0x786E532D))),
          child: child,
        ),
      );
}

class _AccountIdentity extends StatelessWidget {
  const _AccountIdentity({required this.playerName, required this.playerId, required this.avatar, required this.compact});
  final String playerName;
  final String playerId;
  final ImageProvider? avatar;
  final bool compact;

  @override
  Widget build(BuildContext context) => _AccountOrnatePanel(
        child: Row(children: [
          avatar != null
              ? PlayerMedallion(avatar: avatar, initials: _initials(playerName), size: compact ? 82 : 112)
              : _AccountArtwork(assetKey: 'avatar', size: compact ? 82 : 112, fallback: Icons.person_outline, semanticLabel: 'Anonymous local player portrait'),
          SizedBox(width: compact ? 12 : 18),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(playerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontFamily: 'Cinzel', fontSize: compact ? 18 : 23, fontWeight: FontWeight.w700)),
            const SizedBox(height: 7),
            Text('PLAYER ID $playerId', maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: MythicColors.muted, letterSpacing: 1.4)),
            const SizedBox(height: 7),
            const Text('LOCAL ADVENTURE', style: TextStyle(color: MythicColors.brassBright, fontSize: 10, letterSpacing: 1.7)),
          ])),
        ]),
      );

  static String _initials(String name) {
    final words = name.trim().split(RegExp(r'\s+')).where((word) => word.isNotEmpty).take(2);
    return words.map((word) => word[0].toUpperCase()).join();
  }
}

class _AccountRankCard extends StatelessWidget {
  const _AccountRankCard();
  @override
  Widget build(BuildContext context) => _AccountOrnatePanel(child: Column(children: [
        const _AccountArtwork(assetKey: 'rank', size: 48, fallback: Icons.workspace_premium_outlined, semanticLabel: 'Current rank emblem'),
        const SizedBox(height: 5),
        const Text('CURRENT RANK', style: TextStyle(color: MythicColors.muted, letterSpacing: 1.3)),
        const Text('UNRANKED', style: TextStyle(fontFamily: 'Cinzel', fontSize: 25, color: MythicColors.brassBright)),
        const SizedBox(height: 8),
        OutlinedButton(onPressed: () => openPage(context, const RankSeasonScreen()), child: const Text('VIEW RANK')),
      ]));
}

class _AccountDestination extends StatelessWidget {
  const _AccountDestination({required this.assetKey, required this.fallback, required this.label, required this.onTap});
  final String assetKey;
  final IconData fallback;
  final String label;
  final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => InkWell(onTap: () { UiSfx.instance.tap(); onTap(); }, child: _AccountOrnatePanel(padding: const EdgeInsets.all(10), child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [_AccountArtwork(assetKey: assetKey, size: 58, fallback: fallback, semanticLabel: '$label emblem'), const SizedBox(height: 8), Text(label, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700))])));
}

class _DulaRecordStrip extends StatelessWidget {
  const _DulaRecordStrip();
  @override
  Widget build(BuildContext context) {
    const items = [('RANKED', Icons.workspace_premium_outlined), ('UNRANKED', Icons.shield_outlined), ('DIRECT', Icons.sports_martial_arts), ('LOCAL / WI-FI', Icons.wifi), ('VS AI', Icons.psychology_outlined)];
    return _AccountOrnatePanel(padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 5), child: Row(children: [
      for (var i = 0; i < items.length; i++) ...[
        Expanded(child: Column(children: [Icon(items[i].$2, color: MythicColors.brass, size: 22), const SizedBox(height: 5), Text(items[i].$1, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted, fontSize: 9)), const Text('0', style: TextStyle(fontFamily: 'Cinzel', fontSize: 21, color: MythicColors.brassBright))])),
        if (i != items.length - 1) const SizedBox(height: 55, child: VerticalDivider(color: Color(0x6E6E532D))),
      ],
    ]));
  }
}

class AccountAccessScreen extends StatelessWidget {
  const AccountAccessScreen({super.key});
  @override Widget build(BuildContext context) => PisonetScreenScaffold(
    title: 'ACCOUNT REQUIRED',
    baybayin: 'ᜃᜁᜎᜅᜈ᜔',
    body: PisonetResponsiveBuilder(builder: (context, spec) {
      final emblem = OrnateFrame(child: SizedBox(height: spec.isPhone ? 150 : 250, child: Center(child: Stack(alignment: Alignment.center, children: [
        _AccountArtwork(assetKey: 'profile', size: spec.isPhone ? 126 : 196, fallback: Icons.explore_outlined, semanticLabel: 'Account access emblem'),
      ]))));
      final details = OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        const Text('SIGN IN TO USE ONLINE DULA', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 12),
        const Text('An account is required for Ranked play, online records, leaderboards and cloud sync.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, height: 1.5)),
        const SizedBox(height: 9),
        const Text('Your local Collection, Battle Tray and Suroy progress will be preserved.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, height: 1.5)),
        const SizedBox(height: 18),
        PisonetOrnateButton(label: 'SIGN IN', icon: Icons.login, primary: true, onPressed: () => _accountForm(context, 'SIGN IN')),
        const SizedBox(height: 9),
        PisonetOrnateButton(label: 'CREATE ACCOUNT', icon: Icons.person_add_alt_1, onPressed: () => _accountForm(context, 'CREATE ACCOUNT')),
        const SizedBox(height: 9),
        PisonetOrnateButton(label: 'NOT NOW', onPressed: () => Navigator.pop(context)),
        const SizedBox(height: 8),
        Wrap(alignment: WrapAlignment.center, children: [TextButton(onPressed: () => openPage(context, const LegalReaderScreen(title: 'TERMS OF SERVICE')), child: const Text('TERMS')), TextButton(onPressed: () => openPage(context, const LegalReaderScreen(title: 'PRIVACY POLICY')), child: const Text('PRIVACY'))]),
      ]));
      return MythicPageBody(maxWidth: 940, child: spec.isLandscape ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: emblem), SizedBox(width: spec.gap), Expanded(child: details)]) : Column(children: [emblem, SizedBox(height: spec.gap), details]));
    }),
  );

  void _accountForm(BuildContext context, String title) => openPage(context, AccountFormScreen(mode: title));
}

class ManageAccountScreen extends StatelessWidget {
  const ManageAccountScreen({
    super.key,
    this.playerName = 'LOCAL PLAYER',
    this.playerId = '0000-0000',
  });

  final String playerName;
  final String playerId;

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: const PisonetScreenHeader(
          title: 'MANAGE ACCOUNT',
          baybayin: '\u1709\u1705\u1710\u1712\u170F',
        ),
        body: MythicBackdrop(
          child: PisonetResponsiveBuilder(builder: (context, spec) {
          final identity = OrnateFrame(
            child: Row(children: [
              _AccountArtwork(assetKey: 'avatar', size: spec.isPhone ? 64 : 84, fallback: Icons.person_outline, semanticLabel: 'Anonymous local player portrait'),
              const SizedBox(width: 16),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Text(playerName, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 19, fontWeight: FontWeight.w700)),
                  const SizedBox(height: 5),
                  Text('PLAYER ID $playerId', style: const TextStyle(color: MythicColors.muted, letterSpacing: 1.1)),
                  const SizedBox(height: 5),
                  const Text('LOCAL ADVENTURE', style: TextStyle(color: MythicColors.brassBright, fontSize: 10, letterSpacing: 1.5)),
                ]),
              ),
            ]),
          );

          final sync = OrnateFrame(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              const Row(children: [
                _AccountArtwork(assetKey: 'cloud', size: 34, fallback: Icons.cloud_sync_outlined, semanticLabel: 'Cloud sync emblem'),
                SizedBox(width: 10),
                Expanded(child: Text('PROGRESS & CLOUD', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700))),
                StatusBadge(label: 'ACCOUNT REQUIRED'),
              ]),
              const SizedBox(height: 12),
              const Text('Link this device to preserve local Collection, Battle Tray, and Suroy progress.', style: TextStyle(color: MythicColors.muted, height: 1.4)),
              const SizedBox(height: 14),
              PisonetOrnateButton(label: 'LINK LOCAL PROGRESS', icon: Icons.link, primary: true, onPressed: () => openPage(context, const AccountAccessScreen())),
              const SizedBox(height: 9),
              PisonetOrnateButton(label: 'CLOUD SYNC', icon: Icons.cloud_sync_outlined, onPressed: () => openPage(context, const AccountAccessScreen())),
            ]),
          );

          final information = OrnateFrame(
            padding: EdgeInsets.zero,
            child: Column(children: [
              _ManageAccountRow(icon: Icons.shield_outlined, title: 'PRIVACY POLICY', onTap: () => openPage(context, const LegalReaderScreen(title: 'PRIVACY POLICY'))),
              _ManageAccountRow(icon: Icons.description_outlined, title: 'TERMS OF SERVICE', onTap: () => openPage(context, const LegalReaderScreen(title: 'TERMS OF SERVICE'))),
              _ManageAccountRow(icon: Icons.download_outlined, title: 'REQUEST YOUR DATA', subtitle: 'Available after signing in', onTap: () => openPage(context, const AccountAccessScreen())),
            ]),
          );

          final accountActions = Column(children: [
            OrnateFrame(
              padding: EdgeInsets.zero,
              child: _ManageAccountRow(
                icon: Icons.logout,
                title: 'SIGN OUT',
                subtitle: 'Local play will remain available',
                onTap: () => confirmAction(context, title: 'SIGN OUT?', message: 'Local play will remain available.', confirm: 'SIGN OUT'),
              ),
            ),
            SizedBox(height: spec.gap),
            Container(
              decoration: BoxDecoration(border: Border.all(color: const Color(0xFF9E493C), width: 1.2), color: const Color(0x221E0707)),
              child: _ManageAccountRow(
                icon: Icons.delete_outline,
                title: 'DELETE ACCOUNT',
                subtitle: 'Identity confirmation required; this cannot be undone',
                destructive: true,
                onTap: () => confirmAction(context, title: 'DELETE ACCOUNT?', message: 'This action requires identity verification and cannot be undone.', confirm: 'DELETE', destructive: true),
              ),
            ),
          ]);

          return MythicPageBody(
            maxWidth: 1040,
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              if (spec.isLandscape)
                Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  Expanded(child: identity),
                  SizedBox(width: spec.gap),
                  Expanded(child: sync),
                ])
              else ...[
                identity,
                SizedBox(height: spec.gap),
                sync,
              ],
              SizedBox(height: spec.gap),
              information,
              SizedBox(height: spec.gap),
              accountActions,
            ]),
          );
          }),
        ),
      );
}

class _ManageAccountRow extends StatelessWidget {
  const _ManageAccountRow({
    required this.icon,
    required this.title,
    required this.onTap,
    this.subtitle,
    this.destructive = false,
  });

  final IconData icon;
  final String title;
  final String? subtitle;
  final VoidCallback onTap;
  final bool destructive;

  @override
  Widget build(BuildContext context) {
    final accent = destructive ? const Color(0xFFE06A57) : MythicColors.brassBright;
    return InkWell(
      onTap: () {
        UiSfx.instance.tap();
        onTap();
      },
      child: Container(
        constraints: const BoxConstraints(minHeight: 66),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        decoration: const BoxDecoration(border: Border(bottom: BorderSide(color: Color(0x536E532D)))),
        child: Row(children: [
          Icon(icon, color: accent, size: 24),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
            Text(title, style: TextStyle(fontFamily: 'Cinzel', color: accent, fontWeight: FontWeight.w700)),
            if (subtitle != null) ...[
              const SizedBox(height: 4),
              Text(subtitle!, style: const TextStyle(color: MythicColors.muted, fontSize: 11)),
            ],
          ])),
          Icon(Icons.chevron_right, color: accent, size: 20),
        ]),
      ),
    );
  }
}
const _summoningDeviceAssets = <String, String>{
  'Angkol Sling Bag': 'assets/ui/summoning_devices/angkol_heirloom.png',
  'Angkol Field Bag': 'assets/ui/summoning_devices/angkol_balete_guardian.png',
  'Angkol Night Hunter': 'assets/ui/summoning_devices/angkol_night_hunter.png',
  'Bisig Brass': 'assets/ui/gauntlets/tribal_gilded.png',
  'Bisig Forest': 'assets/ui/gauntlets/tribal_woven.png',
  'Bisig Night': 'assets/ui/gauntlets/tribal_steel.png',
};

class _SummoningDeviceArtwork extends StatelessWidget {
  const _SummoningDeviceArtwork({required this.name, required this.width, required this.height});
  final String name;
  final double width;
  final double height;
  @override Widget build(BuildContext context) {
    final path = _summoningDeviceAssets[name];
    final fallback = Icon(name.startsWith('Bisig') ? Icons.back_hand_outlined : Icons.business_center_outlined, color: MythicColors.brassBright, size: height * .56);
    if (path == null) return Semantics(image: true, label: '$name cosmetic summoning device', child: ExcludeSemantics(child: SizedBox(width: width, height: height, child: Center(child: fallback))));
    return Semantics(image: true, label: '$name cosmetic summoning device', child: ExcludeSemantics(child: SizedBox(width: width, height: height, child: Image.asset(path, fit: BoxFit.contain, filterQuality: FilterQuality.high, errorBuilder: (context, error, stackTrace) => Center(child: fallback)))));
  }
}

class SummoningDeviceArtwork extends StatelessWidget {
  const SummoningDeviceArtwork({super.key, required this.name, required this.width, required this.height});
  final String name;
  final double width;
  final double height;

  @override
  Widget build(BuildContext context) => _SummoningDeviceArtwork(
        name: name,
        width: width,
        height: height,
      );
}

class BattleTrayHubScreen extends StatelessWidget {
  const BattleTrayHubScreen({super.key});
  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final size = MediaQuery.sizeOf(context);
    final spec = PisonetResponsiveSpec.fromConstraints(BoxConstraints.tight(size));
    final landscape = spec.isLandscape;
    final devicePanel = OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      Row(children: [
        _SummoningDeviceArtwork(name: state.equippedSummoningDevice, width: 82, height: 68),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('SUMMONING DEVICE', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w800)),
          const SizedBox(height: 5),
          Text(state.equippedSummoningDevice.toUpperCase(), style: const TextStyle(color: MythicColors.muted)),
        ])),
        const StatusBadge(label: 'EQUIPPED', icon: Icons.check_circle_outline),
      ]),
      const SizedBox(height: 14),
      Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
        decoration: BoxDecoration(border: Border.all(color: MythicColors.brass.withValues(alpha: .75)), color: MythicColors.brass.withValues(alpha: .1)),
        child: const Row(children: [
          Icon(Icons.auto_awesome_outlined, color: MythicColors.brass, size: 16),
          SizedBox(width: 8),
          Expanded(child: Text('COSMETIC ONLY · NO GAMEPLAY EFFECT', style: TextStyle(color: MythicColors.brass, fontSize: 10, letterSpacing: 1.1, fontWeight: FontWeight.w800))),
        ]),
      ),
      const SizedBox(height: 12),
      PisonetOrnateButton(label: 'CHANGE DEVICE', icon: Icons.swap_horiz, onPressed: () => openPage(context, const SummoningDeviceScreen())),
    ]));
    final trayPanel = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OrnateCard(onTap: () => openPage(context, const TrayScreen(testTray: false)), child: Row(children: [
        const Icon(Icons.view_carousel_outlined, color: MythicColors.brassBright, size: 32),
        const SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('OPEN ${state.selectedTrayCapacity}-COIN CAROUSEL', style: const TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w700)),
          Text('${state.battleTrayFormat.label} · Select, replace and inspect Coins', style: const TextStyle(color: MythicColors.muted)),
        ])),
        const Icon(Icons.chevron_right, color: MythicColors.brassBright),
      ])),
      SizedBox(height: spec.gap),
      OrnateCard(onTap: () => openPage(context, const CollectionScreen()), child: const Row(children: [
        Icon(Icons.collections_bookmark_outlined, color: MythicColors.brassBright, size: 32),
        SizedBox(width: 14),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text('COLLECTION', style: TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w700)),
          Text('Owned Coins', style: TextStyle(color: MythicColors.muted)),
        ])),
        Icon(Icons.chevron_right, color: MythicColors.brassBright),
      ])),
      SizedBox(height: spec.gap),
      OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Text('TRAY CHECK', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w800)),
        const SizedBox(height: 12),
        ValidationRow(label: '${state.trayCount} / ${state.selectedTrayCapacity} COINS · ${state.battleTrayFormat.label}',valid:state.trayCount==state.selectedTrayCapacity),
        ValidationRow(label: 'AT LEAST 1 BEING COIN',valid:state.hasBeingCoin),
        ValidationRow(label: 'SUMMONING DEVICE EQUIPPED',valid:state.equippedSummoningDevice.isNotEmpty),
        ValidationRow(label: 'COLLECTION OWNERSHIP VERIFIED',valid:state.collectionOwnershipVerified),
        ValidationRow(label: 'RANKED ELIGIBLE',valid:state.isActiveTrayComplete && state.battleTrayFormat==BattleTrayFormat.full12),
      ])),
    ]);
    return Scaffold(
        appBar: const PisonetScreenHeader(title: 'BATTLE TRAY', baybayin: 'ᜎᜄ᜔ᜎᜄᜈ᜔'),
        body: MythicBackdrop(child: MythicPageBody(
          maxWidth: 1120,
          child: landscape
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 5, child: devicePanel), SizedBox(width: spec.gap), Expanded(flex: 6, child: trayPanel)])
              : Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [devicePanel, SizedBox(height: spec.gap), trayPanel]),
        )),
      );
  }
}

class ValidationRow extends StatelessWidget {
  const ValidationRow({super.key, required this.label, this.valid=true});
  final String label;
  final bool valid;
  @override
  Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 5), child: Row(children: [Icon(valid?Icons.check_circle_outline:Icons.error_outline, color: valid?MythicColors.success:MythicColors.warning, size: 19), const SizedBox(width: 10), Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700)))]));
}

class SummoningDeviceScreen extends StatefulWidget {
  const SummoningDeviceScreen({super.key});
  @override
  State<SummoningDeviceScreen> createState() => _SummoningDeviceScreenState();
}
class _SummoningDeviceScreenState extends State<SummoningDeviceScreen> {
  static const devices = ['Angkol Sling Bag', 'Angkol Field Bag', 'Angkol Night Hunter', 'Bisig Brass', 'Bisig Forest', 'Bisig Night'];
  @override
  Widget build(BuildContext context) {
    final state = AppStateScope.of(context);
    final selected = state.equippedSummoningDevice;
    return Scaffold(
    appBar: const PisonetScreenHeader(title: 'SUMMONING DEVICES', baybayin: 'ᜆᜏᜄᜈ᜔'),
    body: MythicBackdrop(child: MythicPageBody(maxWidth: 1000, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      OrnateFrame(child: LayoutBuilder(builder: (context, constraints) {
        final compactHeader = constraints.maxWidth < 430;
        if (compactHeader) {
          return Column(children: [
            _SummoningDeviceArtwork(name: selected, width: 170, height: 104),
            const SizedBox(height: 8),
            const Text('ACTIVE SUMMONING DEVICE', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, letterSpacing: 1.1)),
            const SizedBox(height: 5),
            Text(selected.toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20)),
            const SizedBox(height: 10),
            const StatusBadge(label: 'COSMETIC', icon: Icons.auto_awesome_outlined),
          ]);
        }
        return Row(children: [
          _SummoningDeviceArtwork(name: selected, width: 116, height: 82),
          const SizedBox(width: 14),
          Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            const Text('ACTIVE SUMMONING DEVICE', style: TextStyle(color: MythicColors.muted, letterSpacing: 1.1)),
            const SizedBox(height: 5),
            Text(selected.toUpperCase(), style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20)),
          ])),
          const StatusBadge(label: 'COSMETIC', icon: Icons.auto_awesome_outlined),
        ]);
      })),
      const SizedBox(height: 14),
      const Text('Equip one Bisig Device or Angkol Bag. Devices never change ALN, Coin legality, tray capacity, rank, or gameplay.', style: TextStyle(color: MythicColors.muted)),
      const SizedBox(height: 16),
      LayoutBuilder(builder: (context, c) {
        final columns = c.maxWidth >= 850 ? 3 : 2;
        return GridView.count(
          crossAxisCount: columns,
          childAspectRatio: c.maxWidth < 480 ? 1.05 : 1.35,
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          children: [for (final name in devices)
            OrnateCard(
              selected: name == selected,
              semanticLabel: '$name, ${name == selected ? 'equipped' : 'owned'}, cosmetic summoning device',
              onTap: () => state.equipSummoningDevice(name),
              child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                Expanded(child: _SummoningDeviceArtwork(name: name, width: double.infinity, height: 120)),
                const SizedBox(height: 7),
                Text(name.toUpperCase(), textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', fontWeight: FontWeight.w700)),
                const SizedBox(height: 6),
                Text(name == selected ? 'EQUIPPED' : 'OWNED', style: TextStyle(color: name == selected ? MythicColors.success : MythicColors.muted, fontSize: 10, letterSpacing: 1.1)),
              ]),
            ),
          ],
        );
      }),
    ]))),
  );
  }
}

class DulaModeScreen extends StatelessWidget {
  const DulaModeScreen({super.key});
  @override
  Widget build(BuildContext context) => _DulaSetupScaffold(
        title: 'DULA',
        baybayin: 'ᜇᜓᜎ',
        eyebrow: 'CHOOSE CONNECTION',
        introduction: 'Challenge another player online or across a local Wi-Fi connection.',
        cards: [
          _DulaSetupCard(icon: Icons.public, title: 'ONLINE', subtitle: 'Ranked, Unranked or Direct Match', badge: 'INTERNET', onTap: () => openPage(context, const OnlineDulaScreen())),
          _DulaSetupCard(icon: Icons.wifi_tethering, title: 'LOCAL / WI-FI', subtitle: 'Create or join a nearby match', badge: 'COURT SELECTABLE', onTap: () => openPage(context, const LocalDulaScreen())),
        ],
      );
}

class OnlineDulaScreen extends StatelessWidget {
  const OnlineDulaScreen({super.key});
  @override
  Widget build(BuildContext context) => _DulaSetupScaffold(
        title: 'ONLINE DULA', baybayin: 'ᜇᜓᜎ', eyebrow: 'CHOOSE MATCH TYPE',
        introduction: 'Matchmade games assign the Court. Direct matches let both players confirm a Court.',
        cards: [
          _DulaSetupCard(icon: Icons.emoji_events_outlined, title: 'RANKED', subtitle: 'RANGGO · Competitive matchmaking', badge: 'COURT ASSIGNED', onTap: () => openPage(context, const MatchPreparationScreen(mode: 'RANKED', courtSelectable: false))),
          _DulaSetupCard(icon: Icons.sports_esports, title: 'UNRANKED', subtitle: 'Casual matchmaking', badge: 'COURT ASSIGNED', onTap: () => openPage(context, const MatchPreparationScreen(mode: 'UNRANKED', courtSelectable: false))),
          _DulaSetupCard(icon: Icons.link, title: 'DIRECT MATCH', subtitle: 'Invite a player or use a match code', badge: 'COURT SELECTABLE', onTap: () => openPage(context, const ArrangedMatchAccessScreen(mode: 'DIRECT MATCH'))),
        ],
      );
}

class LocalDulaScreen extends StatelessWidget {
  const LocalDulaScreen({super.key});
  @override
  Widget build(BuildContext context) => _DulaSetupScaffold(
        title: 'LOCAL / WI-FI', baybayin: 'ᜎᜓᜃᜎ᜔', eyebrow: 'CONNECT NEARBY',
        introduction: 'Host or join on the same local network. Both players confirm the selected Court.',
        cards: [
          _DulaSetupCard(icon: Icons.add_circle_outline, title: 'CREATE MATCH', subtitle: 'Host a nearby match', badge: 'COURT SELECTABLE', onTap: () => openPage(context, const LocalDulaLobbyScreen.host())),
          _DulaSetupCard(icon: Icons.input, title: 'JOIN MATCH', subtitle: 'Enter a room code or discover a host', badge: 'COURT SELECTABLE', onTap: () => openPage(context, const LocalDulaLobbyScreen.join())),
        ],
      );
}

class MatchPreparationScreen extends StatefulWidget {
  const MatchPreparationScreen({super.key, required this.mode, required this.courtSelectable});
  final String mode;
  final bool courtSelectable;

  @override
  State<MatchPreparationScreen> createState() => _MatchPreparationScreenState();
}

class _MatchPreparationScreenState extends State<MatchPreparationScreen> {
  String? selectedCourt;

  Future<void> _selectCourt() async {
    final court = await Navigator.of(context).push<String>(
      MaterialPageRoute(builder: (_) => const CourtSelectionPlaceholder()),
    );
    if (!mounted || court == null || court == selectedCourt) return;
    setState(() => selectedCourt = court);
  }

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: widget.mode, baybayin: widget.mode == 'RANKED' ? 'ᜇᜅ᜔ᜄᜓ' : 'ᜇᜓᜎ',
        body: PisonetResponsiveBuilder(builder: (context, spec) {
          final modePanel = _MatchModeIdentityPanel(mode: widget.mode, courtSelectable: widget.courtSelectable);
          final tray = _PreparationPanel(
            title: 'BATTLE TRAY', icon: Icons.inventory_2_outlined,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              const _PreparationCheck(label: '12 / 12 COINS'),
              const _PreparationCheck(label: 'SUMMONING DEVICE EQUIPPED'),
              const _PreparationCheck(label: 'COLLECTION OWNERSHIP VERIFIED'),
              const _PreparationCheck(label: 'MODE ELIGIBLE'),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: PisonetOrnateButton(label: 'REVIEW BATTLE TRAY', icon: Icons.view_carousel_outlined, onPressed: () => openPage(context, const BattleTrayHubScreen()))),
            ]),
          );
          final court = _PreparationPanel(
            title: 'COURT POLICY', icon: Icons.landscape_outlined,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              StatusBadge(
                label: widget.courtSelectable
                    ? selectedCourt == null ? 'COURT NOT SELECTED' : '$selectedCourt SELECTED'
                    : 'MATCHMAKING ASSIGNED',
                color: widget.courtSelectable && selectedCourt != null ? MythicColors.success : MythicColors.brassBright,
                icon: widget.courtSelectable && selectedCourt != null ? Icons.check_circle : Icons.landscape_outlined,
              ),
              const SizedBox(height: 12),
              Text(widget.courtSelectable ? 'Choose a Court before the match. Both players must confirm every change.' : 'Free Court selection is disabled. The eligible Court is revealed when a match is found.', style: const TextStyle(color: MythicColors.muted, height: 1.45)),
              const SizedBox(height: 14),
              SizedBox(width: double.infinity, child: PisonetOrnateButton(label: widget.courtSelectable ? selectedCourt == null ? 'SELECT COURT' : 'CHANGE COURT' : 'COURT ASSIGNED LATER', icon: Icons.landscape_outlined, onPressed: widget.courtSelectable ? _selectCourt : null)),
            ]),
          );
          final content = spec.isLandscape
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: modePanel), SizedBox(width: spec.gap), Expanded(child: tray), SizedBox(width: spec.gap), Expanded(child: court)])
              : Column(children: [modePanel, SizedBox(height: spec.gap), tray, SizedBox(height: spec.gap), court]);
          return MythicPageBody(maxWidth: 1050, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Row(children: [const Expanded(child: Divider(color: MythicColors.border)), const SizedBox(width: 14), Text('${widget.mode} SETUP', style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 18, fontWeight: FontWeight.w700, letterSpacing: 1.2)), const SizedBox(width: 14), const Expanded(child: Divider(color: MythicColors.border))]),
            const SizedBox(height: 6),
            const Text('Confirm every requirement before continuing.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted)),
            const SizedBox(height: 18), content, const SizedBox(height: 16),
            PisonetOrnateButton(label: widget.mode == 'RANKED' || widget.mode == 'UNRANKED' ? 'START MATCHMAKING' : 'CONFIRM READY', icon: Icons.check_circle_outline, primary: !widget.courtSelectable || selectedCourt != null, onPressed: widget.courtSelectable && selectedCourt == null ? null : () {
              if (widget.mode == 'RANKED' || widget.mode == 'UNRANKED') {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('MATCHMAKING STARTED')));
              } else {
                openPage(context, MutualReadyScreen(mode: widget.mode, court: selectedCourt ?? 'MATCHMAKING ASSIGNED'));
              }
            }),
          ]));
        }),
      );
}

class ArrangedMatchAccessScreen extends StatefulWidget {
  const ArrangedMatchAccessScreen({super.key, required this.mode});
  final String mode;

  // Retains the approved Court-policy constructor as a source-level contract
  // while Direct Match now passes through access-code entry first.
  static const directPreparation = MatchPreparationScreen(mode: 'DIRECT MATCH', courtSelectable: true);

  @override
  State<ArrangedMatchAccessScreen> createState() => _ArrangedMatchAccessScreenState();
}

class _ArrangedMatchAccessScreenState extends State<ArrangedMatchAccessScreen> {
  final _codeController = TextEditingController();

  @override
  void dispose() {
    _codeController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
      title: widget.mode,
      baybayin: 'ᜇᜒᜇᜒᜃ᜔ᜆ',
      body: PisonetResponsiveBuilder(builder: (context, spec) {
        final identity = _MatchModeIdentityPanel(mode: widget.mode, courtSelectable: true);
        final access = _PreparationPanel(
          title: 'INVITE OR JOIN',
          icon: Icons.link,
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const Text(
              'Create a private invitation or enter a Direct Match code.',
              style: TextStyle(color: MythicColors.muted, height: 1.45),
            ),
            const SizedBox(height: 14),
            PisonetOrnateButton(
              label: 'CREATE DIRECT MATCH',
              icon: Icons.add_link,
              primary: true,
              onPressed: () => _showDirectInvitation(context),
            ),
            const SizedBox(height: 12),
            const Row(children: [Expanded(child: Divider(color: MythicColors.border)), Padding(padding: EdgeInsets.symmetric(horizontal: 12), child: Text('OR JOIN', style: TextStyle(color: MythicColors.muted, fontSize: 10, letterSpacing: 1.4))), Expanded(child: Divider(color: MythicColors.border))]),
            const SizedBox(height: 12),
            TextField(
              controller: _codeController,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'MATCH CODE',
                prefixIcon: Icon(Icons.key_outlined),
              ),
            ),
            const SizedBox(height: 12),
            PisonetOrnateButton(
              label: 'JOIN WITH CODE',
              icon: Icons.login,
              primary: true,
              onPressed: () => openPage(context, ArrangedMatchAccessScreen.directPreparation),
            ),
          ]),
        );
        final content = spec.isLandscape
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: identity), SizedBox(width: spec.gap), Expanded(child: access)])
            : Column(children: [identity, SizedBox(height: spec.gap), access]);
        return MythicPageBody(maxWidth: 920, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          const _SectionTitle(title: 'CONNECT DIRECTLY'),
          const SizedBox(height: 6),
          const Text('Private matches allow both players to confirm the Court.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted)),
          const SizedBox(height: 18),
          content,
        ]));
      }),
    );

  void _showDirectInvitation(BuildContext context) {
    showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('DIRECT MATCH CREATED'),
        content: const Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text('Share this temporary invitation code with the other player.'),
          SizedBox(height: 16),
          SelectableText('PISO-2718', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 24, fontWeight: FontWeight.w800, letterSpacing: 2.2)),
          SizedBox(height: 10),
          Text('Both players may select and confirm the Court after connecting.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, fontSize: 12)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(dialogContext), child: const Text('CANCEL')),
          TextButton(onPressed: () {
            Navigator.pop(dialogContext);
            openPage(context, ArrangedMatchAccessScreen.directPreparation);
          }, child: const Text('CONTINUE')),
        ],
      ),
    );
  }
}

class MutualReadyScreen extends StatefulWidget {
  const MutualReadyScreen({super.key, required this.mode, required this.court});
  final String mode;
  final String court;

  @override
  State<MutualReadyScreen> createState() => _MutualReadyScreenState();
}

class _MutualReadyScreenState extends State<MutualReadyScreen> {
  bool localReady = true;
  bool opponentReady = false;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'MATCH CONFIRMATION',
        baybayin: 'ᜉᜄ᜔ᜆᜒᜊᜌ᜔',
        body: PisonetResponsiveBuilder(builder: (context, spec) {
          final status = _PreparationPanel(
            title: 'PLAYER STATUS',
            icon: Icons.groups_outlined,
            child: Column(children: [
              _ReadyStatusRow(label: 'YOU', ready: localReady),
              const SizedBox(height: 10),
              _ReadyStatusRow(label: 'OTHER PLAYER', ready: opponentReady),
            ]),
          );
          const summary = _PreparationPanel(
            title: 'MATCH SUMMARY',
            icon: Icons.fact_check_outlined,
            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
              _PreparationCheck(label: '12 / 12 COINS'),
              _PreparationCheck(label: 'SUMMONING DEVICE EQUIPPED'),
              _PreparationCheck(label: 'COURT CONFIRMED'),
              _PreparationCheck(label: 'NO RANK OR RATING CHANGE'),
            ]),
          );
          final content = spec.isLandscape
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: status), SizedBox(width: spec.gap), const Expanded(child: summary)])
              : Column(children: [status, SizedBox(height: spec.gap), summary]);
          return MythicPageBody(maxWidth: 900, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const _SectionTitle(title: 'BOTH PLAYERS MUST CONFIRM'),
            const SizedBox(height: 6),
            Text('${widget.mode} · ${widget.court}', textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted)),
            const SizedBox(height: 18),
            content,
            const SizedBox(height: 16),
            PisonetOrnateButton(
              label: opponentReady ? 'BEGIN DULA' : 'WAITING FOR OTHER PLAYER',
              icon: opponentReady ? Icons.play_arrow : Icons.hourglass_top,
              primary: opponentReady,
              onPressed: opponentReady ? () => Navigator.popUntil(context, (route) => route.isFirst) : null,
            ),
            const SizedBox(height: 9),
            PisonetOrnateButton(
              label: localReady ? 'CANCEL READY' : 'CONFIRM READY',
              onPressed: () => setState(() => localReady = !localReady),
            ),
            if (kDebugMode) ...[
              const SizedBox(height: 9),
              PisonetOrnateButton(
                label: opponentReady ? 'RESET OPPONENT PREVIEW' : 'PREVIEW OPPONENT READY',
                icon: Icons.developer_mode,
                onPressed: () => setState(() => opponentReady = !opponentReady),
              ),
              const SizedBox(height: 5),
              const Text('DEVELOPMENT PREVIEW ONLY', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, fontSize: 9, letterSpacing: 1.3)),
            ],
          ]));
        }),
      );
}

class _ReadyStatusRow extends StatelessWidget {
  const _ReadyStatusRow({required this.label, required this.ready});
  final String label;
  final bool ready;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(ready ? Icons.check_circle : Icons.hourglass_empty, color: ready ? MythicColors.success : MythicColors.brassBright),
        const SizedBox(width: 10),
        Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w800))),
        StatusBadge(label: ready ? 'READY' : 'WAITING', color: ready ? MythicColors.success : MythicColors.brassBright),
      ]);
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle({required this.title});
  final String title;

  @override
  Widget build(BuildContext context) => Row(children: [
        const Expanded(child: Divider(color: MythicColors.border)),
        const SizedBox(width: 14),
        Flexible(child: Text(title, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 16, fontWeight: FontWeight.w700, letterSpacing: 1.2))),
        const SizedBox(width: 14),
        const Expanded(child: Divider(color: MythicColors.border)),
      ]);
}

class _MatchModeIdentityPanel extends StatelessWidget {
  const _MatchModeIdentityPanel({required this.mode, required this.courtSelectable});
  final String mode;
  final bool courtSelectable;

  String get artworkKey => switch (mode) {
        'RANKED' => 'RANKED',
        'UNRANKED' => 'UNRANKED',
        'DIRECT MATCH' => 'DIRECT MATCH',
        'LOCAL HOST' => 'CREATE MATCH',
        'LOCAL JOIN' => 'JOIN MATCH',
        _ => 'ONLINE',
      };

  @override
  Widget build(BuildContext context) => _AiLayeredFrame(
        overlayShadow: false,
        child: ColoredBox(
          color: const Color(0xFF071014),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            SizedBox(
              height: 180,
              child: Image.asset(
                _dulaRouteArtwork[artworkKey] ?? 'assets/ui/mockup_graphics/play/dula.jpg',
                fit: BoxFit.cover,
                alignment: Alignment.center,
                filterQuality: FilterQuality.high,
                errorBuilder: (context, error, stackTrace) => const ColoredBox(color: Color(0xFF13242B), child: Icon(Icons.sports_esports, color: MythicColors.brassBright, size: 42)),
              ),
            ),
            Container(
              padding: const EdgeInsets.all(14),
              decoration: const BoxDecoration(color: Color(0xFF122127), border: Border(top: BorderSide(color: Color(0xFFFFC85A), width: 1.15))),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(mode, style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFFFF1C8), fontSize: 17, fontWeight: FontWeight.w900)),
                const SizedBox(height: 8),
                _DulaRouteBadge(label: courtSelectable ? 'COURT SELECTABLE' : 'COURT ASSIGNED', color: courtSelectable ? MythicColors.success : MythicColors.brassBright, icon: courtSelectable ? Icons.how_to_vote_outlined : Icons.shield_outlined),
                const SizedBox(height: 9),
                Text(courtSelectable ? 'Players choose and confirm the Court before the match.' : 'Matchmaking assigns an eligible Court after an opponent is found.', style: const TextStyle(color: Color(0xFFFFF3DD), fontSize: 11, height: 1.35)),
              ]),
            ),
          ]),
        ),
      );
}

class CourtSelectionPlaceholder extends StatefulWidget {
  const CourtSelectionPlaceholder({super.key});

  @override
  State<CourtSelectionPlaceholder> createState() =>
      _CourtSelectionPlaceholderState();
}

class _CourtSelectionPlaceholderState
    extends State<CourtSelectionPlaceholder> {
  String? selectedCourt;

  static const courts = <(String, String, String)>[
    (
      'SIQUIJOR',
      'MYSTIC ISLAND',
      'assets/ui/mockup_graphics/suroy_map/siquijor_journey.png',
    ),
    (
      'DAVAO',
      'HIGHLAND FRONTIER',
      'assets/ui/mockup_graphics/suroy_map/davao_journey.png',
    ),
    (
      'BIRINGAN',
      'HIDDEN CITY',
      'assets/ui/mockup_graphics/suroy_map/biringan_locked.png',
    ),
  ];

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'SELECT COURT',
        baybayin: '\u170e\u1713\u1704\u1707\u1714',
        body: PisonetResponsiveBuilder(
          builder: (context, spec) => MythicPageBody(
            maxWidth: 1050,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CHOOSE THE BATTLE GROUND',
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'The other player must confirm before the match begins.',
                  style: TextStyle(color: MythicColors.muted),
                ),
                const SizedBox(height: 16),
                GridView.builder(
                  gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                    crossAxisCount: spec.isLandscape ? 3 : 1,
                    mainAxisExtent: spec.isLandscape ? 250 : 210,
                    mainAxisSpacing: spec.gap,
                    crossAxisSpacing: spec.gap,
                  ),
                  itemCount: courts.length,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemBuilder: (context, index) {
                    final court = courts[index];
                    final selected = selectedCourt == court.$1;
                    return _CourtArtworkCard(
                      name: court.$1,
                      subtitle: court.$2,
                      artwork: court.$3,
                      selected: selected,
                      onTap: () => setState(() => selectedCourt = court.$1),
                    );
                  },
                ),
                const SizedBox(height: 16),
                PisonetOrnateButton(
                  label: selectedCourt == null ? 'SELECT A COURT' : 'CONFIRM $selectedCourt',
                  icon: Icons.how_to_vote_outlined,
                  primary: selectedCourt != null,
                  onPressed: selectedCourt == null ? null : () => Navigator.pop(context, selectedCourt),
                ),
              ],
            ),
          ),
        ),
      );
}

class _CourtArtworkCard extends StatelessWidget {
  const _CourtArtworkCard({
    required this.name,
    required this.subtitle,
    required this.artwork,
    required this.selected,
    required this.onTap,
  });

  final String name;
  final String subtitle;
  final String artwork;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        selected: selected,
        label: '$name. $subtitle${selected ? '. Selected' : ''}',
        child: InkWell(
          onTap: onTap,
          child: Container(
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: const Color(0xFF071014),
              border: Border.all(
                color: selected
                    ? MythicColors.success
                    : MythicColors.brassBright,
                width: selected ? 2 : 1,
              ),
              boxShadow: selected
                  ? [
                      BoxShadow(
                        color: MythicColors.success.withValues(alpha: .25),
                        blurRadius: 12,
                      ),
                    ]
                  : null,
            ),
            child: Stack(
              fit: StackFit.expand,
              children: [
                Image.asset(
                  artwork,
                  fit: BoxFit.cover,
                  alignment: Alignment.center,
                  filterQuality: FilterQuality.high,
                  errorBuilder: (context, error, stackTrace) =>
                      const ColoredBox(
                    color: Color(0xFF0B1A20),
                    child: Center(
                      child: Icon(
                        Icons.landscape_outlined,
                        color: MythicColors.brassBright,
                        size: 36,
                      ),
                    ),
                  ),
                ),
                const DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      stops: [.46, 1],
                      colors: [Colors.transparent, Color(0xE6071014)],
                    ),
                  ),
                ),
                Positioned(
                  left: 14,
                  right: 14,
                  bottom: 13,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontFamily: 'Cinzel',
                          color: Color(0xFFFFE19A),
                          fontSize: 18,
                          fontWeight: FontWeight.w800,
                          shadows: [Shadow(color: Colors.black, blurRadius: 8)],
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: Color(0xFFE2D1AD),
                          fontSize: 10,
                          letterSpacing: 1.1,
                          shadows: [Shadow(color: Colors.black, blurRadius: 7)],
                        ),
                      ),
                    ],
                  ),
                ),
                if (selected)
                  const Positioned(
                    top: 10,
                    right: 10,
                    child: StatusBadge(
                      label: 'SELECTED',
                      color: MythicColors.success,
                      icon: Icons.check_circle,
                    ),
                  ),
              ],
            ),
          ),
        ),
      );
}
class _DulaSetupCard {
  const _DulaSetupCard({required this.icon, required this.title, required this.subtitle, required this.badge, required this.onTap});
  final IconData icon; final String title; final String subtitle; final String badge; final VoidCallback onTap;
}

const _dulaRouteArtwork = <String, String>{
  'ONLINE': 'assets/ui/mockup_graphics/dula_routes/online.png',
  'LOCAL / WI-FI': 'assets/ui/mockup_graphics/dula_routes/local_wifi.png',
  'RANKED': 'assets/ui/mockup_graphics/dula_routes/ranked.png',
  'UNRANKED': 'assets/ui/mockup_graphics/dula_routes/unranked.png',
  'DIRECT MATCH': 'assets/ui/mockup_graphics/dula_routes/direct_match.png',
  'CREATE MATCH': 'assets/ui/mockup_graphics/dula_routes/create_match.png',
  'JOIN MATCH': 'assets/ui/mockup_graphics/dula_routes/join_match.png',
};

class _DulaRouteEmblem extends StatelessWidget {
  const _DulaRouteEmblem({required this.icon, required this.accent});
  final IconData icon;
  final Color accent;
  @override
  Widget build(BuildContext context) => Container(
        width: 34,
        height: 34,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [accent.withValues(alpha: .42), const Color(0xFF14232A)]),
          border: Border.all(color: accent.withValues(alpha: .95), width: 1.35),
          boxShadow: [BoxShadow(color: accent.withValues(alpha: .28), blurRadius: 9)],
        ),
        child: Stack(alignment: Alignment.center, children: [
          Transform.rotate(angle: .785, child: Container(width: 19, height: 19, decoration: BoxDecoration(border: Border.all(color: accent.withValues(alpha: .28))))),
          Icon(icon, color: MythicColors.brassBright, size: 16),
        ]),
      );
}

class _DulaRouteBadge extends StatelessWidget {
  const _DulaRouteBadge({required this.label, required this.color, required this.icon});
  final String label;
  final Color color;
  final IconData icon;

  @override
  Widget build(BuildContext context) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
        decoration: BoxDecoration(
          color: color.withValues(alpha: .16),
          border: Border.all(color: color.withValues(alpha: .95), width: 1.1),
        ),
        child: Row(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, color: color, size: 11),
          const SizedBox(width: 5),
          Text(label, style: TextStyle(color: color, fontSize: 8.5, fontWeight: FontWeight.w900, letterSpacing: 1)),
        ]),
      );
}

class _DulaRouteCard extends StatelessWidget {
  const _DulaRouteCard({required this.card});
  final _DulaSetupCard card;
  @override
  Widget build(BuildContext context) {
    final selectable = card.badge == 'COURT SELECTABLE';
    final accent = selectable ? MythicColors.success : MythicColors.brassBright;
    return Semantics(
      button: true,
      label: '${card.title}. ${card.subtitle}. ${card.badge}',
      child: InkWell(
        onTap: card.onTap,
        child: _AiLayeredFrame(
          overlayShadow: false,
          child: ColoredBox(
            color: const Color(0xFF071014),
            child: Column(children: [
              Expanded(
                child: SizedBox.expand(
                  child: Image.asset(
                    _dulaRouteArtwork[card.title] ?? 'assets/ui/mockup_graphics/play/dula.jpg',
                    fit: BoxFit.cover,
                    alignment: Alignment.center,
                    filterQuality: FilterQuality.high,
                    errorBuilder: (context, error, stackTrace) => const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0xFF26303A), Color(0xFF071014)]))),
                  ),
                ),
              ),
              Container(
                constraints: const BoxConstraints(minHeight: 86),
                padding: const EdgeInsets.fromLTRB(12, 5, 12, 5),
                decoration: const BoxDecoration(
                  color: Color(0xFF122127),
                  border: Border(top: BorderSide(color: Color(0xFFFFC85A), width: 1.15)),
                ),
                child: Column(mainAxisSize: MainAxisSize.min, children: [
                  Row(children: [
                    _DulaRouteEmblem(icon: card.icon, accent: accent),
                    const SizedBox(width: 10),
                    Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, mainAxisAlignment: MainAxisAlignment.center, children: [
                      Text(card.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontFamily: 'Cinzel', color: Color(0xFFFFF1C8), fontSize: 16, fontWeight: FontWeight.w900, letterSpacing: .7)),
                      const SizedBox(height: 2),
                      Text(card.subtitle, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: Color(0xFFFFF3DD), fontSize: 10.5, fontWeight: FontWeight.w600)),
                    ])),
                  ]),
                  const SizedBox(height: 3),
                  AccessibilityTextScope(
                    role: AccessibilityTextRole.tactical,
                    child: _DulaRouteBadge(label: card.badge, color: accent, icon: selectable ? Icons.how_to_vote_outlined : Icons.shield_outlined),
                  ),
                ]),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

class _DulaSetupScaffold extends StatelessWidget {
  const _DulaSetupScaffold({required this.title, required this.baybayin, required this.eyebrow, required this.introduction, required this.cards});
  final String title; final String baybayin; final String eyebrow; final String introduction; final List<_DulaSetupCard> cards;
  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(title: title, baybayin: baybayin, body: PisonetResponsiveBuilder(builder: (context, spec) => MythicPageBody(maxWidth: 1050, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    Row(children: [const Expanded(child: Divider(color: MythicColors.border)), const SizedBox(width: 14), Text(eyebrow, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 13, fontWeight: FontWeight.w800, letterSpacing: 2)), const SizedBox(width: 14), const Expanded(child: Divider(color: MythicColors.border))]),
    const SizedBox(height: 8), Text(introduction, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted, height: 1.45)), const SizedBox(height: 18),
    GridView.builder(
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: spec.isLandscape ? cards.length : 1,
        mainAxisExtent: spec.isLandscape ? (cards.length == 2 ? 380 : 285) : 300,
        mainAxisSpacing: spec.gap,
        crossAxisSpacing: spec.gap,
      ),
      itemCount: cards.length,
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        final card = cards[index];
        return _DulaRouteCard(card: card);
      },
    ),
  ]))));
}

class _PreparationPanel extends StatelessWidget {
  const _PreparationPanel({required this.title, required this.icon, required this.child});
  final String title; final IconData icon; final Widget child;
  @override Widget build(BuildContext context) => OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Row(children: [Icon(icon, color: MythicColors.brassBright), const SizedBox(width: 10), Text(title, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700))]), const SizedBox(height: 15), child]));
}

class _PreparationCheck extends StatelessWidget {
  const _PreparationCheck({required this.label}); final String label;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.only(bottom: 9), child: Row(children: [const Icon(Icons.check_circle_outline, color: MythicColors.success, size: 18), const SizedBox(width: 9), Expanded(child: Text(label, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 12)))]));
}

Future<void> _openSavedAiDula(BuildContext context)async{
  final saved=B1ForestTerrainPrototypeScreen.savedAiDulaLaunch;
  if(saved==null)return;
  await Navigator.push(context,MaterialPageRoute(builder:(_)=>
    B235GameplayMigrationLabScreen(
      battleTray:Map<String,int>.from(saved.battleTray),
      resumeSavedSession:true,
      courtId:saved.courtId,
      affinityEffectType:saved.affinityEffectType,
      aiPlayerId:saved.aiPlayerId,
      aiSeed:saved.aiSeed,
      aiDifficulty:saved.aiDifficulty,
    ),
  ));
}

class DulaAiScreen extends StatefulWidget {
  const DulaAiScreen({super.key});
  @override State<DulaAiScreen> createState()=>_DulaAiScreenState();
}

class _DulaAiScreenState extends State<DulaAiScreen> {
  @override
  void initState(){
    super.initState();
    _loadPersistentSession();
  }

  Future<void> _loadPersistentSession()async{
    await B1ForestTerrainPrototypeScreen.restorePersistentAiSession();
    if(mounted)setState((){});
  }

  @override
  Widget build(BuildContext context){
    final saved=B1ForestTerrainPrototypeScreen.savedAiDulaLaunch;
    return PisonetScreenScaffold(
        title: 'DULA VS AI', baybayin: 'ᜇᜓᜎ',
        body: PisonetResponsiveBuilder(builder: (context, spec) => MythicPageBody(maxWidth: 960, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          if(saved!=null)...[
            OrnateFrame(child:Column(crossAxisAlignment:CrossAxisAlignment.stretch,children:[
              Text('ACTIVE DULA VS ${saved.opponentName}',textAlign:TextAlign.center,style:const TextStyle(fontFamily:'Cinzel',color:MythicColors.brassBright,fontWeight:FontWeight.w800)),
              const SizedBox(height:8),
              PisonetOrnateButton(label:'CONTINUE DULA VS AI',icon:Icons.play_arrow,primary:true,onPressed:()async{await _openSavedAiDula(context);if(mounted)setState((){});}),
            ])),
            const SizedBox(height:14),
          ],
          const Text('CHOOSE YOUR OPPONENT', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20, fontWeight: FontWeight.w700, letterSpacing: 1.2)),
          const SizedBox(height: 7),
          const Text('Maya and Diego are the first AI duelists. Their difficulty changes tactics only.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted)),
          const SizedBox(height: 18),
          GridView.builder(
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: spec.isLandscape ? 2 : 1, mainAxisExtent: spec.isLandscape ? 400 : 365, mainAxisSpacing: spec.gap, crossAxisSpacing: spec.gap),
            itemCount: 2, shrinkWrap: true, physics: const NeverScrollableScrollPhysics(),
            itemBuilder: (context, index) {
              final maya = index == 0;
              return _AiDuelistCard(
                name: maya ? 'MAYA' : 'DIEGO',
                emblem: maya ? 'CRIMSON SUN' : 'AZURE TIDE',
                device: maya ? "LAKAN'S PAROL" : "BANTAY'S SHELL",
                style: maya ? 'Patient and defensive tactics' : 'Direct and aggressive tactics',
                icon: maya ? Icons.shield_outlined : Icons.bolt_outlined,
                onTap: () async {
                  await Navigator.push(context,MaterialPageRoute(builder:(_)=>AiSetupScreen(duelist:maya?'MAYA':'DIEGO')));
                  if(mounted)setState((){});
                },
              );
            },
          ),
          const SizedBox(height: 14),
          const OrnateFrame(child: Row(children: [Icon(Icons.balance_outlined, color: MythicColors.brassBright), SizedBox(width: 11), Expanded(child: Text('AI receives no hidden ALN, damage, Heart, Coin, or Court advantage.', style: TextStyle(color: MythicColors.muted)))])),
        ]))),
      );
  }
}

class AiSetupScreen extends StatefulWidget {
  const AiSetupScreen({super.key, required this.duelist});
  final String duelist;
  @override State<AiSetupScreen> createState() => _AiSetupScreenState();
}

class _AiSetupScreenState extends State<AiSetupScreen> {
  static const difficulties = ['BAGUHAN', 'SANAY', 'BIHASA', 'DALUBHASA'];
  var difficulty = 'SANAY';
  // New Dula-vs-AI matches intentionally share the same exact-hex Court used
  // by How to Play. Courts 1-14 remain available to the other Dula routes.
  var selectedCourtId = HexEngagementRules.courtId;

  String get selectedCourtLabel {
    final court=BibayCourtManifest.byId(selectedCourtId);
    return '${court.location.toUpperCase()} — ${court.name.toUpperCase()}';
  }

  Future<void> _selectAiCourt()async{
    final selected=await Navigator.push<String>(
      context,
      MaterialPageRoute(builder:(_)=>const CourtSelectionPlaceholder()),
    );
    if(!mounted || selected==null)return;
    final courtId=switch(selected){
      'SIQUIJOR'=>BibayCourtManifest.siquijorHexCourt15.id,
      'DAVAO'=>BibayCourtManifest.davaoRegionCourt16.id,
      'BIRINGAN'=>BibayCourtManifest.biringanHexCourt17.id,
      _=>null,
    };
    if(courtId==null)return;
    setState(()=>selectedCourtId=courtId);
  }

  Future<void> _beginAiDula()async{
    final state=AppStateScope.of(context);
    if(!state.isFullBattleTray){
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
        content:Text('Dula vs AI currently requires the FULL 12 Battle Tray format.'),
      ));
      return;
    }
    final aiPlayerId=widget.duelist=='MAYA'?'player_a':'player_b';
    final difficultyIndex=difficulties.indexOf(difficulty);
    final aiDifficulty=switch(difficulty){
      'SANAY'=>DulaAiDifficulty.sanay,
      'BIHASA'=>DulaAiDifficulty.bihasa,
      'DALUBHASA'=>DulaAiDifficulty.dalubhasa,
      _=>DulaAiDifficulty.baguhan,
    };
    final seed=(widget.duelist=='MAYA'?3101:3102)+(difficultyIndex*100);
    B1ForestTerrainPrototypeScreen.clearSavedDulaSession();
    await Navigator.push(context,MaterialPageRoute(builder:(_)=>
      B235GameplayMigrationLabScreen(
        battleTray:Map<String,int>.from(state.tray),
        courtId:selectedCourtId,
        aiPlayerId:aiPlayerId,
        aiSeed:seed,
        aiDifficulty:aiDifficulty,
      ),
    ));
    if(mounted)setState((){});
  }

  IconData _difficultyIcon(String level) => switch (level) {
        'BAGUHAN' => Icons.wb_sunny_outlined,
        'SANAY' => Icons.explore_outlined,
        'BIHASA' => Icons.stars_outlined,
        _ => Icons.brightness_7,
      };

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'MATCH SETUP', baybayin: 'ᜉᜄ᜔ᜑᜑᜈ᜔ᜇ',
        body: PisonetResponsiveBuilder(builder: (context, spec) {
          final opponent = _AiLayeredFrame(overlayShadow: false, child: _PreparationPanel(
              title: 'OPPONENT', icon: widget.duelist == 'MAYA' ? Icons.shield_outlined : Icons.bolt_outlined,
              child: _AiOpponentPortrait(name: widget.duelist, compact: !spec.isLandscape),
            ),
          );
          final difficultyPanel = _AiLayeredFrame(overlayShadow: false, child: _PreparationPanel(
              title: 'TACTICAL DIFFICULTY', icon: Icons.psychology_outlined,
              child: Column(children: [for (final level in difficulties) Padding(padding: const EdgeInsets.only(bottom: 8), child: SizedBox(width: double.infinity, child: PisonetOrnateButton(label: level, icon: spec.isLandscape ? _difficultyIcon(level) : null, primary: level == difficulty, onPressed: () => setState(() => difficulty = level))))]),
            ),
          );
          final loadout = Column(children: [
            _AiLayeredFrame(overlayShadow: false, child: _PreparationPanel(title: 'BATTLE TRAY', icon: Icons.inventory_2_outlined, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [const _PreparationCheck(label: '12 / 12 COINS'), const _PreparationCheck(label: 'SUMMONING DEVICE EQUIPPED'), SizedBox(width: double.infinity, child: PisonetOrnateButton(label: 'EDIT BATTLE TRAY', onPressed: () => openPage(context, const BattleTrayHubScreen())))]))),
            SizedBox(height: spec.gap),
            _AiLayeredFrame(overlayShadow: false, child: _PreparationPanel(title: 'COURT', icon: Icons.landscape_outlined, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [Text(selectedCourtLabel, style: const TextStyle(color: MythicColors.muted)), const SizedBox(height: 7), Text('\u00B7 3 \u00D7 10 EXACT-HEX PLAY', style: TextStyle(color: MythicColors.brassBright, fontSize: 11, fontWeight: FontWeight.w800, letterSpacing: .5)), const SizedBox(height: 5), const Text('Court 15, Court 16, and Court 17 share the same exact-hex gameplay foundation.', style: TextStyle(color: MythicColors.muted, fontSize: 11)), const SizedBox(height: 10), PisonetOrnateButton(label: 'CHANGE COURT', onPressed: _selectAiCourt)]))),
          ]);
          final setup = spec.isLandscape
              ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 3, child: opponent), SizedBox(width: spec.gap), Expanded(flex: 4, child: difficultyPanel), SizedBox(width: spec.gap), Expanded(flex: 4, child: loadout)])
              : Column(children: [opponent, SizedBox(height: spec.gap), difficultyPanel, SizedBox(height: spec.gap), loadout]);
          final saved=B1ForestTerrainPrototypeScreen.savedAiDulaLaunch;
          final savedForOpponent=saved!=null && saved.opponentName==widget.duelist && saved.courtId==selectedCourtId;
          return MythicPageBody(maxWidth: 1080, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children:[
            setup,
            const SizedBox(height:16),
            if(savedForOpponent)...[
              PisonetOrnateButton(label:'CONTINUE DULA VS AI',icon:Icons.play_arrow,primary:true,onPressed:()async{await _openSavedAiDula(context);if(mounted)setState((){});}),
              const SizedBox(height:10),
            ],
            _CeremonialBeginButton(onPressed:_beginAiDula),
          ]));
        }),
      );
}

class _AiDuelistCard extends StatelessWidget {
  const _AiDuelistCard({required this.name, required this.emblem, required this.device, required this.style, required this.icon, required this.onTap});
  final String name; final String emblem; final String device; final String style; final IconData icon; final VoidCallback onTap;
  @override
  Widget build(BuildContext context) => _AiLayeredFrame(overlayShadow: false, child: OrnateCard(
        onTap: onTap,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Expanded(
            child: ClipRect(
              child: Stack(fit: StackFit.expand, children: [
                Image.asset(
                  name == 'MAYA'
                      ? 'assets/ui/mockup_graphics/dula_ai/maya_opponent.png'
                      : 'assets/ui/mockup_graphics/dula_ai/diego_opponent.png',
                  fit: BoxFit.cover,
                  alignment: const Alignment(0, .35),
                ),
                const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xE6071014)]))),
                Align(alignment: Alignment.topCenter, child: Padding(padding: const EdgeInsets.all(12), child: Icon(icon, color: MythicColors.brassBright, size: 30))),
              ]),
            ),
          ),
          Container(
            padding: const EdgeInsets.fromLTRB(14, 10, 14, 12),
            decoration: const BoxDecoration(color: Color(0xF20A151A), border: Border(top: BorderSide(color: MythicColors.brass))),
            child: Column(children: [
              Text(name, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 23, fontWeight: FontWeight.w700)),
              const SizedBox(height: 5),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                Icon(icon, color: MythicColors.brassBright, size: 18),
                const SizedBox(width: 7),
                Flexible(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('COIN EMBLEM', maxLines: 1, style: TextStyle(color: MythicColors.brassBright, fontSize: 9, letterSpacing: .8)),
                    Text(emblem, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: MythicColors.muted, letterSpacing: .8)),
                  ]),
                ),
              ]),
              const SizedBox(height: 7),
              Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                const Icon(Icons.auto_awesome_outlined, color: MythicColors.brassBright, size: 18),
                const SizedBox(width: 7),
                Flexible(
                  child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    const Text('SUMMONING DEVICE', maxLines: 1, style: TextStyle(color: MythicColors.brassBright, fontSize: 9, letterSpacing: .8)),
                    Text(device, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(color: MythicColors.muted, letterSpacing: .8)),
                  ]),
                ),
              ]),
              const SizedBox(height: 7),
              Text(style, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted, fontSize: 12)),
            ]),
          ),
        ]),
      ));
}

class _AiLayeredFrame extends StatelessWidget {
  const _AiLayeredFrame({required this.child, this.overlayShadow = true});
  final Widget child;
  final bool overlayShadow;

  @override
  Widget build(BuildContext context) => Stack(
        clipBehavior: Clip.none,
        children: [
          child,
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.all(color: MythicColors.brassBright.withValues(alpha: .72)),
                  boxShadow: overlayShadow
                      ? const [
                          BoxShadow(color: Color(0x66000000), blurRadius: 12, offset: Offset(0, 6)),
                          BoxShadow(color: Color(0x337A4B0C), blurRadius: 8),
                        ]
                      : const [],
                ),
              ),
            ),
          ),
          Positioned.fill(
            left: 3,
            top: 3,
            right: 3,
            bottom: 3,
            child: IgnorePointer(
              child: DecoratedBox(
                decoration: BoxDecoration(border: Border.all(color: MythicColors.brass.withValues(alpha: .42))),
              ),
            ),
          ),
        ],
      );
}

class _CeremonialBeginButton extends StatelessWidget {
  const _CeremonialBeginButton({required this.onPressed});
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Container(
        height: 62,
        padding: const EdgeInsets.all(4),
        decoration: BoxDecoration(
          gradient: const LinearGradient(colors: [Color(0xFF3A230B), Color(0xFFB27620), Color(0xFF3A230B)]),
          border: Border.all(color: MythicColors.brassBright, width: 1.2),
          boxShadow: const [BoxShadow(color: Color(0x665F3508), blurRadius: 14, spreadRadius: 1)],
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(border: Border.all(color: const Color(0xFFFFD889).withValues(alpha: .48))),
          child: PisonetOrnateButton(label: 'BEGIN DULA', icon: Icons.play_arrow, primary: true, onPressed: onPressed),
        ),
      );
}

class _AiOpponentPortrait extends StatelessWidget {
  const _AiOpponentPortrait({required this.name, required this.compact});
  final String name;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final maya = name == 'MAYA';
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      SizedBox(
        height: compact ? 150 : 210,
        child: ClipRect(
          child: Stack(fit: StackFit.expand, children: [
            Image.asset(
              maya
                  ? 'assets/ui/mockup_graphics/dula_ai/maya_opponent.png'
                  : 'assets/ui/mockup_graphics/dula_ai/diego_opponent.png',
              fit: BoxFit.cover,
              alignment: const Alignment(0, .35),
            ),
            const DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x00000000), Color(0xEA071014)]))),
            Align(alignment: Alignment.bottomCenter, child: Padding(padding: const EdgeInsets.all(12), child: Text(name, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 25, fontWeight: FontWeight.w700)))),
          ]),
        ),
      ),
      const SizedBox(height: 10),
      _AiIdentityRow(icon: Icons.brightness_7_outlined, label: 'COIN EMBLEM', value: maya ? 'CRIMSON SUN' : 'AZURE TIDE'),
      const SizedBox(height: 8),
      _AiIdentityRow(icon: Icons.auto_awesome_outlined, label: 'SUMMONING DEVICE', value: maya ? "LAKAN'S PAROL" : "BANTAY'S SHELL"),
    ]);
  }
}

class _AiIdentityRow extends StatelessWidget {
  const _AiIdentityRow({required this.icon, required this.label, required this.value});
  final IconData icon;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(children: [
        Icon(icon, color: MythicColors.brassBright, size: 24),
        const SizedBox(width: 10),
        Expanded(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(label, style: const TextStyle(color: MythicColors.brassBright, fontSize: 10, letterSpacing: 1.1)),
          Text(value, style: const TextStyle(color: MythicColors.muted, fontWeight: FontWeight.w700)),
        ])),
      ]);
}

class SuroyScreen extends StatelessWidget {
  const SuroyScreen({super.key});
  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'SUROY', baybayin: 'ᜐᜓᜇᜓᜌ᜔',
        body: PisonetResponsiveBuilder(builder: (context, spec) {
          final journey = _SuroyJourneyPanel(compact: !spec.isLandscape, onContinue: () => openSuroyStoryMode(context, journeyBuilder: (_, destinationId) => SuroyAdventureHexMapScreen(mapId: destinationId, storyFacing: true)));
          final actions = Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            const _PreparationPanel(title: 'CURRENT OBJECTIVE', icon: Icons.local_florist_outlined, child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('FOLLOW THE STORY', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700)), SizedBox(height: 6), Text('Complete your current chapter to continue.', style: TextStyle(color: MythicColors.muted))])),
            SizedBox(height: spec.gap),
            
            const SizedBox(height: 9),
            
            const SizedBox(height: 9),
                                                PisonetOrnateButton(label: 'BOOKS', icon: Icons.auto_stories_outlined, onPressed: () => openPage(context, const SuroyMapScreen())),
                        const SizedBox(height: 9),
PisonetOrnateButton(label: 'FREE SUROY', icon: Icons.explore_outlined, onPressed: () => openPersistedFreeSuroy(context)),
            const SizedBox(height: 9),
PisonetOrnateButton(label: 'SUROY TRAY', icon: Icons.inventory_2_outlined, onPressed: () => openPage(context, const SuroyTrayScreen())),
            const SizedBox(height: 9),
            if (kDebugMode) ...[
              PisonetOrnateButton(
                key: const Key('suroy_debug_free_entry'),
                label: 'FREE SUROY TEST',
                icon: Icons.sports_esports_outlined,
                onPressed: () => openDebugFreeSuroy(context),
              ),
              const SizedBox(height: 9),
              PisonetOrnateButton(
                label: 'ENDGAME QA',
                icon: Icons.fact_check_outlined,
                onPressed: () => openPage(context, const SuroyEndgameQaLauncher()),
              ),
              const SizedBox(height: 9),
              PisonetOrnateButton(
                label: 'ENDGAME PROTOTYPE',
                icon: Icons.flash_on_outlined,
                onPressed: () => openPage(context, const SuroyEndgameCourtScreen()),
              ),
            ],
            const SizedBox(height: 9),
            PisonetOrnateButton(label: 'CODEX', icon: Icons.menu_book_outlined, onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('CODEX')))),
          ]);
          return MythicPageBody(maxWidth: 1120, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            if (spec.isLandscape) Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 7, child: journey), SizedBox(width: spec.gap), Expanded(flex: 3, child: actions)]) else ...[journey, SizedBox(height: spec.gap), actions],
            const SizedBox(height: 14),
            const OrnateFrame(child: Row(children: [Icon(Icons.info_outline, color: MythicColors.warning), SizedBox(width: 10), Expanded(child: Text('Ordinary Suroy objectives do not consume Coins or permanently sacrifice Beings.', style: TextStyle(color: MythicColors.muted)))])),
          ]));
        }),
      );
}

class _SuroyJourneyPanel extends StatefulWidget {
  const _SuroyJourneyPanel({required this.compact, required this.onContinue});
  final bool compact;
  final Future<void> Function() onContinue;
  @override
  State<_SuroyJourneyPanel> createState() => _SuroyJourneyPanelState();
}

class _SuroyJourneyPanelState extends State<_SuroyJourneyPanel> {
  SuroyCampaignState? _campaign;
  @override
  void initState() { super.initState(); _load(); }
  Future<void> _load() async {
    try {
      final result = await const SuroyPersistenceRepository().loadCampaign();
      if (mounted) setState(() => _campaign = result.value);
    } on Object {
      // The actual Continue action retains the normal recovery flow.
    }
  }
  Future<void> _continue() async {
    await widget.onContinue();
    if (mounted) await _load();
  }
  @override Widget build(BuildContext context) {
    final compact = widget.compact;
    final chapter = int.tryParse(_campaign?.currentChapterId.split('_').last ?? '');
    final completed = _campaign?.campaignCompleted == true;
    final chapterLabel = completed ? 'BOOK 1 COMPLETE'
        : chapter != null ? 'CHAPTER $chapter' : 'CHAPTER 16';
    final title = completed ? 'TOGETHER' : switch (chapter) {
      16 || null => 'THE SEA TURNS QUIET',
      17 => 'HOLD THE GROUND', 18 => 'THE OLD BALETE',
      19 => 'THE STORM BREAKS', 20 => 'TOGETHER',
      _ => 'CONTINUE YOUR JOURNEY',
    };
    return OrnateFrame(padding: EdgeInsets.zero, singleTopRail: true, child: Container(
    constraints: BoxConstraints(minHeight: compact ? 430 : 470),
    decoration: const BoxDecoration(image: DecorationImage(image: AssetImage('assets/ui/mockup_graphics/play/suroy.jpg'), fit: BoxFit.cover, alignment: Alignment.center)),
    child: Container(padding: EdgeInsets.all(compact ? 18 : 24), decoration: const BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Color(0x33000000), Color(0xEE03090C)])), child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisAlignment: MainAxisAlignment.end, children: [
    const Text('CONTINUE JOURNEY', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, letterSpacing: 1.4)),
    const SizedBox(height: 7),
    Text('BOOK 1', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: compact ? 25 : 34, fontWeight: FontWeight.w700)),
    Text(chapterLabel, key: const Key('ch16_journey_chapter'), textAlign: TextAlign.center, style: TextStyle(color: MythicColors.brassBright, letterSpacing: 1.5)),
    const SizedBox(height: 6),
    Text(title, textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel')),
    const SizedBox(height: 16),
    Center(child: Container(width: compact ? 94 : 116, height: compact ? 94 : 116, alignment: Alignment.center, decoration: BoxDecoration(shape: BoxShape.circle, border: Border.all(color: MythicColors.brassBright, width: 2), color: MythicColors.surface), child: const Column(mainAxisAlignment: MainAxisAlignment.center, children: [Text('BOOK 1', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 25)), Text('STORY', style: TextStyle(color: MythicColors.muted, fontSize: 10, letterSpacing: 1.2))]))),
    const SizedBox(height: 16),
    PisonetOrnateButton(label: 'CONTINUE', icon: Icons.play_arrow, primary: true, onPressed: _continue),
  ]))));
  }
}

class SuroyMapScreen extends StatelessWidget {
  const SuroyMapScreen({super.key, this.initialDestinationId});

  /// Legacy route hint retained for compatibility.
  ///
  /// Player-facing Story Mode does not display the underlying regional map.
  final String? initialDestinationId;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'BOOKS',
        baybayin: 'ᜎᜃ᜔ᜊᜌ᜔',
        body: PisonetResponsiveBuilder(
          builder: (context, spec) => MythicPageBody(
            maxWidth: 1120,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'CHOOSE A BOOK',
                  key: Key('m27_choose_a_book'),
                  style: TextStyle(
                    fontFamily: 'Cinzel',
                    color: MythicColors.brassBright,
                    fontSize: 18,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Follow the story. Places are revealed only when the journey reaches them.',
                  style: TextStyle(color: MythicColors.muted),
                ),
                const SizedBox(height: 16),
                if (initialDestinationId != null) ...[
                  const StatusBadge(
                    key: Key('m17_map_current_destination'),
                    label: 'CURRENT STORY · BOOK 1',
                    color: MythicColors.success,
                  ),
                  const SizedBox(height: 12),
                ],
                GridView.count(
                  crossAxisCount: spec.isLandscape ? 3 : 1,
                  childAspectRatio: spec.isLandscape ? 1.30 : 1.55,
                  mainAxisSpacing: spec.gap,
                  crossAxisSpacing: spec.gap,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  children: [
                    _SuroyBookCard(
                      book: 'BOOK 1',
                      backgroundAsset: 'assets/ui/mockup_graphics/play/suroy.jpg',
                      subtitle: 'CURRENT STORY',
                      status: 'CONTINUE',
                      icon: Icons.auto_stories_outlined,
                      statusColor: MythicColors.success,
                      enabled: true,
                      onTap: () => openSuroyStoryMode(
                        context,
                        journeyBuilder: (_, destinationId) =>
                            SuroyAdventureHexMapScreen(
                          mapId: destinationId,
                          storyFacing: true,
                        ),
                      ),
                    ),
                    const _SuroyBookCard(
                      book: 'BOOK 2',
                      subtitle: 'A FUTURE JOURNEY',
                      status: 'LOCKED',
                      icon: Icons.menu_book_outlined,
                      statusColor: MythicColors.muted,
                      enabled: false,
                    ),
                    const _SuroyBookCard(
                      book: 'BOOK 3',
                      subtitle: 'A FUTURE JOURNEY',
                      status: 'LOCKED',
                      icon: Icons.menu_book_outlined,
                      statusColor: MythicColors.muted,
                      enabled: false,
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                OutlinedButton.icon(
                  key: const Key('ch16_start_from_books'),
                  icon: const Icon(Icons.auto_stories_outlined),
                  label: const Text('START CHAPTER 16'),
                  onPressed: () => openSuroyChapter16Start(context,
                    journeyBuilder: (_, destinationId) =>
                      SuroyAdventureHexMapScreen(mapId: destinationId,
                        storyFacing: true)),
                ),
                const SizedBox(height: 14),
                const Wrap(
                  spacing: 16,
                  runSpacing: 8,
                  children: [
                    StatusBadge(
                      label: 'CONTINUE',
                      color: MythicColors.success,
                    ),
                    StatusBadge(
                      label: 'LOCKED',
                      color: MythicColors.muted,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      );
}

class _SuroyBookCard extends StatelessWidget {
  const _SuroyBookCard({
    required this.book,
    required this.subtitle,
    required this.status,
    required this.icon,
    required this.statusColor,
    required this.enabled,
    this.onTap,
    this.backgroundAsset,
  });

  final String book;
  final String subtitle;
  final String status;
  final IconData icon;
  final Color statusColor;
  final bool enabled;
  final VoidCallback? onTap;
  final String? backgroundAsset;

  @override
  Widget build(BuildContext context) => backgroundAsset == null
      ? _plainCard() : _coverCard();

  Widget _coverCard() => Opacity(
    opacity: enabled ? 1 : .58,
    child: ClipRRect(borderRadius: BorderRadius.circular(16),
      child: Stack(fit: StackFit.expand, children: [
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.topLeft, end: Alignment.bottomRight,
            colors: [Color(0xFF172126), Color(0xFF0A1013)]))),
        // Crop the ornament embedded in the illustration, then clip to the card.
        Transform.scale(scale: 1.12,
          child: Image.asset(backgroundAsset!, fit: BoxFit.cover,
            alignment: Alignment.center,
            errorBuilder: (context, error, stackTrace) => const SizedBox.expand())),
        const DecoratedBox(decoration: BoxDecoration(
          gradient: LinearGradient(begin: Alignment.centerLeft, end: Alignment.centerRight,
            colors: [Color(0xD9050A0D), Color(0xA6050A0D), Color(0x66050A0D)]))),
        Material(color: Colors.transparent,
          child: InkWell(
            key: Key('m27_book_${book.toLowerCase().replaceAll(' ', '_')}'),
            onTap: enabled ? onTap : null,
            borderRadius: BorderRadius.circular(16),
            child: _content(),
          )),
        IgnorePointer(child: DecoratedBox(decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: enabled
            ? const Color(0xFF8B6D34) : const Color(0xFF3E474A), width: 1.2)))),
      ]),
    ),
  );

  Widget _content() => Padding(
    padding: const EdgeInsets.all(20),
    child: Row(
      children: [
        Container(
          width: 62,
          height: 62,
          decoration: BoxDecoration(
            color: const Color(0xFF11191C),
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: statusColor.withValues(alpha: .65),
            ),
          ),
          child: Icon(
            icon,
            color: statusColor,
            size: 31,
          ),
        ),
        const SizedBox(width: 18),
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                book,
                style: const TextStyle(
                  fontFamily: 'Cinzel',
                  color: MythicColors.brassBright,
                  fontSize: 22,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: MythicColors.ink,
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  letterSpacing: .5,
                ),
              ),
              const SizedBox(height: 8),
              StatusBadge(
                label: status,
                color: statusColor,
              ),
            ],
          ),
        ),
        Icon(
          enabled ? Icons.chevron_right : Icons.lock_outline,
          color: enabled
              ? MythicColors.brassBright
              : MythicColors.muted,
        ),
      ],
    ),
  );

  Widget _plainCard() => Opacity(
    opacity: enabled ? 1 : .58,
    child: Material(color: Colors.transparent,
      child: InkWell(
        key: Key('m27_book_${book.toLowerCase().replaceAll(' ', '_')}'),
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(16),
        child: Ink(decoration: BoxDecoration(
          gradient: const LinearGradient(begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFF172126), Color(0xFF0A1013)]),
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: enabled
            ? const Color(0xFF8B6D34) : const Color(0xFF3E474A), width: 1.2),
        ), child: _content()),
      ),
    ),
  );
}

class SuroyTrayScreen extends StatelessWidget {
  const SuroyTrayScreen({super.key});
  @override Widget build(BuildContext context) => PisonetScreenScaffold(title: 'SUROY TRAY', baybayin: 'ᜎᜄ᜔ᜎᜄᜈ᜔', body: PisonetResponsiveBuilder(builder: (context, spec) => MythicPageBody(maxWidth: 960, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const OrnateFrame(child: Row(children: [Icon(Icons.warning_amber_outlined, color: MythicColors.warning), SizedBox(width: 10), Expanded(child: Text('9 / 12 COINS — You may continue, but recovery protection is limited.', style: TextStyle(color: MythicColors.warning, fontWeight: FontWeight.w700)))])),
    SizedBox(height: spec.gap),
    if (spec.isLandscape) Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: _suroyTrayCoins(context)), SizedBox(width: spec.gap), Expanded(child: _suroyTrayDevice(context))]) else ...[_suroyTrayCoins(context), SizedBox(height: spec.gap), _suroyTrayDevice(context)],
    const SizedBox(height: 14),
    const OrnateFrame(child: Text('Tray changes are saved only at a safe checkpoint.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted))),
    const SizedBox(height: 12),
    PisonetOrnateButton(label: 'TEST COIN ACTIVATION', icon: Icons.toll_outlined, onPressed: () => _showSuroyActivation(context)),
  ]))));

  Widget _suroyTrayCoins(BuildContext context) => _PreparationPanel(title: 'ADVENTURE COINS', icon: Icons.view_carousel_outlined, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [const _PreparationCheck(label: '9 / 12 COINS READY'), const Text('Separate from the Dula Battle Tray.', style: TextStyle(color: MythicColors.muted)), const SizedBox(height: 12), PisonetOrnateButton(label: 'EDIT AT CHECKPOINT', onPressed: () => _showEditTray(context))]));
  Widget _suroyTrayDevice(BuildContext context) {
    final state = AppStateScope.of(context);
    return _PreparationPanel(
      title: 'SUMMONING DEVICE',
      icon: Icons.back_hand_outlined,
      child: LayoutBuilder(
        builder: (context, constraints) {
          final compact = constraints.maxWidth < 360;
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Container(
                padding: EdgeInsets.symmetric(
                  horizontal: compact ? 12 : 18,
                  vertical: compact ? 14 : 18,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFF07151A),
                  border: Border.all(color: MythicColors.brass),
                ),
                child: Column(
                  children: [
                    _SummoningDeviceArtwork(
                      name: state.equippedSummoningDevice,
                      width: double.infinity,
                      height: compact ? 118 : 150,
                    ),
                    const SizedBox(height: 10),
                    const Text(
                      'ACTIVE SUMMONING DEVICE',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: MythicColors.muted,
                        fontSize: 10,
                        letterSpacing: 1.2,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      state.equippedSummoningDevice.toUpperCase(),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontFamily: 'Cinzel',
                        color: MythicColors.brassBright,
                        fontSize: 17,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 12),
              const Align(
                alignment: Alignment.centerLeft,
                child: StatusBadge(label: 'COSMETIC ONLY'),
              ),
              const SizedBox(height: 12),
              const Text(
                'Never changes ALN, Coin legality, capacity, rank, or gameplay.',
                style: TextStyle(color: MythicColors.muted),
              ),
              const SizedBox(height: 12),
              PisonetOrnateButton(
                label: 'CHANGE DEVICE',
                onPressed: () =>
                    openPage(context, const SummoningDeviceScreen()),
              ),
            ],
          );
        },
      ),
    );
  }
  Future<void> _showEditTray(BuildContext context) => showDialog<void>(context: context, builder: (dialogContext) => SuroyBattlePanel(title: 'EDIT SUROY TRAY?', message: 'Tray changes are saved at this safe checkpoint.', actions: [PisonetOrnateButton(onPressed: () => Navigator.pop(dialogContext), label: 'KEEP EXPLORING'), PisonetOrnateButton(primary: true, onPressed: () { Navigator.pop(dialogContext); openPage(context, const SuroyTrayEditorScreen()); }, label: 'EDIT TRAY')]));
  Future<void> _showSuroyActivation(BuildContext context) => showDialog<void>(context: context, builder: (dialogContext) => SuroyBattlePanel(title: 'ACTIVATE COIN?', message: 'This Being Coin will be permanently consumed.', actions: [PisonetOrnateButton(onPressed: () => Navigator.pop(dialogContext), label: 'CANCEL'), PisonetOrnateButton(primary: true, onPressed: () => Navigator.pop(dialogContext), label: 'ACTIVATE')]));
}

class DeveloperTrayEntry extends StatelessWidget {
  const DeveloperTrayEntry({super.key});
  static bool get visible => kDebugMode;
  @override Widget build(BuildContext context) => MythicMenuTile(icon: Icons.science_outlined, title: "DEV'S TRAY", subtitle: 'Development build only · isolated test data', onTap: () => openPage(context, const DevTrayHubScreen()));
}

class DevTrayHubScreen extends StatelessWidget {
  const DevTrayHubScreen({super.key});

  @override
  Widget build(BuildContext context) => const TrayScreen(testTray: true);
}

class DevTestSettingsScreen extends StatefulWidget {
  const DevTestSettingsScreen({super.key});

  @override
  State<DevTestSettingsScreen> createState() =>
      _DevTestSettingsScreenState();
}

class _DevTestSettingsScreenState extends State<DevTestSettingsScreen> {
  var initialEnergy = DevTrayRulesStore.current.initialEnergy;
  var energyGainPerRound = DevTrayRulesStore.current.energyGainPerRound;
  var maxMoveOrAttackPerBeing =
      DevTrayRulesStore.current.maxMoveOrAttackPerBeing;
  var maxActionsPerTurn = DevTrayRulesStore.current.maxActionsPerTurn;
  var maxSummonedBeingsPerGame =
      DevTrayRulesStore.current.maxSummonedBeingsPerGame;
  var battleTrayCoinLimit =
      DevTrayRulesStore.current.battleTrayCoinLimit;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: 'TEST SETTINGS',
        baybayin: 'ᜉᜄ᜔ᜐᜓᜊᜓᜃ᜔',
        body: PisonetResponsiveBuilder(
          builder: (context, spec) => MythicPageBody(
            maxWidth: 900,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const OrnateFrame(
                  child: Row(
                    children: [
                      Icon(
                        Icons.science_outlined,
                        color: MythicColors.success,
                      ),
                      SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          'DEV-ONLY MATCH OVERRIDES. NORMAL DULA MODES ARE NOT CHANGED.',
                          style: TextStyle(
                            color: MythicColors.success,
                            fontWeight: FontWeight.w800,
                            fontSize: 11,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spec.gap),
                _PreparationPanel(
                  title: 'DEV MATCH RULES',
                  icon: Icons.tune,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _DevChoiceRow(
                        label: 'INITIAL ENERGY',
                        value: initialEnergy,
                        values: DevTrayRules.allowedInitialEnergy,
                        onChanged: (next) =>
                            setState(() => initialEnergy = next),
                      ),
                      const SizedBox(height: 10),
                      _DevChoiceRow(
                        label: 'ENERGY GAIN / ROUND',
                        value: energyGainPerRound,
                        values: DevTrayRules.allowedEnergyGainPerRound,
                        prefix: '+',
                        onChanged: (next) =>
                            setState(() => energyGainPerRound = next),
                      ),
                      const SizedBox(height: 10),
                      _DevChoiceRow(
                        label: 'MAX MOVE / ATTACK PER BEING',
                        value: maxMoveOrAttackPerBeing,
                        values:
                            DevTrayRules.allowedMaxMoveOrAttackPerBeing,
                        onChanged: (next) =>
                            setState(() => maxMoveOrAttackPerBeing = next),
                      ),
                      const SizedBox(height: 10),
                      _DevChoiceRow(
                        label: 'MAX ACTIONS PER TURN',
                        value: maxActionsPerTurn,
                        values: DevTrayRules.allowedMaxActionsPerTurn,
                        onChanged: (next) =>
                            setState(() => maxActionsPerTurn = next),
                      ),
                      const SizedBox(height: 10),
                      _DevChoiceRow(
                        label: 'MAX SUMMONED BEINGS / GAME',
                        value: maxSummonedBeingsPerGame,
                        values:
                            DevTrayRules.allowedMaxSummonedBeingsPerGame,
                        onChanged: (next) =>
                            setState(() => maxSummonedBeingsPerGame = next),
                      ),
                      const SizedBox(height: 10),
                      _DevChoiceRow(
                        label: 'BATTLE TRAY COIN LIMIT',
                        value: battleTrayCoinLimit,
                        values: DevTrayRules.allowedBattleTrayCoinLimit,
                        onChanged: (next) =>
                            setState(() => battleTrayCoinLimit = next),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: spec.gap),
                if (spec.isLandscape)
                  Row(
                    children: [
                      Expanded(
                        child: PisonetOrnateButton(
                          label: 'RESET DEFAULTS',
                          icon: Icons.restart_alt,
                          onPressed: _reset,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: PisonetOrnateButton(
                          label: 'SAVE TEST SETTINGS',
                          icon: Icons.save_outlined,
                          primary: true,
                          onPressed: _save,
                        ),
                      ),
                    ],
                  )
                else ...[
                  PisonetOrnateButton(
                    label: 'RESET DEFAULTS',
                    icon: Icons.restart_alt,
                    onPressed: _reset,
                  ),
                  const SizedBox(height: 9),
                  PisonetOrnateButton(
                    label: 'SAVE TEST SETTINGS',
                    icon: Icons.save_outlined,
                    primary: true,
                    onPressed: _save,
                  ),
                ],
              ],
            ),
          ),
        ),
      );

  void _reset() => setState(() {
        DevTrayRulesStore.reset();
        initialEnergy = DevTrayRules.defaults.initialEnergy;
        energyGainPerRound = DevTrayRules.defaults.energyGainPerRound;
        maxMoveOrAttackPerBeing =
            DevTrayRules.defaults.maxMoveOrAttackPerBeing;
        maxActionsPerTurn = DevTrayRules.defaults.maxActionsPerTurn;
        maxSummonedBeingsPerGame =
            DevTrayRules.defaults.maxSummonedBeingsPerGame;
        battleTrayCoinLimit = DevTrayRules.defaults.battleTrayCoinLimit;
      });

  void _save() {
    DevTrayRulesStore.save(
      DevTrayRules(
        initialEnergy: initialEnergy,
        energyGainPerRound: energyGainPerRound,
        maxMoveOrAttackPerBeing: maxMoveOrAttackPerBeing,
        maxActionsPerTurn: maxActionsPerTurn,
        maxSummonedBeingsPerGame: maxSummonedBeingsPerGame,
        battleTrayCoinLimit: battleTrayCoinLimit,
      ),
    );

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('DEV TEST SETTINGS SAVED LOCALLY'),
      ),
    );
  }
}


class _DevChoiceRow extends StatelessWidget {
  const _DevChoiceRow({
    required this.label,
    required this.value,
    required this.values,
    required this.onChanged,
    this.prefix = '',
  });

  final String label;
  final int value;
  final List<int> values;
  final ValueChanged<int> onChanged;
  final String prefix;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            label,
            style: const TextStyle(
              color: MythicColors.brassBright,
              fontSize: 11,
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            width: double.infinity,
            child: SegmentedButton<int>(
              segments: [
                for (final item in values)
                  ButtonSegment<int>(
                    value: item,
                    label: Text('$prefix$item'),
                  ),
              ],
              selected: <int>{value},
              showSelectedIcon: false,
              onSelectionChanged: (selection) {
                if (selection.isNotEmpty) onChanged(selection.first);
              },
            ),
          ),
        ],
      );
}

class LegalReaderScreen extends StatelessWidget {
  const LegalReaderScreen({super.key, required this.title}); final String title;
  @override Widget build(BuildContext context) {
    final terms = title.startsWith('TERMS');
    final sections = terms
        ? const [('ACCOUNT AND LOCAL PLAY', 'An account is optional for local play. Online services require an eligible account and connection.'), ('FAIR PLAY', 'Players must not exploit, automate or interfere with Dula services or another player’s experience.'), ('DIGITAL CONTENT', 'Coins, cosmetics and progression remain governed by the current game rules and platform purchase terms.')]
        : const [('DATA WE USE', 'Account identity, saved progress and service diagnostics are used only where required to provide the selected features.'), ('LOCAL PROGRESS', 'Local-player progress remains stored on the device until the player chooses an account or synchronization feature.'), ('PLAYER CONTROL', 'Available account and data controls are presented in Manage Account and Language & Data.')];
    return PisonetScreenScaffold(
      title: title,
      baybayin: terms ? 'ᜃᜐᜓᜈᜇᜓᜀᜈ᜔' : 'ᜉᜄ᜔ᜎᜒᜎᜒᜑᜒᜋ᜔',
      body: MythicPageBody(maxWidth: 860, child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          const Text('PISONET ADVENTURES', style: TextStyle(color: MythicColors.brassBright, fontSize: 11, letterSpacing: 2, fontWeight: FontWeight.w800)),
          const SizedBox(height: 8),
          Text(title, style: const TextStyle(fontFamily: 'Cinzel', fontSize: 27, color: MythicColors.brassBright, fontWeight: FontWeight.w700)),
          const SizedBox(height: 8),
          const Text('LAST UPDATED · AUGUST 2026', style: TextStyle(color: MythicColors.muted, letterSpacing: 1.2)),
        ])),
        const SizedBox(height: 14),
        for (final section in sections) Padding(padding: const EdgeInsets.only(bottom: 10), child: OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(section.$1, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontWeight: FontWeight.w700)), const SizedBox(height: 8), Text(section.$2, style: const TextStyle(color: MythicColors.muted, height: 1.55))]))),
        const Text('Draft interface copy · final legal text will be supplied and versioned before release.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, fontSize: 11)),
      ])),
    );
  }
}

class AccountFormScreen extends StatefulWidget {
  const AccountFormScreen({super.key, required this.mode});
  final String mode;
  @override State<AccountFormScreen> createState() => _AccountFormScreenState();
}

class _AccountFormScreenState extends State<AccountFormScreen> {
  bool obscure = true;
  bool obscureConfirmation = true;
  bool accepted = false;
  bool get creating => widget.mode == 'CREATE ACCOUNT';

  @override Widget build(BuildContext context) => PisonetScreenScaffold(
    title: widget.mode,
    baybayin: creating ? 'ᜎᜒᜃᜑᜒᜈ᜔' : 'ᜉᜓᜋᜐᜓᜃ᜔',
    body: PisonetResponsiveBuilder(builder: (context, spec) {
      final introduction = OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        const Icon(Icons.shield_outlined, color: MythicColors.brassBright, size: 42),
        const SizedBox(height: 14),
        Text(creating ? 'LINK YOUR LOCAL ADVENTURE' : 'YOUR ADVENTURE, SECURED', style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 21, fontWeight: FontWeight.w700)),
        const SizedBox(height: 8),
        Text(creating ? 'Your local Collection, Battle Tray and Suroy progress will be linked to this account.' : 'Your local progress will sync after sign-in. Local play remains available without an account.', style: const TextStyle(color: MythicColors.muted, height: 1.5)),
      ]));
      final form = OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Text(widget.mode, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20, fontWeight: FontWeight.w700)),
        const SizedBox(height: 16),
        const TextField(key: Key('account-email'), keyboardType: TextInputType.emailAddress, decoration: InputDecoration(labelText: 'EMAIL')),
        const SizedBox(height: 12),
        TextField(key: const Key('account-password'), obscureText: obscure, decoration: InputDecoration(labelText: 'PASSWORD', suffixIcon: IconButton(onPressed: () => setState(() => obscure = !obscure), icon: Icon(obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
        if (creating) ...[
          const SizedBox(height: 12),
          TextField(key: const Key('account-confirm-password'), obscureText: obscureConfirmation, decoration: InputDecoration(labelText: 'CONFIRM PASSWORD', suffixIcon: IconButton(onPressed: () => setState(() => obscureConfirmation = !obscureConfirmation), icon: Icon(obscureConfirmation ? Icons.visibility_outlined : Icons.visibility_off_outlined)))),
          const SizedBox(height: 12),
          const TextField(key: Key('account-display-name'), decoration: InputDecoration(labelText: 'DISPLAY NAME', suffixText: 'AVAILABLE', suffixStyle: TextStyle(color: MythicColors.success))),
          const SizedBox(height: 8),
          Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Checkbox(value: accepted, onChanged: (value) => setState(() => accepted = value ?? false)), Expanded(child: Padding(padding: const EdgeInsets.only(top: 4), child: Wrap(crossAxisAlignment: WrapCrossAlignment.center, children: [const Text('I agree to the '), InkWell(onTap: () => openPage(context, const LegalReaderScreen(title: 'TERMS OF SERVICE')), child: const Text('TERMS', style: TextStyle(color: MythicColors.brassBright, decoration: TextDecoration.underline))), const Text(' and '), InkWell(onTap: () => openPage(context, const LegalReaderScreen(title: 'PRIVACY POLICY')), child: const Text('PRIVACY POLICY', style: TextStyle(color: MythicColors.brassBright, decoration: TextDecoration.underline)))])))]),
        ],
        const SizedBox(height: 10),
        PisonetOrnateButton(label: creating ? 'CREATE ACCOUNT' : 'SIGN IN', icon: creating ? Icons.person_add_alt_1 : Icons.login, primary: true, onPressed: creating && !accepted ? null : () => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${widget.mode} READY')))),
        if (!creating) ...[
          TextButton(onPressed: () => openPage(context, const AccountRecoveryScreen()), child: const Text('FORGOT PASSWORD?')),
          PisonetOrnateButton(label: 'CREATE ACCOUNT', onPressed: () => openPage(context, const AccountFormScreen(mode: 'CREATE ACCOUNT'))),
          const SizedBox(height: 10),
          const Text('LOCAL PROGRESS WILL SYNC AFTER SIGN-IN.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, fontSize: 11, letterSpacing: 1)),
        ] else ...[
          PisonetOrnateButton(label: 'ALREADY HAVE AN ACCOUNT?', onPressed: () => openPage(context, const AccountFormScreen(mode: 'SIGN IN'))),
          const SizedBox(height: 10),
          const Text('YOUR LOCAL PROGRESS WILL BE LINKED TO THIS ACCOUNT.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, fontSize: 11, letterSpacing: 1)),
        ],
        const SizedBox(height: 6),
        Wrap(alignment: WrapAlignment.center, children: [TextButton(onPressed: () => openPage(context, const LegalReaderScreen(title: 'TERMS OF SERVICE')), child: const Text('TERMS')), TextButton(onPressed: () => openPage(context, const LegalReaderScreen(title: 'PRIVACY POLICY')), child: const Text('PRIVACY'))]),
      ]));
      return MythicPageBody(maxWidth: 980, child: spec.isLandscape ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: introduction), SizedBox(width: spec.gap), Expanded(child: form)]) : Column(children: [introduction, SizedBox(height: spec.gap), form]));
    }),
  );
}

class AccountRecoveryScreen extends StatelessWidget {
  const AccountRecoveryScreen({super.key});
  @override Widget build(BuildContext context) => PisonetScreenScaffold(title: 'RECOVER ACCOUNT', baybayin: 'ᜊᜏᜒᜀ᜔', body: MythicPageBody(maxWidth: 620, child: OrnateFrame(child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
    const Icon(Icons.mark_email_read_outlined, color: MythicColors.brassBright, size: 44),
    const SizedBox(height: 12),
    const Text('RESET YOUR PASSWORD', textAlign: TextAlign.center, style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 20, fontWeight: FontWeight.w700)),
    const SizedBox(height: 8),
    const Text('Enter the email connected to your PisoNet account. We will send verification instructions when account services are available.', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, height: 1.5)),
    const SizedBox(height: 18),
    const TextField(key: Key('recovery-email'), decoration: InputDecoration(labelText: 'EMAIL')),
    const SizedBox(height: 14),
    PisonetOrnateButton(label: 'SEND VERIFICATION', icon: Icons.send_outlined, primary: true, onPressed: () => ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('VERIFICATION REQUEST READY')))),
  ]))));
}

enum PisonetSystemState { loading, offline, error, empty }

class PisonetSystemStateScreen extends StatelessWidget {
  const PisonetSystemStateScreen({super.key, required this.state, this.onAction});
  final PisonetSystemState state;
  final VoidCallback? onAction;
  @override Widget build(BuildContext context) {
    final data = switch (state) {
      PisonetSystemState.loading => (Icons.hourglass_top, 'PREPARING ADVENTURE', 'Loading your local game data.', 'PLEASE WAIT'),
      PisonetSystemState.offline => (Icons.cloud_off_outlined, 'OFFLINE', 'Local adventure remains available. Online Dula and sync require a connection.', 'TRY AGAIN'),
      PisonetSystemState.error => (Icons.warning_amber_rounded, 'SOMETHING WENT WRONG', 'Your saved progress was not changed. Try the action again.', 'RETRY'),
      PisonetSystemState.empty => (Icons.inventory_2_outlined, 'NOTHING HERE YET', 'New records and collected items will appear here.', 'GO BACK'),
    };
    return PisonetScreenScaffold(title: 'PISONET', baybayin: 'ᜉᜒᜐᜓ', showBack: state != PisonetSystemState.loading, body: Center(child: SingleChildScrollView(padding: const EdgeInsets.all(24), child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: OrnateFrame(child: Column(children: [
      Icon(data.$1, color: state == PisonetSystemState.error ? MythicColors.danger : MythicColors.brassBright, size: 58),
      const SizedBox(height: 18),
      Text(data.$2, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 22, fontWeight: FontWeight.w700)),
      const SizedBox(height: 9),
      Text(data.$3, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted, height: 1.5)),
      const SizedBox(height: 20),
      if (state == PisonetSystemState.loading) const CircularProgressIndicator() else PisonetOrnateButton(label: data.$4, onPressed: onAction ?? () => Navigator.maybePop(context)),
    ]))))));
  }
}

class AdventureResultScreen extends StatelessWidget {
  const AdventureResultScreen({super.key, required this.suroy, this.victory = true});
  final bool suroy;
  final bool victory;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: suroy ? 'JOURNEY RESULTS' : 'DULA RESULTS',
        baybayin: suroy ? '\u{1A0E}\u{1A00}\u{1A14}' : '\u{1A06}\u{1A0E}\u{1A00}',
        body: PisonetResponsiveBuilder(builder: (context, spec) {
          return MythicPageBody(
            maxWidth: 1120,
            child: SingleChildScrollView(
              child: suroy
                  ? _JourneyResultsContent(compact: !spec.isLandscape, gap: spec.gap)
                  : _DulaResultsContent(compact: !spec.isLandscape, victory: victory, gap: spec.gap),
            ),
          );
        }),
      );
}

class _DulaResultsContent extends StatelessWidget {
  const _DulaResultsContent({required this.compact, required this.victory, required this.gap});
  final bool compact;
  final bool victory;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final crest = OrnateFrame(
      child: SizedBox(
        height: compact ? 210 : 310,
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          Icon(victory ? Icons.emoji_events_outlined : Icons.shield_outlined, color: MythicColors.brassBright, size: compact ? 70 : 112),
          const SizedBox(height: 8),
          Text(victory ? 'VICTORY' : 'DULA COMPLETE', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: compact ? 29 : 42, fontWeight: FontWeight.w700)),
          const SizedBox(height: 6),
          const Text('AI MATCH - DOES NOT AFFECT ONLINE RANK', textAlign: TextAlign.center, style: TextStyle(color: MythicColors.muted, letterSpacing: 1.1)),
        ]),
      ),
    );
    final record = const OrnateFrame(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        _ResultRow(label: 'MODE', value: 'DULA VS AI'),
        _ResultRow(label: 'OPPONENT', value: 'MAYA'),
        _ResultRow(label: 'COURT', value: 'SIQUIJOR - COURT 01'),
        Divider(color: Color(0x6E6E532D)),
        _ResultRow(label: 'ROUNDS', value: '12'),
        _ResultRow(label: 'HEARTS REMAINING', value: '1'),
      ]),
    );
    final overview = compact
        ? Column(children: [crest, SizedBox(height: gap), record])
        : Row(crossAxisAlignment: CrossAxisAlignment.center, children: [Expanded(child: crest), SizedBox(width: gap), Expanded(child: record)]);
    return Column(children: [
      overview,
      SizedBox(height: gap),
      _ResultActionGrid(compact: compact, suroy: false),
    ]);
  }
}

class _JourneyResultsContent extends StatelessWidget {
  const _JourneyResultsContent({required this.compact, required this.gap});
  final bool compact;
  final double gap;

  @override
  Widget build(BuildContext context) {
    final hero = OrnateFrame(
      padding: EdgeInsets.zero,
      child: SizedBox(
        height: compact ? 250 : 330,
        child: const Stack(fit: StackFit.expand, children: [
          Image(image: AssetImage('assets/ui/mockup_graphics/play/suroy.jpg'), fit: BoxFit.cover),
          DecoratedBox(decoration: BoxDecoration(gradient: LinearGradient(begin: Alignment.topCenter, end: Alignment.bottomCenter, colors: [Colors.transparent, Color(0xE600090D)]))),
          Align(alignment: Alignment.bottomCenter, child: Padding(padding: EdgeInsets.all(24), child: Column(mainAxisSize: MainAxisSize.min, children: [
            Text('SIQUIJOR', style: TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 31, fontWeight: FontWeight.w700)),
            Text('CHAPTER COMPLETE', style: TextStyle(color: MythicColors.muted, letterSpacing: 1.4)),
          ]))),
        ]),
      ),
    );
    const stats = OrnateFrame(child: Column(children: [
      _ResultRow(label: 'DISCOVERIES', value: '3 / 5'),
      _ResultRow(label: 'CODEX UPDATED', value: '2 ENTRIES'),
      _ResultRow(label: 'COINS REMAINING', value: '8 / 12'),
      _ResultRow(label: 'NEXT SAFE CHECKPOINT', value: 'SAVED'),
    ]));
    return Column(children: [
      hero,
      SizedBox(height: gap),
      stats,
      SizedBox(height: gap),
      _ResultActionGrid(compact: compact, suroy: true),
    ]);
  }
}

class _ResultActionGrid extends StatelessWidget {
  const _ResultActionGrid({required this.compact, required this.suroy});
  final bool compact;
  final bool suroy;

  @override
  Widget build(BuildContext context) {
    final actions = suroy
        ? const [('CONTINUE JOURNEY', Icons.explore_outlined), ('VIEW CHRONICLE', Icons.history_edu_outlined), ('VIEW CODEX', Icons.menu_book_outlined), ('ADVENTURE MAP', Icons.map_outlined)]
        : const [('PLAY AGAIN', Icons.replay), ('CHANGE COURT', Icons.place_outlined), ('EDIT BATTLE TRAY', Icons.style_outlined), ('RETURN TO PLAY', Icons.exit_to_app)];
    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: actions.length,
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(crossAxisCount: compact ? 2 : 4, childAspectRatio: compact ? 1.7 : 2.0, crossAxisSpacing: 10, mainAxisSpacing: 10),
      itemBuilder: (context, index) {
        final action = actions[index];
        return PisonetOrnateButton(label: action.$1, icon: action.$2, primary: index == 0, onPressed: () => Navigator.maybePop(context));
      },
    );
  }
}

class _ResultRow
 extends StatelessWidget {
  const _ResultRow({required this.label, required this.value});
  final String label; final String value;
  @override Widget build(BuildContext context) => Padding(padding: const EdgeInsets.symmetric(vertical: 7), child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(flex: 2, child: Text(label, style: const TextStyle(color: MythicColors.muted))), const SizedBox(width: 12), Expanded(flex: 3, child: Text(value, maxLines: 2, overflow: TextOverflow.ellipsis, textAlign: TextAlign.end, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 18)))]));
}

class RankSeasonScreen extends StatelessWidget {
  const RankSeasonScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AccountEmptyStateScreen(
        title: 'RANK & SEASON',
        baybayin: '\u1707\u1705\u1714\u1704\u1713',
        assetKey: 'rank',
        fallback: Icons.workspace_premium_outlined,
        heading: 'UNRANKED',
        message: 'Complete Ranked Online Dula matches to establish your season rank.',
        metrics: [('SEASON RANK', 'UNRANKED'), ('RANKED MATCHES', '0'), ('RANKED WINS', '0')],
      );
}

class DulaRecordScreen extends StatelessWidget {
  const DulaRecordScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AccountEmptyStateScreen(
        title: 'DULA RECORD',
        baybayin: '\u1706\u170e',
        assetKey: 'record',
        fallback: Icons.sports_martial_arts,
        heading: 'NO COMPLETED DULA',
        message: 'Completed matches will appear here without changing your current Battle Tray or Court setup.',
        metrics: [('MATCHES', '0'), ('WINS', '0'), ('LOSSES', '0')],
      );
}

class AchievementsScreen extends StatelessWidget {
  const AchievementsScreen({super.key});

  @override
  Widget build(BuildContext context) => const _AccountEmptyStateScreen(
        title: 'ACHIEVEMENTS',
        baybayin: '\u1706\u1704\u1713\u170b\u1714\u1709\u170c\u1714',
        assetKey: 'achievements',
        fallback: Icons.emoji_events_outlined,
        heading: 'YOUR JOURNEY BEGINS',
        message: 'Unlocked milestones and earned rewards will be recorded here.',
        metrics: [('UNLOCKED', '0'), ('COMPLETION', '0%'), ('RECENT', 'NONE')],
      );
}

class _AccountEmptyStateScreen extends StatelessWidget {
  const _AccountEmptyStateScreen({
    required this.title,
    required this.baybayin,
    required this.assetKey,
    required this.fallback,
    required this.heading,
    required this.message,
    required this.metrics,
  });

  final String title;
  final String baybayin;
  final String assetKey;
  final IconData fallback;
  final String heading;
  final String message;
  final List<(String, String)> metrics;

  @override
  Widget build(BuildContext context) => PisonetScreenScaffold(
        title: title,
        baybayin: baybayin,
        body: PisonetResponsiveBuilder(builder: (context, spec) {
          final artwork = OrnateFrame(
            child: SizedBox(
              height: spec.isPhone ? 180 : 270,
              child: Center(
                child: _AccountArtwork(
                  assetKey: assetKey,
                  size: spec.isPhone ? 132 : 210,
                  fallback: fallback,
                  semanticLabel: '$title emblem',
                ),
              ),
            ),
          );
          final summary = OrnateFrame(
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text(heading, textAlign: TextAlign.center, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 22, fontWeight: FontWeight.w700)),
              const SizedBox(height: 10),
              Text(message, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted, height: 1.5)),
              const SizedBox(height: 18),
              for (var index = 0; index < metrics.length; index++) ...[
                _AccountEmptyMetric(label: metrics[index].$1, value: metrics[index].$2),
                if (index != metrics.length - 1) const Divider(color: Color(0x536E532D), height: 18),
              ],
              const SizedBox(height: 18),
              PisonetOrnateButton(label: 'BACK TO ACCOUNT', icon: Icons.arrow_back, onPressed: () => Navigator.maybePop(context)),
            ]),
          );
          return MythicPageBody(
            maxWidth: 940,
            child: spec.isLandscape
                ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [Expanded(child: artwork), SizedBox(width: spec.gap), Expanded(child: summary)])
                : Column(children: [artwork, SizedBox(height: spec.gap), summary]),
          );
        }),
      );
}

class _AccountEmptyMetric extends StatelessWidget {
  const _AccountEmptyMetric({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Row(children: [
        Expanded(child: Text(label, style: const TextStyle(color: MythicColors.muted, letterSpacing: 1.1))),
        const SizedBox(width: 12),
        Flexible(child: Text(value, textAlign: TextAlign.end, style: const TextStyle(fontFamily: 'Cinzel', color: MythicColors.brassBright, fontSize: 17, fontWeight: FontWeight.w700))),
      ]);
}

class SimpleInfoScreen extends StatelessWidget {
  const SimpleInfoScreen({super.key, required this.title, required this.baybayin, required this.message}); final String title, baybayin, message;
  @override Widget build(BuildContext context) => Scaffold(appBar: PisonetScreenHeader(title: title, baybayin: baybayin), body: MythicBackdrop(child: MythicPageBody(maxWidth: 720, child: MythicPanel(child: Center(child: Padding(padding: const EdgeInsets.all(28), child: Text(message, textAlign: TextAlign.center, style: const TextStyle(color: MythicColors.muted, fontSize: 16))))))));
}

Future<bool?> confirmAction(BuildContext context, {required String title, required String message, required String confirm, bool destructive = false}) {
  UiSfx.instance.tap();
  return showDialog<bool>(context: context, builder: (_) => AlertDialog(title: Text(title), content: Text(message), actions: [TextButton(onPressed: () { UiSfx.instance.cancel(); Navigator.pop(context, false); }, child: const Text('CANCEL')), OutlinedButton(style: destructive ? OutlinedButton.styleFrom(foregroundColor: MythicColors.danger, side: const BorderSide(color: MythicColors.danger)) : null, onPressed: () { UiSfx.instance.confirm(); Navigator.pop(context, true); }, child: Text(confirm))]));
}

class ProtectedHowToPlayEntry extends StatelessWidget {
  const ProtectedHowToPlayEntry({super.key});
  @override Widget build(BuildContext context) => MythicMenuTile(icon: Icons.school_outlined, title: 'HOW TO PLAY', subtitle: 'Approved tutorial design preserved', onTap: () => openPage(context, const TutorialTrayScreen()));
}

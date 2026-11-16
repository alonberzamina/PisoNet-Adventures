import 'package:flutter/material.dart';
import '../../../app/mythic_ui.dart';
import 'suroy_ui.dart';

import '../domain/suroy_balete_coin_discovery_progress.dart';

/// Full-screen four-artwork K.10.69 discovery sequence.
///
/// Every story beat is a dedicated 16:9 cinematic illustration. The runtime
/// adds only navigation and accessible narrative text; it never reconstructs
/// the scene from Court actors, props, filters, or custom painters.
class SuroyBaleteCoinDiscoveryCinematic extends StatelessWidget {
  const SuroyBaleteCoinDiscoveryCinematic({
    super.key,
    required this.progress,
    required this.backgroundAsset,
    required this.saving,
    required this.onContinue,
    this.error,
  });

  final SuroyBaleteCoinDiscoveryProgress progress;

  /// Retained for call-site compatibility with the Court cinematic host.
  /// Dedicated K.10.69 artwork fully covers this historical background.
  final String backgroundAsset;
  final bool saving;
  final VoidCallback onContinue;
  final String? error;

  static const panelAssets = <String>[
    'assets/ui/mockup_graphics/suroy_k69_balete_coin_discovery/'
        'suroy_k69_balete_coin_discovery_01_search.png',
    'assets/ui/mockup_graphics/suroy_k69_balete_coin_discovery/'
        'suroy_k69_balete_coin_discovery_02_pouch.png',
    'assets/ui/mockup_graphics/suroy_k69_balete_coin_discovery/'
        'suroy_k69_balete_coin_discovery_03_coin.png',
    'assets/ui/mockup_graphics/suroy_k69_balete_coin_discovery/'
        'suroy_k69_balete_coin_discovery_04_trio.png',
  ];

  static const captions = <String>[
    'The Boy searches inside the hollow of the old Balete tree.',
    'His hand closes around an old pouch, tied and hidden among the roots.',
    'Inside rests a single Gold Kaptan Coin.',
    'Aswang, Tikbalang, and Duwende look to the Boy—and wait.',
  ];

  @override
  Widget build(BuildContext context) {
    final panel = progress.panel.clamp(0, 3).toInt();
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    return PopScope(
      canPop: false,
      child: Material(
        key: const Key('k1069_balete_coin_discovery_cinematic'),
        color: Colors.black,
        child: Stack(
          fit: StackFit.expand,
          children: <Widget>[
            AnimatedSwitcher(
              duration: Duration(milliseconds: reduceMotion ? 0 : 420),
              child: Image.asset(
                panelAssets[panel],
                key: ValueKey<String>(panelAssets[panel]),
                fit: BoxFit.cover,
                filterQuality: FilterQuality.high,
                gaplessPlayback: true,
              ),
            ),
            const Positioned(
              left: 20,
              top: 18,
              child: Text(
                'CHAPTER 18 · THE OLD BALETE',
                key: Key('k1069_panel_heading'),
                style: TextStyle(
                  color: MythicColors.brassBright,
                  fontSize: 13,
                  fontWeight: FontWeight.w900,
                  letterSpacing: 1.4,
                  shadows: <Shadow>[
                    Shadow(color: Colors.black, blurRadius: 8),
                  ],
                ),
              ),
            ),
            Positioned(
              left: 18,
              right: 18,
              bottom: 16,
              child: DecoratedBox(
                decoration: SuroyUi.dialogueDecoration,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(18, 13, 12, 12),
                  child: Row(
                    children: <Widget>[
                      Expanded(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Text(
                              captions[panel],
                              key: const Key('k1069_panel_caption'),
                              style: const TextStyle(
                                color: MythicColors.ink,
                                fontSize: 17,
                                height: 1.3,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            if (error != null) ...<Widget>[
                              const SizedBox(height: 5),
                              Text(
                                error!,
                                key: const Key('k1069_save_error'),
                                style: const TextStyle(
                                  color: Color(0xFFFFB59F),
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                      const SizedBox(width: 12),
                      Text(
                        '${panel + 1} / 4',
                        key: const Key('k1069_panel_counter'),
                        style: const TextStyle(
                          color: MythicColors.brassBright,
                          fontWeight: FontWeight.w900,
                        ),
                      ),
                      const SizedBox(width: 12),
                      FilledButton.tonalIcon(
                        style: SuroyUi.primaryButton(context),
                        key: const Key('k1069_panel_continue'),
                        onPressed: saving ? null : onContinue,
                        icon: saving
                            ? const SizedBox.square(
                                dimension: 16,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                ),
                              )
                            : const Icon(Icons.chevron_right),
                        label: Text(panel == 3 ? 'RETURN TO COURT' : 'CONTINUE'),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

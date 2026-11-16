import 'package:flutter/material.dart';

/// Approved M77.36K.10.65 visual identity for the Gold Kaptan Coin.
///
/// This presentation contract registers one transparent source image for both
/// the later Balete discovery close-up and Battle Tray item. Importing this
/// file does not grant, consume, mount or otherwise make the Coin reachable.
abstract final class SuroyGoldKaptanCoinVisualIdentity {
  static const revision = 'm77.36k.10.65.v1';
  static const assetPath = 'assets/coins/gold_kaptan_coin.png';
  static const semanticsLabel = 'Gold Kaptan Coin';

  static const sourcePixelDiameter = 1254;
  static const cinematicDiameter = 420.0;
  static const battleTrayDiameter = 64.0;

  static const hasTransparentBackground = true;
  static const isPortraitFree = true;
}

enum SuroyGoldKaptanCoinSurface {
  cinematicCloseUp,
  battleTray,
}

extension SuroyGoldKaptanCoinSurfaceSizing on SuroyGoldKaptanCoinSurface {
  double get diameter => switch (this) {
        SuroyGoldKaptanCoinSurface.cinematicCloseUp =>
          SuroyGoldKaptanCoinVisualIdentity.cinematicDiameter,
        SuroyGoldKaptanCoinSurface.battleTray =>
          SuroyGoldKaptanCoinVisualIdentity.battleTrayDiameter,
      };
}

/// Reusable art surface for later milestones. K.10.65 deliberately leaves it
/// unmounted so discovery, inventory ownership and Tribute remain deferred.
class SuroyGoldKaptanCoinArt extends StatelessWidget {
  const SuroyGoldKaptanCoinArt({
    super.key,
    required this.surface,
    this.diameter,
  });

  final SuroyGoldKaptanCoinSurface surface;
  final double? diameter;

  @override
  Widget build(BuildContext context) {
    final resolvedDiameter = diameter ?? surface.diameter;
    return Semantics(
      label: SuroyGoldKaptanCoinVisualIdentity.semanticsLabel,
      image: true,
      child: SizedBox.square(
        dimension: resolvedDiameter,
        child: Image.asset(
          SuroyGoldKaptanCoinVisualIdentity.assetPath,
          key: const Key('k1065_gold_kaptan_coin_art'),
          fit: BoxFit.contain,
          filterQuality:
              surface == SuroyGoldKaptanCoinSurface.cinematicCloseUp
                  ? FilterQuality.high
                  : FilterQuality.medium,
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';

/// Single source of truth for real PisoNet coin artwork.
String coinAssetPath(String coinKey) {
  final id = coinKey.split(':').last;
  return 'assets/coins/$id.png';
}

class CoinArt extends StatelessWidget {
  const CoinArt({
    super.key,
    required this.coinKey,
    this.fit = BoxFit.cover,
    this.filterQuality = FilterQuality.medium,
  });

  final String coinKey;
  final BoxFit fit;
  final FilterQuality filterQuality;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      coinAssetPath(coinKey),
      fit: fit,
      filterQuality: filterQuality,
      errorBuilder: (context, error, stackTrace) => const ColoredBox(
        color: Color(0xFFAA936D),
      ),
    );
  }
}

/// Shared physical coin treatment for Collection and Coin Details surfaces.
/// Artwork remains unchanged; the layered rim, inset and lower lip provide
/// the same tangible depth language used by the Battle Tray carousel.
class DepthCoinArt extends StatelessWidget {
  const DepthCoinArt({
    super.key,
    required this.coinKey,
    required this.size,
    required this.child,
  });

  final String coinKey;
  final double size;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final lip = (size * .055).clamp(4.0, 12.0).toDouble();
    final rim = (size * .028).clamp(2.5, 6.0).toDouble();
    return SizedBox(
      width: size,
      height: size + lip,
      child: Stack(
        alignment: Alignment.topCenter,
        children: [
          Positioned(
            top: lip,
            child: Container(
              width: size,
              height: size,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                color: Color(0xFF5A3515),
                boxShadow: [
                  BoxShadow(color: Color(0xB3000000), blurRadius: 13, offset: Offset(0, 8)),
                ],
              ),
            ),
          ),
          Container(
            width: size,
            height: size,
            padding: EdgeInsets.all(rim),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: const LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [Color(0xFFFFD978), Color(0xFFC58B29), Color(0xFF6F3E13)],
              ),
              border: Border.all(color: const Color(0xFFFFE5A1), width: 1),
              boxShadow: const [
                BoxShadow(color: Color(0x553F2408), blurRadius: 4, offset: Offset(-2, -2)),
              ],
            ),
            child: ClipOval(
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  color: Color(0xFF171713),
                  boxShadow: [BoxShadow(color: Color(0xCC000000), blurRadius: 7, spreadRadius: 2)],
                ),
                child: child,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

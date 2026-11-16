import 'package:flutter/material.dart';
import '../../../app/app_state.dart';
import 'coin_art.dart';

class FlatCoin extends StatelessWidget {
  const FlatCoin({
    super.key,
    required this.coinKey,
    required this.name,
    required this.quantity,
    required this.onTap,
    required this.onLongPress,
    this.size = 82,
  });
  final String coinKey;
  final String name;
  final int quantity;
  final VoidCallback onTap;
  final VoidCallback onLongPress;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = paletteFor(AppStateScope.of(context).design);
    return GestureDetector(
      onTap: onTap,
      onLongPress: onLongPress,
      child: SizedBox(
        width: size + 28,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              width: size,
              height: size + (size * .055).clamp(4.0, 12.0).toDouble(),
              child: DepthCoinArt(
                coinKey: coinKey,
                size: size,
                child: CoinArt(coinKey: coinKey),
              ),
            ),
            const SizedBox(height: 7),
            Text(
              name,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: p.ink,
                fontWeight: FontWeight.w800,
                fontSize: 12,
              ),
            ),
            Text(
              '×$quantity',
              style: TextStyle(
                color: p.muted,
                fontWeight: FontWeight.w700,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

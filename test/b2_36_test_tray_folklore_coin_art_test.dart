import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.36 real-asset contract survives responsive Test Tray carousel redesign', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final resolver = File(
      'lib/features/coins/presentation/coin_art.dart',
    ).readAsStringSync();

    // Preserve the original B2.36 real-asset presentation contract.
    expect(source.contains('class _TestTrayCoin'), isTrue);
    expect(source.contains("import '../../coins/presentation/coin_art.dart';"), isTrue);
    expect(source.contains('coinAssetPath(coinKey)'), isTrue);
    expect(source.contains('Image.asset('), isTrue);
    expect(source.contains('name.toUpperCase()'), isTrue);
    expect(source.contains("'×\$quantity'"), isTrue);
    expect(source.contains("ValueKey('test-tray-coin-\$coinKey')"), isTrue);
    expect(resolver.contains("return 'assets/coins/\$id.png';"), isTrue);

    // B2.47.x intentionally replaced the old ternary/arrow carousel structure
    // with a responsive stacked rail plus an independently sized focus Coin.
    expect(source.contains('Widget testTrayCarousel()'), isTrue);
    expect(source.contains('? 210.0'), isTrue);
    expect(source.contains('tabletPortrait'), isTrue);
    expect(source.contains('tabletLandscape'), isTrue);
    expect(source.contains('PageView.builder('), isTrue);
    expect(source.contains('size: sideCoinSize'), isTrue);
    expect(source.contains('size: focusedCoinSize'), isTrue);
    expect(source.contains("_flipCoin(focusedEntry.key)"), isTrue);
    expect(source.contains("_openTrayRing(focusedEntry.key)"), isTrue);

    // Carousel arrows were intentionally removed in B2.47.2.
    expect(source.contains('class _CarouselArrow'), isFalse);
  });
}

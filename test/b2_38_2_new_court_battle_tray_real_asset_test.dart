import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.38.2 New Court battle tray uses shared real CoinArt assets', () {
    final source = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(source.contains("import '../../coins/presentation/coin_art.dart';"), isTrue);
    expect(source.contains('CoinArt(coinKey:coin.coinKey)'), isTrue);
    expect(source.contains("coinKey:'being:aswang'"), isTrue);
    expect(source.contains("coinKey:'being:tikbalang'"), isTrue);
    expect(source.contains("coinKey:'being:kapre'"), isTrue);
    expect(source.contains("coinKey:'being:manananggal'"), isTrue);
    expect(source.contains("coinKey:'being:duwende'"), isTrue);
    expect(source.contains("coinKey:'being:sirena'"), isTrue);
    expect(source.contains('_glyphById'), isFalse);
    expect(source.contains('coin.glyph'), isFalse);
  });
}

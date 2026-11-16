import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.38 uses one real-coin artwork resolver across development surfaces', () {
    final resolver = File('lib/features/coins/presentation/coin_art.dart').readAsStringSync();
    final collection = File('lib/features/coins/presentation/coin_widgets.dart').readAsStringSync();
    final details = File('lib/features/coins/presentation/coin_detail_screen.dart').readAsStringSync();
    final court = File('lib/features/dula/presentation/dula_court_screen.dart').readAsStringSync();
    final testTray = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();

    expect(resolver.contains("assets/coins/\$id.png"), isTrue);
    expect(collection.contains('CoinArt(coinKey: coinKey)'), isTrue);
    expect(details.contains('CoinArt(coinKey: coinKey'), isTrue);
    expect(court.contains('CoinArt(coinKey: item.coinKey)'), isTrue);
    expect(court.contains("CoinArt(coinKey: 'being:\${being!.being.id}')"), isTrue);
    expect(testTray.contains('coinAssetPath(coinKey)'), isTrue);
    expect(court.contains('class _CoinArtwork'), isFalse);
  });

  test('B2.38 retains all nine approved real coin assets', () {
    const ids = [
      'aswang','tikbalang','kapre','manananggal','duwende','sirena',
      'snare_wire','guardian_veil','ipo_ipo',
    ];
    for (final id in ids) {
      expect(File('assets/coins/$id.png').existsSync(), isTrue, reason: 'missing $id');
    }
  });
}

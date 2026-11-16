import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const ids = [
    'aswang','tikbalang','kapre','manananggal','duwende','sirena',
    'snare_wire','guardian_veil','ipo_ipo',
  ];

  test('B2.37.2 all nine real coin assets exist at declared Flutter paths', () {
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec.contains('- assets/coins/'), isTrue);
    for (final id in ids) {
      final path = 'assets/coins/$id.png';
      final file = File(path);
      expect(file.existsSync(), isTrue, reason: 'missing $path');
      expect(file.lengthSync(), greaterThan(10000), reason: 'asset too small: $path');
    }
  });

  test('B2.37.2 Test Tray resolves PNG assets through shared CoinArt resolver', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final resolver = File(
      'lib/features/coins/presentation/coin_art.dart',
    ).readAsStringSync();

    expect(source.contains("import '../../coins/presentation/coin_art.dart';"), isTrue);
    expect(source.contains('coinAssetPath(coinKey)'), isTrue);
    expect(source.contains('Image.asset('), isTrue);
    expect(source.contains('_FolkloreCoinPainter'), isFalse);
    expect(source.contains("key: ValueKey('test-tray-coin-\$coinKey')"), isTrue);
    expect(resolver.contains('class CoinArt extends StatelessWidget'), isTrue);
    expect(resolver.contains("return 'assets/coins/\$id.png';"), isTrue);
  });
}

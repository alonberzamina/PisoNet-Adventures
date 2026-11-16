import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.33 battle-tray artwork contract survives shared CoinArt migration', () {
    final court = File(
      'lib/features/dula/presentation/dula_court_screen.dart',
    ).readAsStringSync();
    final resolver = File(
      'lib/features/coins/presentation/coin_art.dart',
    ).readAsStringSync();

    expect(court, contains("import '../../coins/presentation/coin_art.dart';"));
    expect(court, contains('CoinArt(coinKey: item.coinKey)'));
    expect(court, contains("'×\${item.quantity}'"));
    expect(court, contains('item.name.toUpperCase()'));

    expect(resolver, contains('class CoinArt extends StatelessWidget'));
    expect(resolver, contains("return 'assets/coins/\$id.png';"));

    for (final id in <String>[
      'aswang',
      'tikbalang',
      'kapre',
      'manananggal',
      'duwende',
      'sirena',
      'snare_wire',
      'guardian_veil',
      'ipo_ipo',
    ]) {
      expect(File('assets/coins/$id.png').existsSync(), isTrue, reason: id);
    }
  });
}

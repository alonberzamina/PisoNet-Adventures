import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.37 Test Tray uses approved real artwork assets through shared resolver', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final resolver = File(
      'lib/features/coins/presentation/coin_art.dart',
    ).readAsStringSync();
    final pubspec = File('pubspec.yaml').readAsStringSync();

    expect(pubspec.contains('assets/coins/'), isTrue);
    expect(source.contains("import '../../coins/presentation/coin_art.dart';"), isTrue);
    expect(source.contains('Image.asset('), isTrue);
    expect(source.contains('coinAssetPath(coinKey)'), isTrue);
    expect(resolver.contains("return 'assets/coins/\$id.png';"), isTrue);
    expect(source.contains('name.toUpperCase()'), isTrue);
    expect(source.contains("'×\$quantity'"), isTrue);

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

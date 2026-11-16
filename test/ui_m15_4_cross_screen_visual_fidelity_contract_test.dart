import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Action Ring uses the approved dark mythic palette', () {
    final source = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    expect(source, contains("color: const Color(0xFF09171D)"));
    expect(source, contains("label == 'REMOVE'"));
    expect(source, isNot(contains("color: const Color(0xFFF8F7F2)")));
  });

  test('Collection and Coin Details share physical Coin depth', () {
    final art = File('lib/features/coins/presentation/coin_art.dart').readAsStringSync();
    final collection = File('lib/features/coins/presentation/coin_widgets.dart').readAsStringSync();
    final details = File('lib/features/coins/presentation/coin_detail_screen.dart').readAsStringSync();
    expect(art, contains('class DepthCoinArt extends StatelessWidget'));
    expect(art, contains('Color(0xFFFFD978)'));
    expect(collection, contains('DepthCoinArt('));
    expect(collection, contains('CoinArt(coinKey: coinKey)'));
    expect(details, contains('DepthCoinArt('));
    expect(details, contains('CoinArt(coinKey: coinKey'));
  });

  test('Account child screens retain the shared mythic backdrop', () {
    final source = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
    expect(source, contains('class ManageAccountScreen extends StatelessWidget'));
    expect(source, contains('class SimpleInfoScreen extends StatelessWidget'));
    expect(RegExp(r'body: MythicBackdrop\(').allMatches(source).length, greaterThanOrEqualTo(5));
  });
}

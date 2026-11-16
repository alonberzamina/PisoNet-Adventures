import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final approved = File('lib/features/home/presentation/approved_screens.dart').readAsStringSync();
  final tray = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();

  test('Battle Tray phone notices and validation labels are width-safe', () {
    expect(approved, contains("Expanded(child: Text('COSMETIC ONLY · NO GAMEPLAY EFFECT'"));
    expect(approved, contains('Expanded(child: Text(label'));
  });

  test('obsolete legacy tray coin renderer is removed', () {
    expect(tray, isNot(contains('class _PlayTrayCoin')));
    expect(tray, contains('Widget carousel() => testTrayCarousel()'));
  });
}

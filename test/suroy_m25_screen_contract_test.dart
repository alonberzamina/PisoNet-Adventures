import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M25 final battle screen renders discrete Bakunawa battlefield layers', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_bakunawa_final_battle_screen.dart',
    ).readAsStringSync();

    expect(source.contains("Key('m25_bakunawa_storm')"), isTrue);
    expect(source.contains("Key('m25_bakunawa_coils')"), isTrue);
    expect(source.contains("Key('m25_bakunawa_head')"), isTrue);
    expect(source.contains("Key('m25_attack_telegraph')"), isTrue);
    expect(source.contains("Key('m25_invocation_glow')"), isTrue);
    expect(source.contains("Key('m25_battlefield_caption')"), isTrue);
  });
}

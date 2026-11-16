import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M12 Court15 screen contains Holy Rain and Leviathan reaction layers', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_endgame_court_screen.dart',
    ).readAsStringSync();

    expect(source.contains("Key('m12_holy_rain_effect')"), isTrue);
    expect(source.contains("Key('m12_shroud_break')"), isTrue);
    expect(source.contains("Key('m12_leviathan_dissolve')"), isTrue);
    expect(source.contains("Key('m12_holy_rain_caption')"), isTrue);
    expect(source.contains('AnimatedScale'), isTrue);
    expect(source.contains('AnimatedOpacity'), isTrue);
  });
}

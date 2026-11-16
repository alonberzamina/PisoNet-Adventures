import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M77.18 Chapter 16 Kapre VN uses the dedicated forest close-up asset', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source,
      contains(
        "'assets/ui/mockup_graphics/suroy_ch16_kapre_scene2_closeup.png'",
      ),
    );
    expect(source, contains('12 => _chapter16KapreVnAsset'));

    final asset = File(
      'assets/ui/mockup_graphics/suroy_ch16_kapre_scene2_closeup.png',
    );
    expect(asset.existsSync(), isTrue);
    expect(asset.lengthSync(), greaterThan(100000));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M63 Nanai overlay uses portrait fireflies bubble and dismiss', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_nanai_tactical_overlay.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m63_nanai_tactical_overlay')"));
    expect(source, contains("Key('m63_nanai_fireflies')"));
    expect(source, contains("Key('m63_nanai_portrait')"));
    expect(source, contains("Key('m63_nanai_message_bubble')"));
    expect(source, contains("Key('m63_nanai_dismiss')"));
    expect(
      source,
      contains('assets/tutorial/nanai/balete_herbalist.png'),
    );
    expect(source, contains('MANGKUKUALAM · NANAI'));
  });
}

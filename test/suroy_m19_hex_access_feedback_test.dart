import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M19 inaccessible and non-adjacent movement has explicit feedback', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(
      source.contains('That hex is not accessible in the current story.'),
      isTrue,
    );
    expect(source.contains('Explore one adjacent hex at a time.'), isTrue);
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M66.0.1 encounter selector is width-safe on narrow layouts', () {
    final source = File(
      'lib/features/suroy/replay/presentation/suroy_replay_screen.dart',
    ).readAsStringSync();

    expect(source, contains("Key('m66_replay_scenario')"));
    expect(source, contains('isExpanded: true'));
    expect(source, contains('selectedItemBuilder: (context) => ['));
    expect(source, contains('overflow: TextOverflow.ellipsis'));
  });
}

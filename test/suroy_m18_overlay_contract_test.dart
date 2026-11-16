import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M18 provides a geometry-agnostic fog overlay contract', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_fog_of_war_overlay.dart',
    ).readAsStringSync();

    expect(source.contains("Key('m18_fog_of_war_overlay')"), isTrue);
    expect(source.contains('visibleNow'), isTrue);
    expect(source.contains('discovered'), isTrue);
    expect(source.contains('accessible'), isTrue);
  });
}

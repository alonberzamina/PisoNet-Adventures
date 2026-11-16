import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M32 Story map receives objective pressure directives', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyObjectivePressureState'));
    expect(source, contains('SuroyBook1ObjectivePressureCatalog'));
    expect(source, contains('SuroyObjectivePressureEngine'));
    expect(source, contains('_applyObjectivePressure'));
    expect(source, contains('GABA PRESENCE'));
  });
}

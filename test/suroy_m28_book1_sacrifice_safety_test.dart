import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';

void main() {
  test('M28 ordinary Book 1 objectives never consume or sacrifice Beings', () {
    expect(SuroyBook1ObjectiveSafety.permitsPermanentBeingSacrifice, isFalse);
    expect(SuroyBook1ObjectiveSafety.permitsCoinConsumption, isFalse);

    final sources = <String>[
      File('lib/features/suroy/objectives/domain/suroy_objective_definition.dart').readAsStringSync(),
      File('lib/features/suroy/objectives/domain/suroy_objective_engine.dart').readAsStringSync(),
      File('lib/features/suroy/objectives/domain/suroy_objective_completion_bridge.dart').readAsStringSync(),
    ];

    for (final source in sources) {
      expect(source.contains('returnedToCore'), isFalse);
      expect(source.contains('consumeCoin'), isFalse);
      expect(source.contains('tribute'), isFalse);
    }
  });
}

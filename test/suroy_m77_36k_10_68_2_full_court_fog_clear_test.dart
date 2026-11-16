import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_book1_climax_milestone_contract.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_nanai_alitaptap_battlefield_reveal.dart';

void main() {
  test('K68.2 Alitaptap front clears the complete Court canvas', () {
    expect(
      SuroyNanaiAlitaptapRevealTiming.fogClearExtent(1000, 0),
      lessThan(0),
    );
    expect(
      SuroyNanaiAlitaptapRevealTiming.fogClearExtent(1000, 1),
      greaterThan(1000),
    );

    final source = File(
      'lib/features/suroy/presentation/'
      'suroy_nanai_alitaptap_battlefield_reveal.dart',
    ).readAsStringSync();
    expect(
      source,
      contains('Rect.fromLTRB(0, 0, math.min(front, size.width), size.height)'),
    );
    expect(source, contains('BlendMode.dstOut'));
    expect(source, isNot(contains('path.addPolygon')));
    expect(source, isNot(contains('path.addOval')));
    expect(source, isNot(contains('for (final hex in hexes)')));
  });

  test('K68.2 remains the validated baseline for K69', () {
    expect(
      SuroyBook1ClimaxLockedContract.lastValidatedBaseline,
      'M77.36K.10.68.2',
    );
    expect(
      SuroyBook1ClimaxLockedContract.implementedThrough,
      'M77.36K.10.71',
    );
    expect(
      SuroyBook1ClimaxLockedContract.nextMilestone,
      'M77.36K.10.72',
    );
  });
}

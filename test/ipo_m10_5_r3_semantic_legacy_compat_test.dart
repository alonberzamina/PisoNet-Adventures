
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('IPO-M10.5-R3 exact-hex path mirrors controller authority', () {
    final executor = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      executor,
      contains('if (match.courtDefinition.usesHexEngagement)'),
    );
    expect(
      executor,
      contains('match.exactHexByBeingInstance[being.instanceId]'),
    );
    expect(
      court,
      contains('if (match.courtDefinition.usesHexEngagement)'),
    );
    expect(
      court,
      contains('match.exactHexByBeingInstance[being.instanceId]'),
    );
  });

  test('IPO-M10.5-R3 legacy path retains deterministic Home fallback', () {
    final executor = File(
      'lib/features/dula/ai/dula_ai_action_executor.dart',
    ).readAsStringSync();
    final court = File(
      'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
    ).readAsStringSync();

    expect(
      executor,
      contains('(beingHexByInstance[being.instanceId] ?? home * 6) % 6'),
    );
    expect(
      court,
      contains('(_beingHexByInstance[being.instanceId] ?? home * 6) % 6'),
    );
  });
}

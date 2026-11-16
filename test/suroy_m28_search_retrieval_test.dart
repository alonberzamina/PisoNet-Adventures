import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';

void main() {
  test('M28 Search Retrieval uses deterministic seeded placement and extraction', () {
    const engine = SuroyObjectiveEngine();
    const definition = SuroyBook1ObjectiveCatalog.searchSample;

    final a = engine.begin(definition, seed: 77);
    final b = engine.begin(definition, seed: 77);

    expect(a.itemHexes, b.itemHexes);
    expect(a.itemHexes, isNotEmpty);

    final itemHex = a.itemHexes.values.single;
    var state = engine.inspectHex(definition, a, itemHex);

    expect(state.foundItems, isNotEmpty);
    expect(state.status, SuroyObjectiveStatus.active);

    state = engine.reachExtraction(
      definition,
      state,
      definition.extractionHex!,
    );
    expect(state.status, SuroyObjectiveStatus.completed);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_catalog.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_engine.dart';
import 'package:pisonet_adventures/features/suroy/objectives/presentation/suroy_story_objective_hud.dart';

void main() {
  testWidgets('M29 objective HUD exposes Search interaction', (tester) async {
    const definition = SuroyBook1ObjectiveCatalog.searchSample;
    const engine = SuroyObjectiveEngine();
    final state = engine.begin(definition, seed: 8);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SuroyStoryObjectiveHud(
            definition: definition,
            state: state,
            currentHex: 5,
            onInteract: () {},
            onHoldPosition: () {},
            onRetry: () {},
          ),
        ),
      ),
    );

    expect(find.byKey(const Key('m29_objective_hud')), findsOneWidget);
    expect(find.byKey(const Key('m29_search_here')), findsOneWidget);
    expect(find.text('SEARCH HERE'), findsOneWidget);
  });
}

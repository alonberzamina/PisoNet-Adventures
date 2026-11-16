import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/court/domain/suroy_court_entry_side.dart';

void main() {
  test('M65 authored encounters may explicitly choose either Court edge', () {
    const runtime = SuroyReplayEntrySideRuntime();
    final maya = runtime.resolve(
      scenarioId: 'story.authored',
      seed: 1,
      override: SuroyCourtEntrySide.mayaEdge,
    );
    final diego = runtime.resolve(
      scenarioId: 'story.authored',
      seed: 1,
      override: SuroyCourtEntrySide.diegoEdge,
    );
    expect(maya.side, SuroyCourtEntrySide.mayaEdge);
    expect(diego.side, SuroyCourtEntrySide.diegoEdge);
  });
}

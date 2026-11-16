import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_story_objective_registry.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure_catalog.dart';

void main() {
  test('M32 authored Hold Ground has three pressure waves', () {
    final profile = SuroyBook1ObjectivePressureCatalog.forObjective(
      SuroyBook1StoryObjectiveRegistry.firstHoldGroundObjectiveId,
    );

    expect(profile, isNotNull);
    expect(profile!.waves, hasLength(3));
    expect(
      profile.waves.every(
        (wave) =>
            wave.trigger == SuroyObjectivePressureTrigger.onHoldProgress,
      ),
      isTrue,
    );
  });

  test('M32 authored Search pressure triggers after item discovery', () {
    final profile = SuroyBook1ObjectivePressureCatalog.forObjective(
      SuroyBook1StoryObjectiveRegistry.firstSearchObjectiveId,
    );

    expect(profile, isNotNull);
    expect(profile!.waves, hasLength(1));
    expect(
      profile.waves.single.trigger,
      SuroyObjectivePressureTrigger.onItemFound,
    );
  });
}

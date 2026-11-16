import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_gameplay.dart';
import 'package:pisonet_adventures/features/suroy/presentation/suroy_holy_rain_presentation.dart';

void main() {
  test('M12 maps exposed Leviathan to first Holy Rain presentation', () {
    const gameplay = SuroyClimaxGameplayState(
      leviathan: SuroyLeviathanState(
        phase: SuroyLeviathanPhase.exposed,
        holyRainStrikes: 1,
        anchorHex: 19,
        visualFootprintHexes: <int>[9, 10, 19, 20, 29, 30],
      ),
      kaptanCanAct: true,
      finished: false,
    );

    final presentation = SuroyHolyRainPresentation.fromGameplay(gameplay);
    expect(presentation.stage, SuroyHolyRainVisualStage.shroudBroken);
    expect(presentation.showShroudBreak, isTrue);
    expect(presentation.showDefeatDissolve, isFalse);
  });

  test('M12 maps defeated Leviathan to finishing dissolve presentation', () {
    const gameplay = SuroyClimaxGameplayState(
      leviathan: SuroyLeviathanState(
        phase: SuroyLeviathanPhase.defeated,
        holyRainStrikes: 2,
        anchorHex: 19,
        visualFootprintHexes: <int>[9, 10, 19, 20, 29, 30],
      ),
      kaptanCanAct: false,
      finished: true,
    );

    final presentation = SuroyHolyRainPresentation.fromGameplay(gameplay);
    expect(presentation.stage, SuroyHolyRainVisualStage.leviathanDefeated);
    expect(presentation.showDefeatDissolve, isTrue);
    expect(presentation.rainIntensity, 1);
  });
}

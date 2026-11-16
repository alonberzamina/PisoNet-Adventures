import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_scenario.dart';

void main() {
  test('M72 Escape and Ritual expose explicit legal completion conditions', () {
    final escape = SuroyReplayScenarioCatalog.escape().objective;
    final ritual = SuroyReplayScenarioCatalog.ritualDisruption().objective;

    expect(escape.extractionHex, 27);
    expect(escape.timeLimitRounds, isNotNull);
    expect(escape.timeLimitRounds!, greaterThan(0));

    expect(ritual.ritualHexes, {5, 13, 21});
    expect(ritual.requiredRitualDisruptions, greaterThan(0));
    expect(
      ritual.requiredRitualDisruptions,
      lessThanOrEqualTo(ritual.ritualHexes.length),
    );
  });
}

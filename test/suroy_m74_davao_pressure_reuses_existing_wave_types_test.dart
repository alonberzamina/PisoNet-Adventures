import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'package:pisonet_adventures/features/suroy/objectives/domain/suroy_objective_pressure.dart';

void main() {
  test('M74 Davao has exactly three existing onHoldProgress pressure waves', () {
    final waves = SuroyBook1EndgameDavaoProfile.pressure.waves;
    expect(waves.length, 3);
    expect(waves.map((wave) => wave.sequence), <int>[1, 2, 3]);
    expect(
      waves.every(
        (wave) => wave.trigger == SuroyObjectivePressureTrigger.onHoldProgress,
      ),
      isTrue,
    );
  });
}

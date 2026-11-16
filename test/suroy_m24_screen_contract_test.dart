import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M24 Court15 battle screen exposes player-facing runtime controls', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_bakunawa_final_battle_screen.dart',
    ).readAsStringSync();

    expect(source.contains('assets/courts/approved_siquijor_map_v2.png'), isTrue);
    expect(source.contains("Key('m24_kaptan_token')"), isTrue);
    expect(source.contains("Key('m24_begin_battle')"), isTrue);
    expect(source.contains("Key('m24_holy_rain')"), isTrue);
    expect(source.contains("Key('m24_survive_round')"), isTrue);
    expect(source.contains("Key('m24_objective')"), isTrue);
  });
}

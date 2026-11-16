import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M62 remains Suroy Replay isolated', () {
    final source=File('lib/features/suroy/replay/domain/suroy_replay_gaba_tactical_runtime.dart').readAsStringSync();
    expect(source.contains('DulaMatchController'),isFalse);
    expect(source.contains('LocalDula'),isFalse);
    expect(source.contains('dula_ai'),isFalse);
    expect(source.contains('SuroyCampaignState'),isFalse);
  });
}

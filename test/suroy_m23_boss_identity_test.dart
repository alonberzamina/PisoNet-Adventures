import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_final_boss_identity.dart';

void main() {
  test('M23 formalizes Leviathan prototype as GABA Bakunawa for Book 1', () {
    expect(SuroyFinalBossIdentity.id, 'gaba_bakunawa');
    expect(SuroyFinalBossIdentity.storyName, 'BAKUNAWA');
    expect(SuroyFinalBossIdentity.manifestationName, 'GABA BAKUNAWA');
    expect(SuroyFinalBossIdentity.legacyPrototypeAlias, 'leviathan');
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/kaptan_endgame_definition.dart';

void main() {
  test('M3 KAPTAN keeps manifestation gameplay and story identities separate', () {
    final identity = kaptanEndgameIdentity;
    expect(identity.beingId, 'kaptan');
    expect(identity.manifestationIdentityId, isNot(identity.gameplayIdentityId));
    expect(identity.manifestationIdentityId, isNot(identity.storyIdentityId));
    expect(identity.gameplayIdentityId, isNot(identity.storyIdentityId));
  });
}

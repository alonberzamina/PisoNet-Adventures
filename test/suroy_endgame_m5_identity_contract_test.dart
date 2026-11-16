import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_climax_encounter.dart';

void main() {
  test('M5 keeps KAPTAN and Leviathan gameplay/story identities explicit', () {
    expect(kaptanClimaxIdentityMatchesManifestation, isTrue);
    expect(kaptanLeviathanClimaxHeroIdentity.beingId, 'kaptan');
    expect(kaptanLeviathanClimaxHeroIdentity.gameplayIdentityId,
        'kaptan_leviathan_climax_gameplay');
    expect(leviathanClimaxOpponentIdentity.beingId, 'leviathan');
    expect(leviathanClimaxOpponentIdentity.gameplayIdentityId,
        'leviathan_suroy_climax_gameplay');
    expect(leviathanClimaxOpponentIdentity.storyIdentityId, 'story_leviathan');
  });
}

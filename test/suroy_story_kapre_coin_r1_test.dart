import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/tray/domain/suroy_tray_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter16_story_opening.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  const legacy = SuroyTraySnapshot(coinQuantities: <String, int>{
    'being:aswang': 1, 'being:tikbalang': 1, 'being:duwende': 1,
    'being:kapre': 1, 'story:gold_kaptan': 1,
  });
  test('Story tray omits Kapre without changing a legacy save signature', () {
    final signature = legacy.signature;
    final view = legacy.forBattlePresentation(storyMode: true);
    expect(view.quantityFor('being:kapre'), 0);
    expect(view.quantityFor('being:aswang'), 1);
    expect(view.quantityFor('being:tikbalang'), 1);
    expect(view.quantityFor('being:duwende'), 1);
    expect(view.quantityFor('story:gold_kaptan'), 1);
    expect(legacy.signature, signature);
    expect(legacy.quantityFor('being:kapre'), 1);
  });
  test('Free Suroy retains the original tray and Kapre Coin', () {
    expect(legacy.forBattlePresentation(storyMode: false), same(legacy));
    expect(legacy.forBattlePresentation(storyMode: false)
        .quantityFor('being:kapre'), 1);
  });
  test('new Story starts with three Coins and four authored allies', () {
    const opening = SuroyChapter16StoryOpening();
    expect(opening.tray.totalCount, 3);
    expect(opening.tray.quantityFor('being:kapre'), 0);
    expect(opening.party.activeBeings, hasLength(4));
    expect(opening.party.activeBeings.where((being) =>
        being.kind == SuroyPlayerBeingKind.kapre), hasLength(1));
  });
}

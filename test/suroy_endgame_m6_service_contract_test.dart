import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_post_battle_story.dart';

void main() {
  test('M6 endgame story definition keeps Chapter 20 before Epilogue', () {
    const d = suroyEndgamePostBattleStoryDefinition;
    expect(d.victoryResultId, 'leviathan_defeated');
    expect(d.failureResultId, 'leviathan_prevails');
    expect(d.aftermathChapterId, 'chapter_20');
    expect(d.epilogueChapterId, 'epilogue');
    expect(d.chapter20ReadyFlagId, isNot(d.chapter20CompleteFlagId));
  });
}

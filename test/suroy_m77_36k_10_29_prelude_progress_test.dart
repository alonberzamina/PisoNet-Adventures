import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/data/suroy_persistence_codec.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_campaign_state.dart';
import 'package:pisonet_adventures/features/suroy/domain/suroy_chapter16_prelude_progress.dart';

void main() {
  const campaign = SuroyCampaignState(campaignId: 'suroy_story',
    currentChapterId: 'chapter_16', currentStoryNodeId: 'chapter16_siquijor_leviathan',
    activeCheckpointId: 'ch16.siquijor.pre_teleport', storyFlags: <String>{'earlier.story.event'});
  test('manual panels and all beats round trip through the existing campaign codec', () {
    var current = campaign;
    var progress = SuroyChapter16PreludeProgress.read(current);
    final visited = <String>[];
    for (var step = 0; step < 20; step++) {
      visited.add('${progress.beat}:${progress.panel}');
      current = progress.stamp(current);
      final encoded = const SuroyPersistenceCodec().encodeCampaign(current);
      final decoded = const SuroyPersistenceCodec().decodeCampaign(encoded);
      expect(decoded.activeCheckpointId, campaign.activeCheckpointId);
      expect(decoded.storyFlags, contains('earlier.story.event'));
      expect(decoded.storyFlags.where((f) => f.startsWith(SuroyChapter16PreludeProgress.prefix)), hasLength(1));
      final resumed = SuroyChapter16PreludeProgress.read(decoded);
      expect(resumed.beat, progress.beat);
      expect(resumed.panel, progress.panel);
      progress = resumed.advance();
    }
    expect(visited, <String>[
      for (var beat = 0; beat <= 12; beat++) '$beat:0',
      '13:0', '13:1', '13:2', '13:3', '14:0', '15:0', '16:0',
    ]);
    expect(progress.beat, 16);
    expect(progress.panel, 0);
  });
  for (final flags in <Set<String>>[
    <String>{'ch16.siquijor.prelude.v2.0.0'},
    <String>{'ch16.siquijor.prelude.v1.17.0'},
    <String>{'ch16.siquijor.prelude.v1.13.4'},
    <String>{'ch16.siquijor.prelude.v1.12.1'},
    <String>{'ch16.siquijor.prelude.v1.0.0', 'ch16.siquijor.prelude.v1.1.0'},
  ]) {
    test('invalid or ambiguous progress is rejected without resetting it: $flags', () {
      final invalid = campaign.copyWith(storyFlags: flags);
      expect(() => SuroyChapter16PreludeProgress.read(invalid), throwsFormatException);
      expect(invalid.storyFlags, flags);
    });
  }
}

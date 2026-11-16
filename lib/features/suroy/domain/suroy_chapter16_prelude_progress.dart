import 'suroy_campaign_state.dart';

/// Progress is part of the same campaign record as activeCheckpointId.
/// It does not introduce another encounter or save repository.
class SuroyChapter16PreludeProgress {
  const SuroyChapter16PreludeProgress({this.beat = 0, this.panel = 0});
  final int beat;
  final int panel;
  static const prefix = 'ch16.siquijor.prelude.';
  String get flag => '${prefix}v1.$beat.$panel';

  static SuroyChapter16PreludeProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((f) => f.startsWith(prefix)).toList();
    if (flags.isEmpty) return const SuroyChapter16PreludeProgress();
    if (flags.length != 1) throw const FormatException('Ambiguous cutscene progress.');
    final match = RegExp(r'^ch16\.siquijor\.prelude\.v1\.(\d+)\.(\d+)$').firstMatch(flags.single);
    if (match == null) throw const FormatException('Invalid cutscene progress.');
    final beat = int.parse(match[1]!);
    final panel = int.parse(match[2]!);
    if (beat < 0 || beat > 16 || panel < 0 || panel > 3 || (beat != 13 && panel != 0)) {
      throw const FormatException('Invalid cutscene position.');
    }
    return SuroyChapter16PreludeProgress(beat: beat, panel: panel);
  }

  SuroyChapter16PreludeProgress advance() => beat == 13 && panel < 3
      ? SuroyChapter16PreludeProgress(beat: beat, panel: panel + 1)
      : SuroyChapter16PreludeProgress(beat: beat < 16 ? beat + 1 : 16);

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
    storyFlags: <String>{
      ...campaign.storyFlags.where((f) => !f.startsWith(prefix)), flag,
    },
  );
}

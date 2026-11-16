import 'suroy_campaign_state.dart';

/// Campaign-owned next unread panel. Historical boss saves omit the intro.
class SuroyManananggalSceneProgress {
  const SuroyManananggalSceneProgress({required this.introduction, this.panel = 0})
      : assert(panel >= 0 && panel <= 4);
  final bool introduction;
  final int panel;
  bool get complete => panel == 4;
  String get prefix => introduction ? 'ch16.manananggal.introduction.' : 'ch16.manananggal.defeat_scene.';

  static SuroyManananggalSceneProgress? read(SuroyCampaignState campaign, {required bool introduction}) {
    final initial = SuroyManananggalSceneProgress(introduction: introduction);
    final flags = campaign.storyFlags.where((f) => f.startsWith(initial.prefix)).toList();
    if (flags.isEmpty) return introduction ? null : initial;
    if (flags.length != 1) throw const FormatException('Ambiguous Manananggal scene progress.');
    final suffix = flags.single.substring(initial.prefix.length);
    final match = RegExp(r'^v1\.([0-4])$').firstMatch(suffix);
    if (match == null) throw const FormatException('Invalid Manananggal scene progress.');
    return SuroyManananggalSceneProgress(introduction: introduction, panel: int.parse(match[1]!));
  }
  SuroyManananggalSceneProgress advance() => SuroyManananggalSceneProgress(
    introduction: introduction, panel: complete ? 4 : panel + 1);
  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(storyFlags: <String>{
    ...campaign.storyFlags.where((f) => !f.startsWith(prefix)), '${prefix}v1.$panel',
  });
}

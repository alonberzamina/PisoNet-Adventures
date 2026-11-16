import 'suroy_campaign_state.dart';

/// Next unread panel in the existing campaign; four means destination retry.
class SuroyTiyanakDefeatProgress {
  const SuroyTiyanakDefeatProgress({this.panel = 0})
      : assert(panel >= 0 && panel <= 4);
  final int panel;
  static const prefix = 'ch16.tiyanak.defeat_scene.';
  bool get complete => panel == 4;

  static SuroyTiyanakDefeatProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((flag) => flag.startsWith(prefix)).toList();
    if (flags.isEmpty) return const SuroyTiyanakDefeatProgress();
    if (flags.length != 1) throw const FormatException('Ambiguous Tiyanak scene progress.');
    final match = RegExp(r'^ch16\.tiyanak\.defeat_scene\.v1\.([0-4])$').firstMatch(flags.single);
    if (match == null) throw const FormatException('Invalid Tiyanak scene progress.');
    return SuroyTiyanakDefeatProgress(panel: int.parse(match[1]!));
  }

  SuroyTiyanakDefeatProgress advance() =>
      SuroyTiyanakDefeatProgress(panel: complete ? 4 : panel + 1);

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
    storyFlags: <String>{
      ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
      '${prefix}v1.$panel',
    },
  );
}

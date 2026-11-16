import 'suroy_campaign_state.dart';

/// Next unread VN line. Absent means a historical boss save, not a new intro.
class SuroyTiyanakIntroductionProgress {
  const SuroyTiyanakIntroductionProgress({this.line = 0})
      : assert(line >= 0 && line <= 4);
  final int line;
  static const prefix = 'ch16.tiyanak.introduction.';
  bool get complete => line == 4;

  static SuroyTiyanakIntroductionProgress? read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((flag) => flag.startsWith(prefix)).toList();
    if (flags.isEmpty) return null;
    if (flags.length != 1) throw const FormatException('Ambiguous Tiyanak introduction.');
    final match = RegExp(r'^ch16\.tiyanak\.introduction\.v1\.([0-4])$').firstMatch(flags.single);
    if (match == null) throw const FormatException('Invalid Tiyanak introduction.');
    return SuroyTiyanakIntroductionProgress(line: int.parse(match[1]!));
  }

  SuroyTiyanakIntroductionProgress advance() =>
      SuroyTiyanakIntroductionProgress(line: complete ? 4 : line + 1);

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
    storyFlags: <String>{
      ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
      '${prefix}v1.$line',
    },
  );
}

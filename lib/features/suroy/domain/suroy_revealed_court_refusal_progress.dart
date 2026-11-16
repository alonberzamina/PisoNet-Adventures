import 'suroy_campaign_state.dart';

/// Campaign-owned cursor for the ten revised revealed-Court dialogue lines.
class SuroyRevealedCourtRefusalProgress {
  const SuroyRevealedCourtRefusalProgress({this.line = 0})
      : assert(line >= 0 && line <= lineCount);

  static const int lineCount = 10;
  static const String prefix = 'ch18.revealed_court_refusal.';
  static const String cursorPrefix = '${prefix}v2.';

  final int line;

  bool get complete => line == lineCount;

  static SuroyRevealedCourtRefusalProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags
        .where((flag) => flag.startsWith(prefix))
        .toList(growable: false);
    if (flags.isEmpty) return const SuroyRevealedCourtRefusalProgress();
    if (flags.length != 1) {
      throw const FormatException('Ambiguous revealed-Court refusal progress.');
    }
    // The nine-line v1 script has different dialogue. A partially played v1
    // exchange starts the revised script at its beginning; the factory keeps
    // already completed v1 saves complete using their durable one-shot ID.
    if (RegExp(r'^ch18\.revealed_court_refusal\.v1\.[0-9]$')
        .hasMatch(flags.single)) {
      return const SuroyRevealedCourtRefusalProgress();
    }
    final match = RegExp(
      r'^ch18\.revealed_court_refusal\.v2\.(10|[0-9])$',
    ).firstMatch(flags.single);
    if (match == null) {
      throw const FormatException('Invalid revealed-Court refusal progress.');
    }
    return SuroyRevealedCourtRefusalProgress(line: int.parse(match[1]!));
  }

  static bool hasLegacyCompletion(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags
        .where((flag) => flag.startsWith(prefix))
        .toList(growable: false);
    return flags.length == 1 && flags.single == '${prefix}v1.9';
  }

  SuroyRevealedCourtRefusalProgress advance() =>
      SuroyRevealedCourtRefusalProgress(
        line: complete ? lineCount : line + 1,
      );

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
          '$cursorPrefix$line',
        },
      );
}

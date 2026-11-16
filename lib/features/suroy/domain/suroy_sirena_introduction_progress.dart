import 'suroy_campaign_state.dart';

/// Campaign-owned cursor for the Court-native Sirena dialogue.
///
/// An absent flag means line zero is pending. The original v1 completion flag
/// remains canonical so already-acknowledged K.10.58.1 saves never replay the
/// revised presentation.
class SuroySirenaIntroductionProgress {
  const SuroySirenaIntroductionProgress({this.line = 0})
      : assert(line >= 0 && line <= lineCount);

  static const int lineCount = 4;
  final int line;
  bool get acknowledged => line == lineCount;

  static const prefix = 'ch17.sirena.introduction.';
  static const completeFlag = '${prefix}v1.complete';
  static const cursorPrefix = '${prefix}v2.';

  static SuroySirenaIntroductionProgress read(
    SuroyCampaignState campaign,
  ) {
    final flags = campaign.storyFlags
        .where((flag) => flag.startsWith(prefix))
        .toList();
    if (flags.isEmpty) return const SuroySirenaIntroductionProgress();
    if (flags.length != 1) {
      throw const FormatException('Invalid Sirena introduction progress.');
    }
    final flag = flags.single;
    if (flag == completeFlag) {
      return const SuroySirenaIntroductionProgress(line: lineCount);
    }
    final match = RegExp(
      r'^ch17\.sirena\.introduction\.v2\.([1-3])$',
    ).firstMatch(flag);
    if (match == null) {
      throw const FormatException('Invalid Sirena introduction progress.');
    }
    return SuroySirenaIntroductionProgress(line: int.parse(match[1]!));
  }

  SuroySirenaIntroductionProgress advance() =>
      SuroySirenaIntroductionProgress(
        line: acknowledged ? lineCount : line + 1,
      );

  SuroySirenaIntroductionProgress acknowledge() =>
      const SuroySirenaIntroductionProgress(line: lineCount);

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
          if (acknowledged)
            completeFlag
          else if (line > 0)
            '$cursorPrefix$line',
        },
      );
}

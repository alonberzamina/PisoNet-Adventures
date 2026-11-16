import 'suroy_campaign_state.dart';

/// Campaign-owned counter for the Chapter 18 trio Last Stand.
///
/// One step is committed only after a complete hostile response. Reaching the
/// third response, or losing every remaining member of the trio during an
/// earlier response, arms the following Coin Shine story transition without
/// treating the authored overwhelm as an ordinary Story failure.
class SuroyTrioLastStandProgress {
  const SuroyTrioLastStandProgress({this.responsesCompleted = 0})
      : assert(
          responsesCompleted >= 0 &&
              responsesCompleted <= requiredResponses,
        );

  static const int requiredResponses = 3;
  static const String prefix = 'ch18.trio.last_stand.';
  static const String cursorPrefix = '${prefix}v1.';
  // Deliberately outside [prefix] so historical K.10.62 assertions that count
  // the singular response cursor remain valid.
  static const String endurancePrefix = 'ch18.trio.last_stand_endurance.';

  final int responsesCompleted;

  bool get complete => responsesCompleted == requiredResponses;

  static SuroyTrioLastStandProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags
        .where(
          (flag) =>
              flag.startsWith(prefix) &&
              !flag.startsWith(endurancePrefix),
        )
        .toList(growable: false);
    if (flags.isEmpty) return const SuroyTrioLastStandProgress();
    if (flags.length != 1) {
      throw const FormatException('Ambiguous trio Last Stand progress.');
    }
    final match = RegExp(
      r'^ch18\.trio\.last_stand\.v1\.([0-3])$',
    ).firstMatch(flags.single);
    if (match == null) {
      throw const FormatException('Invalid trio Last Stand progress.');
    }
    return SuroyTrioLastStandProgress(
      responsesCompleted: int.parse(match[1]!),
    );
  }

  SuroyTrioLastStandProgress advance({bool overwhelmed = false}) =>
      SuroyTrioLastStandProgress(
        responsesCompleted: overwhelmed
            ? requiredResponses
            : (responsesCompleted + 1)
                .clamp(0, requiredResponses)
                .toInt(),
      );

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where(
            (flag) =>
                !flag.startsWith(prefix) ||
                flag.startsWith(endurancePrefix),
          ),
          '$cursorPrefix$responsesCompleted',
        },
      );
}

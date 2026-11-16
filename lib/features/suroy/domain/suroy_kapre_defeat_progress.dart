import 'suroy_campaign_state.dart';

/// Campaign-owned cursor for the Chapter 17 false-victory and Kapre ambush.
class SuroyKapreDefeatProgress {
  const SuroyKapreDefeatProgress({this.stage = 0})
      : assert(stage >= 0 && stage <= completeStage);

  static const int lineCount = 6;
  static const int ambushArmedStage = lineCount;
  static const int completeStage = lineCount + 1;
  static const String prefix = 'ch17.kapre.defeat_scene.';
  static const String cursorPrefix = '${prefix}v2.';

  final int stage;

  int get line => stage.clamp(0, lineCount - 1).toInt();
  bool get showingDialogue => stage < lineCount;
  bool get ambushArmed => stage == ambushArmedStage;
  bool get complete => stage == completeStage;

  static SuroyKapreDefeatProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags
        .where((flag) => flag.startsWith(prefix))
        .toList(growable: false);
    if (flags.isEmpty) return const SuroyKapreDefeatProgress();
    if (flags.length != 1) {
      throw const FormatException('Ambiguous Kapre defeat progress.');
    }
    final current = RegExp(
      r'^ch17\.kapre\.defeat_scene\.v2\.([0-7])$',
    ).firstMatch(flags.single);
    if (current != null) {
      return SuroyKapreDefeatProgress(stage: int.parse(current[1]!));
    }
    final legacy = RegExp(
      r'^ch17\.kapre\.defeat_scene\.v1\.([0-4])$',
    ).firstMatch(flags.single);
    if (legacy == null) {
      throw const FormatException('Invalid Kapre defeat progress.');
    }
    final legacyLine = int.parse(legacy[1]!);
    return SuroyKapreDefeatProgress(
      stage: legacyLine == 4 ? completeStage : legacyLine,
    );
  }

  SuroyKapreDefeatProgress advance() => SuroyKapreDefeatProgress(
        stage: complete ? completeStage : stage + 1,
      );

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where(
            (flag) => !flag.startsWith(prefix),
          ),
          '$cursorPrefix$stage',
        },
      );
}

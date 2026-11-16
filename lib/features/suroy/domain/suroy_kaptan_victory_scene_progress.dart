import 'suroy_campaign_state.dart';

/// Chapter 19's completed battle remains saved while the victory scene plays.
/// A missing cursor on an older victorious save starts the scene at panel one.
class SuroyKaptanVictorySceneProgress {
  const SuroyKaptanVictorySceneProgress(this.step);

  static const panelCount = 4;
  static const dialogueCount = 3;
  static const stepCount = panelCount + dialogueCount;
  static const prefix = 'ch19.kaptan_victory_scene.v1.';

  final int step;
  bool get inPanels => step < panelCount;
  bool get complete => step >= stepCount;

  static SuroyKaptanVictorySceneProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((flag) => flag.startsWith(prefix));
    if (flags.isEmpty) return const SuroyKaptanVictorySceneProgress(0);
    if (flags.length != 1) {
      throw const FormatException('Ambiguous Kaptan victory scene cursor.');
    }
    final value = int.tryParse(flags.single.substring(prefix.length));
    if (value == null || value < 0 || value > stepCount) {
      throw const FormatException('Invalid Kaptan victory scene cursor.');
    }
    return SuroyKaptanVictorySceneProgress(value);
  }

  SuroyCampaignState advance(SuroyCampaignState campaign) {
    if (complete) throw StateError('Kaptan victory scene is complete.');
    return campaign.copyWith(storyFlags: <String>{
      ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
      '$prefix${step + 1}',
    });
  }
}

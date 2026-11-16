import 'suroy_campaign_state.dart';

/// The confirmed choice is a handoff marker. It does not spend the Coin.
class SuroyKaptanCoinTutorialProgress {
  const SuroyKaptanCoinTutorialProgress(this.step)
      : assert(step >= 0 && step <= 4);

  static const coinKey = 'story:gold_kaptan';
  static const prefix = 'ch18.kaptan_coin_tutorial.v1.';
  final int step;
  bool get armed => step == 4;

  static SuroyKaptanCoinTutorialProgress? read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((flag) => flag.startsWith(prefix));
    if (flags.isEmpty) return null;
    if (flags.length != 1) {
      throw const FormatException('Ambiguous Kaptan Coin tutorial cursor.');
    }
    final match = RegExp(r'^ch18\.kaptan_coin_tutorial\.v1\.([0-4])$')
        .firstMatch(flags.single);
    if (match == null) {
      throw const FormatException('Invalid Kaptan Coin tutorial cursor.');
    }
    return SuroyKaptanCoinTutorialProgress(int.parse(match[1]!));
  }

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
          '$prefix$step',
        },
      );

  SuroyKaptanCoinTutorialProgress advance() {
    if (armed) throw StateError('Tribute is already armed.');
    return SuroyKaptanCoinTutorialProgress(step + 1);
  }
}

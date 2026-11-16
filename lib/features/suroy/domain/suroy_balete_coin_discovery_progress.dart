import 'suroy_campaign_state.dart';

/// Campaign-owned cursor for the four K.10.69 Balete discovery panels.
class SuroyBaleteCoinDiscoveryProgress {
  const SuroyBaleteCoinDiscoveryProgress({this.panel = 0})
      : assert(panel >= 0 && panel <= panelCount);

  static const int panelCount = 4;
  static const String prefix = 'ch18.balete_coin_discovery.';
  static const String cursorPrefix = '${prefix}v1.';

  final int panel;

  bool get complete => panel == panelCount;

  static SuroyBaleteCoinDiscoveryProgress read(
    SuroyCampaignState campaign,
  ) {
    final flags = campaign.storyFlags
        .where((flag) => flag.startsWith(prefix))
        .toList(growable: false);
    if (flags.isEmpty) return const SuroyBaleteCoinDiscoveryProgress();
    if (flags.length != 1) {
      throw const FormatException('Ambiguous Balete discovery progress.');
    }
    final match = RegExp(
      r'^ch18\.balete_coin_discovery\.v1\.([0-4])$',
    ).firstMatch(flags.single);
    if (match == null) {
      throw const FormatException('Invalid Balete discovery progress.');
    }
    return SuroyBaleteCoinDiscoveryProgress(
      panel: int.parse(match[1]!),
    );
  }

  SuroyBaleteCoinDiscoveryProgress advance() =>
      SuroyBaleteCoinDiscoveryProgress(
        panel: complete ? panelCount : panel + 1,
      );

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where(
            (flag) => !flag.startsWith(prefix),
          ),
          '$cursorPrefix$panel',
        },
      );
}

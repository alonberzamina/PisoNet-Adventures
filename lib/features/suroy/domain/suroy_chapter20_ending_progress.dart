import 'suroy_campaign_state.dart';

abstract final class SuroyChapter20FarewellScript {
  static const speakers = <String>[
    'BOY', 'NANAI', 'BOY', 'KAPTAN',
    'KAPTAN', 'BOY', 'NANAI', 'BOY',
  ];
  static const messages = <String>[
    'It’s over.',
    'Yes. Listen to the Court.',
    'They should be here to see it.',
    'They stood with you when the sky was darkest. I heard them.',
    'My part in this battle is done.',
    'Thank you, Kaptan.',
    'Come, Boy.',
    'I’m coming.',
  ];
}

/// One durable cursor across the final live Court farewell and Chapter 20
/// credits. Older Chapter 20 saves begin at the first credit panel.
class SuroyChapter20EndingProgress {
  const SuroyChapter20EndingProgress(this.step);

  static const prefix = 'ch20.ending.v1.';
  static const farewellCount = 8;
  static const creditPanelCount = 5;
  static const stepCount = farewellCount + creditPanelCount;

  final int step;
  bool get inFarewell => step < farewellCount;
  bool get creditsComplete => step >= stepCount;
  int get creditPanel =>
      (step - farewellCount).clamp(0, creditPanelCount - 1).toInt();

  static SuroyChapter20EndingProgress read(SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((flag) => flag.startsWith(prefix));
    if (flags.isEmpty) {
      return SuroyChapter20EndingProgress(
        campaign.currentChapterId == 'chapter_20' ? farewellCount : 0,
      );
    }
    if (flags.length != 1) {
      throw const FormatException('Ambiguous Chapter 20 ending cursor.');
    }
    final step = int.tryParse(flags.single.substring(prefix.length));
    if (step == null || step < 0 || step > stepCount ||
        (campaign.currentChapterId == 'chapter_20' && step < farewellCount)) {
      throw const FormatException('Invalid Chapter 20 ending cursor.');
    }
    return SuroyChapter20EndingProgress(step);
  }

  SuroyCampaignState advance(SuroyCampaignState campaign) {
    if (creditsComplete) throw StateError('Chapter 20 ending is complete.');
    return campaign.copyWith(storyFlags: <String>{
      ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
      '$prefix${step + 1}',
    });
  }
}

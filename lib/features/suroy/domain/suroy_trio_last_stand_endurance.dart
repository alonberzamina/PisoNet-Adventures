import 'suroy_campaign_state.dart';
import 'suroy_trio_last_stand_progress.dart';

/// K.10.64's persisted pressure-beat cursor for Trio Last Stand.
///
/// The original three-response counter remains authoritative for the Story
/// checkpoint. This companion cursor makes every response contain two real
/// combat beats without changing GABA HP. It also records which of the three
/// approved Nanai boundary hints belongs to the committed response.
///
/// Historical K.10.62/K.10.63 saves have no endurance flag. They resume at
/// beat one of their next incomplete response; completed saves remain complete
/// for the later K.10.68 migration.
class SuroyTrioLastStandEnduranceProgress {
  const SuroyTrioLastStandEnduranceProgress({
    required this.activeResponse,
    required this.activePressureBeat,
    required this.nanaiHintsDelivered,
  })  : assert(activeResponse >= 1 && activeResponse <= requiredResponses),
        assert(
          activePressureBeat >= 1 &&
              activePressureBeat <= requiredPressureBeatsPerResponse,
        ),
        assert(
          nanaiHintsDelivered >= 0 &&
              nanaiHintsDelivered <= activeResponse,
        );

  static const int requiredResponses =
      SuroyTrioLastStandProgress.requiredResponses;
  static const int requiredPressureBeatsPerResponse = 2;
  static const String prefix =
      SuroyTrioLastStandProgress.endurancePrefix;
  static const String cursorPrefix = '${prefix}v1.';

  final int activeResponse;
  final int activePressureBeat;
  final int nanaiHintsDelivered;

  static const initial = SuroyTrioLastStandEnduranceProgress(
    activeResponse: 1,
    activePressureBeat: 1,
    nanaiHintsDelivered: 1,
  );

  static SuroyTrioLastStandEnduranceProgress read(
    SuroyCampaignState campaign,
  ) {
    final flags = campaign.storyFlags
        .where((flag) => flag.startsWith(prefix))
        .toList(growable: false);
    if (flags.isEmpty) {
      return fromLegacy(SuroyTrioLastStandProgress.read(campaign));
    }
    if (flags.length != 1) {
      throw const FormatException('Ambiguous trio endurance progress.');
    }
    final match = RegExp(
      r'^ch18\.trio\.last_stand_endurance\.v1\.([1-3])\.([1-2])\.([0-3])$',
    ).firstMatch(flags.single);
    if (match == null) {
      throw const FormatException('Invalid trio endurance progress.');
    }
    final progress = SuroyTrioLastStandEnduranceProgress(
      activeResponse: int.parse(match[1]!),
      activePressureBeat: int.parse(match[2]!),
      nanaiHintsDelivered: int.parse(match[3]!),
    );
    if (progress.nanaiHintsDelivered != progress.activeResponse) {
      throw const FormatException(
        'Trio endurance hint cursor does not match its response.',
      );
    }
    return progress;
  }

  static SuroyTrioLastStandEnduranceProgress fromLegacy(
    SuroyTrioLastStandProgress legacy,
  ) {
    if (legacy.complete) {
      return const SuroyTrioLastStandEnduranceProgress(
        activeResponse: requiredResponses,
        activePressureBeat: requiredPressureBeatsPerResponse,
        nanaiHintsDelivered: requiredResponses,
      );
    }
    final response = legacy.responsesCompleted + 1;
    return SuroyTrioLastStandEnduranceProgress(
      activeResponse: response,
      activePressureBeat: 1,
      nanaiHintsDelivered: response,
    );
  }

  SuroyTrioLastStandEnduranceProgress openSecondPressureBeat() {
    if (activePressureBeat != 1) {
      throw StateError('The second Last Stand pressure beat is already open.');
    }
    return SuroyTrioLastStandEnduranceProgress(
      activeResponse: activeResponse,
      activePressureBeat: 2,
      nanaiHintsDelivered: nanaiHintsDelivered,
    );
  }

  SuroyTrioLastStandEnduranceProgress openNextResponse() {
    if (activePressureBeat != requiredPressureBeatsPerResponse ||
        activeResponse >= requiredResponses) {
      throw StateError('The next Last Stand response is not available.');
    }
    final response = activeResponse + 1;
    return SuroyTrioLastStandEnduranceProgress(
      activeResponse: response,
      activePressureBeat: 1,
      nanaiHintsDelivered: response,
    );
  }

  SuroyCampaignState stamp(SuroyCampaignState campaign) =>
      campaign.copyWith(
        storyFlags: <String>{
          ...campaign.storyFlags.where(
            (flag) => !flag.startsWith(prefix),
          ),
          '$cursorPrefix$activeResponse.$activePressureBeat.'
              '$nanaiHintsDelivered',
        },
      );
}

/// Exactly three child-readable Nanai messages, one per response boundary.
abstract final class SuroyTrioLastStandNanaiHints {
  static const messages = <int, String>{
    1: 'NANAI — Stay close. Do not scatter—protect one another.',
    2: 'NANAI — Break the nearest threat, then move together. '
        'Do not let them divide you.',
    3: 'NANAI — This is the final response. Survive it, and I will '
        'tear away the fog.',
  };

  static String forResponse(int response) {
    final message = messages[response];
    if (message == null) {
      throw RangeError.range(response, 1, messages.length, 'response');
    }
    return message;
  }
}

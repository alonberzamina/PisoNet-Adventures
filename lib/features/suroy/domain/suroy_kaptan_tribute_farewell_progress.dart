import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_campaign_state.dart';

/// The Court farewell is saved in the same campaign transaction as Tribute.
/// Older Chapter 19 saves without this cursor have already passed the scene.
class SuroyKaptanTributeFarewellProgress {
  const SuroyKaptanTributeFarewellProgress({
    required this.line,
    required this.duwendeHex,
    required this.tikbalangHex,
    required this.aswangHex,
  });

  static const lineCount = 4;
  static const prefix = 'ch19.tribute_farewell.v1.';
  final int line;
  final int duwendeHex;
  final int tikbalangHex;
  final int aswangHex;

  bool get pending => line < lineCount;

  static SuroyKaptanTributeFarewellProgress read(
      SuroyCampaignState campaign) {
    final flags = campaign.storyFlags.where((f) => f.startsWith(prefix));
    if (flags.isEmpty) {
      return const SuroyKaptanTributeFarewellProgress(
        line: lineCount, duwendeHex: -1, tikbalangHex: -1, aswangHex: -1,
      );
    }
    final parts = <String, String>{};
    for (final flag in flags) {
      final rest = flag.substring(prefix.length);
      final dot = rest.lastIndexOf('.');
      if (dot < 1 || parts.containsKey(rest.substring(0, dot))) {
        throw const FormatException('Invalid Kaptan farewell cursor.');
      }
      parts[rest.substring(0, dot)] = rest.substring(dot + 1);
    }
    if (parts.length != 4 ||
        !parts.keys.toSet().containsAll(
            const <String>{'line', 'duwende', 'tikbalang', 'aswang'})) {
      throw const FormatException('Incomplete Kaptan farewell cursor.');
    }
    final line = int.tryParse(parts['line']!);
    final duwende = int.tryParse(parts['duwende']!);
    final tikbalang = int.tryParse(parts['tikbalang']!);
    final aswang = int.tryParse(parts['aswang']!);
    if (line == null || line < 0 || line > lineCount ||
        duwende == null || tikbalang == null || aswang == null ||
        <int>[duwende, tikbalang, aswang].any((hex) => hex < 0 || hex >= 30)) {
      throw const FormatException('Out-of-range Kaptan farewell cursor.');
    }
    return SuroyKaptanTributeFarewellProgress(
      line: line, duwendeHex: duwende,
      tikbalangHex: tikbalang, aswangHex: aswang,
    );
  }

  static SuroyCampaignState begin({
    required SuroyCampaignState campaign,
    required SuroyPlayerPartyState party,
    required List<String> participantIds,
  }) {
    int hexOf(SuroyPlayerBeingKind kind) {
      final matches = participantIds
          .map((id) => party.beings[id])
          .where((being) => being?.kind == kind).toList();
      if (matches.length != 1 || matches.single == null ||
          matches.single!.hex < 0 || matches.single!.hex >= 30) {
        throw StateError('The Tribute farewell needs the trio’s actual hexes.');
      }
      return matches.single!.hex;
    }
    return SuroyKaptanTributeFarewellProgress(
      line: 0, duwendeHex: hexOf(SuroyPlayerBeingKind.duwende),
      tikbalangHex: hexOf(SuroyPlayerBeingKind.tikbalang),
      aswangHex: hexOf(SuroyPlayerBeingKind.aswang),
    ).stamp(campaign);
  }

  SuroyCampaignState stamp(SuroyCampaignState campaign) => campaign.copyWith(
    storyFlags: <String>{
      ...campaign.storyFlags.where((flag) => !flag.startsWith(prefix)),
      '${prefix}line.$line',
      '${prefix}duwende.$duwendeHex',
      '${prefix}tikbalang.$tikbalangHex',
      '${prefix}aswang.$aswangHex',
    },
  );

  SuroyCampaignState advance(SuroyCampaignState campaign) {
    if (!pending) throw StateError('The Tribute farewell is complete.');
    return SuroyKaptanTributeFarewellProgress(
      line: line + 1, duwendeHex: duwendeHex,
      tikbalangHex: tikbalangHex, aswangHex: aswangHex,
    ).stamp(campaign);
  }
}

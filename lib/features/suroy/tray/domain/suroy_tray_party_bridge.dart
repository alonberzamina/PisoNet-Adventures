import '../../pve/domain/suroy_player_being.dart';
import '../../pve/domain/suroy_player_party_runtime.dart';
import 'suroy_tray_snapshot.dart';

class SuroyTrayPartyBridge {
  const SuroyTrayPartyBridge();

  static const Map<String, SuroyPlayerBeingKind> supportedBeingCoins =
      <String, SuroyPlayerBeingKind>{
    'being:aswang': SuroyPlayerBeingKind.aswang,
    'being:duwende': SuroyPlayerBeingKind.duwende,
    'being:kapre': SuroyPlayerBeingKind.kapre,
    'being:manananggal': SuroyPlayerBeingKind.manananggal,
    'being:sirena': SuroyPlayerBeingKind.sirena,
    'being:tikbalang': SuroyPlayerBeingKind.tikbalang,
    'being:tiyanak': SuroyPlayerBeingKind.tiyanak,
  };

  SuroyPlayerPartyState buildParty({
    required SuroyTraySnapshot tray,
    required int startHex,
  }) {
    var party = const SuroyPlayerPartyState();

    final entries = tray.beingEntries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));

    for (final entry in entries) {
      final kind = supportedBeingCoins[entry.key];
      if (kind == null) continue;

      for (var copy = 0; copy < entry.value; copy++) {
        party = const SuroyPlayerPartyRuntime().manifest(
          state: party,
          kind: kind,
          hex: startHex,
        );
      }
    }

    return party;
  }
}

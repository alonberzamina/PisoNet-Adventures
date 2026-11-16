import '../objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import '../objectives/domain/suroy_book1_endgame_davao_profile.dart';
import '../objectives/domain/suroy_book1_endgame_siquijor_profile.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';

/// Builds the authored allied formation used by the Book 1 endgame siege.
///
/// Existing canonical Beings are preserved (runtime id, HP and status) and
/// relocated to their authored Davao opening hexes. Missing canonical Beings
/// are manifested through the normal Suroy party runtime. This keeps M76 on
/// the existing PvE/combat state instead of drawing decorative stand-ins.
class SuroyBook1EndgameAuthoredParty {
  const SuroyBook1EndgameAuthoredParty();

  static const Set<SuroyPlayerBeingKind> canonicalKinds =
      <SuroyPlayerBeingKind>{
    SuroyPlayerBeingKind.aswang,
    SuroyPlayerBeingKind.kapre,
    SuroyPlayerBeingKind.duwende,
    SuroyPlayerBeingKind.tikbalang,
  };

  SuroyPlayerPartyState ensureDavaoOpening(SuroyPlayerPartyState party) =>
      _ensureOpening(
        party,
        aswangHex: SuroyBook1EndgameDavaoProfile.aswangStartHex,
        kapreHex: SuroyBook1EndgameDavaoProfile.kapreAnchorHex,
        duwendeHex: SuroyBook1EndgameDavaoProfile.duwendeStartHex,
        tikbalangHex: SuroyBook1EndgameDavaoProfile.tikbalangStartHex,
      );

  SuroyPlayerPartyState ensureBiringanOpening(SuroyPlayerPartyState party) =>
      _ensureOpening(
        party,
        aswangHex: SuroyBook1EndgameBiringanProfile.aswangStartHex,
        kapreHex: SuroyBook1EndgameBiringanProfile.kapreAnchorHex,
        duwendeHex: SuroyBook1EndgameBiringanProfile.duwendeStartHex,
        tikbalangHex: SuroyBook1EndgameBiringanProfile.tikbalangStartHex,
      );

  /// Seeds canonical QA on Siquijor's authored formation so visible Hex 16
  /// remains free for Sirena's approved introduction spawn.
  SuroyPlayerPartyState ensureSiquijorOpening(SuroyPlayerPartyState party) =>
      _ensureOpening(
        party,
        aswangHex: SuroyBook1EndgameSiquijorProfile.aswangStartHex,
        kapreHex: SuroyBook1EndgameSiquijorProfile.kapreAnchorHex,
        duwendeHex: SuroyBook1EndgameSiquijorProfile.duwendeStartHex,
        tikbalangHex: SuroyBook1EndgameSiquijorProfile.tikbalangStartHex,
      );

  SuroyPlayerPartyState _ensureOpening(
    SuroyPlayerPartyState party, {
    required int aswangHex,
    required int kapreHex,
    required int duwendeHex,
    required int tikbalangHex,
  }) {
    var next = party;
    for (final entry in <(SuroyPlayerBeingKind, int)>[
      (SuroyPlayerBeingKind.aswang, aswangHex),
      (SuroyPlayerBeingKind.kapre, kapreHex),
      (SuroyPlayerBeingKind.duwende, duwendeHex),
      (SuroyPlayerBeingKind.tikbalang, tikbalangHex),
    ]) {
      next = _ensureBeing(next, entry.$1, entry.$2);
    }
    return next;
  }

  SuroyPlayerPartyState _ensureBeing(
    SuroyPlayerPartyState party,
    SuroyPlayerBeingKind kind,
    int authoredHex,
  ) {
    SuroyPlayerBeing? existing;
    for (final being in party.beings.values) {
      if (being.kind == kind && being.isActive) {
        existing = being;
        break;
      }
    }

    if (existing == null) {
      return const SuroyPlayerPartyRuntime().manifest(
        state: party,
        kind: kind,
        hex: authoredHex,
      );
    }

    if (existing.hex == authoredHex) return party;
    return const SuroyPlayerPartyRuntime().move(
      state: party,
      runtimeId: existing.runtimeId,
      destinationHex: authoredHex,
    );
  }
}

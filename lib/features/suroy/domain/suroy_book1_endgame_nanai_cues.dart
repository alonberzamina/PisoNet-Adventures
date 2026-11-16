import 'suroy_book1_endgame_phase.dart';

class SuroyBook1EndgameNanaiCues {
  const SuroyBook1EndgameNanaiCues();

  static const messages = <SuroyBook1EndgamePhase, String>{
    SuroyBook1EndgamePhase.ch16SiquijorPreTeleport:
        'Something is changing around you. Stay close and be ready.',
    SuroyBook1EndgamePhase.ch16DavaoArrival:
        'You are far from Siquijor now. This is Davao. Hold your ground.',
    SuroyBook1EndgamePhase.ch16DavaoHoldGround:
        'GABA pressure is closing in. Protect your position and endure.',
    SuroyBook1EndgamePhase.ch16DavaoTiyanakBoss:
        'The pressure is weakening, but one presence remains. Tiyanak has revealed itself.',
    SuroyBook1EndgamePhase.ch16BiringanArrival:
        'The surroundings have shifted again. You are in Biringan now. Stay together.',
    SuroyBook1EndgamePhase.ch16BiringanHoldGround:
        'This hidden place is surrounded by danger. Hold the ground.',
    SuroyBook1EndgamePhase.ch16BiringanManananggalBoss:
        'Something still lingers beyond our sight… Stay watchful.',
    SuroyBook1EndgamePhase.ch16SiquijorReturn:
        'You are back in Siquijor, but the danger has followed you home.',
    SuroyBook1EndgamePhase.ch17SiquijorHoldGround:
        'There is no time to rest. Hold Siquijor against the next wave.',
    SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss:
        'The battlefield has grown strangely quiet. Sirena is coming.',
    SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated:
        'Sirena has fallen, but the GABA are not retreating.',
    SuroyBook1EndgamePhase.ch17KapreDefeatCinematic:
        'The GABA overwhelm Kapre before the others can reach him.',
    SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand:
        'Only Aswang, Tikbalang, and Duwende remain. Hold the ground.',
    SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic:
        'This older Coin Shine checkpoint will continue through my Alitaptap reveal.',
    SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal:
        'The fog is gone. GABA are everywhere—and Bakunawa waits beyond them.',
    SuroyBook1EndgamePhase.ch19KaptanTributeCinematic:
        'Strength alone will not be enough. Listen carefully. A greater choice is before you.',
  };

  String messageFor(SuroyBook1EndgamePhase phase) => messages[phase]!;
}

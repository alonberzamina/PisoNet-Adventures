import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main() {
  test('M77.36K.6 canonical reconstruction contract is installed', () {
    final source = File('lib/features/suroy/domain/suroy_book1_endgame_runtime_reconstruction.dart').readAsStringSync();
    const required = <String>[
      'ch16SiquijorPreTeleport','ch16DavaoArrival','ch16DavaoHoldGround','ch16DavaoTiyanakBoss',
      'ch16BiringanArrival','ch16BiringanHoldGround','ch16BiringanManananggalBoss','ch16SiquijorReturn',
      'ch17SiquijorHoldGround','ch17SiquijorSirenaBoss','ch17SiquijorSirenaDefeated','ch17KapreDefeatCinematic',
      'ch18SiquijorTrioLastStand','ch18CoinShineFogClearCinematic','ch18SiquijorBakunawaReveal','ch19KaptanTributeCinematic',
      'SuroyBook1EndgamePartyRoster.trioAfterKapre','SuroyBook1EndgameBossPresence.manananggal',
      'SuroyBook1EndgameBossPresence.sirena','SuroyBook1EndgameBossPresence.bakunawaAuthoredReveal',
      'ch16.teleport.siquijor_to_davao','ch16.teleport.davao_to_biringan','ch16.teleport.biringan_to_siquijor',
      'ch17.cinematic.kapre_defeat','ch18.cinematic.coin_shine_fog_clear','ch19.cinematic.kaptan_tribute',
    ];
    for (final token in required) {
      expect(source.contains(token), isTrue, reason: 'Missing: ');
    }
    expect(source.contains('SuroyGabaBeingKind.manananggal'), isFalse);
  });
}
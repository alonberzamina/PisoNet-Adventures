import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_controller.dart';
import 'package:pisonet_adventures/features/dula/domain/dula_match_snapshot_codec.dart';
import 'package:pisonet_adventures/features/dula/local/local_dula_lan_session.dart';

LocalDulaPlayerManifest manifest(LocalDulaTrayFormat format,Map<String,int> tray)=>
    LocalDulaPlayerManifest(
      name:'PLAYER',trayCount:tray.values.fold(0,(a,b)=>a+b),
      trayFingerprint:LocalDulaLanSession.fingerprintTray(tray),
      summoningDevice:'Angkol Sling Bag',trayFormat:format,tray:tray,
    );

void main(){
  test('M2.20 room opens with Quick 5 format but Court pending',()async{
    final session=LocalDulaLanSession();
    addTearDown(session.close);
    const tray={'being:aswang':2,'trap:snare_wire':2,'power:ipo_ipo':1};
    await session.startHosting(
      player:manifest(LocalDulaTrayFormat.quick5,tray),
      fixedRoomCode:'M220CT',
      enableDiscovery:false,
    );
    expect(session.selectedTrayFormat,LocalDulaTrayFormat.quick5);
    expect(session.selectedCourt,isNull);
    expect(session.localCourtConfirmed,isFalse);
    session.proposeCourt('siquijor_hex_15');
    expect(session.selectedCourt,'siquijor_hex_15');
    expect(session.localCourtConfirmed,isTrue);
  });

  test('M2.20 keeps the established Full 12 LAN manifest compatible',(){
    const legacy=LocalDulaPlayerManifest(
      name:'PLAYER',trayCount:12,trayFingerprint:'legacy',
      summoningDevice:'Angkol Sling Bag',
    );
    final session=LocalDulaLanSession()
      ..selectedTrayFormat=LocalDulaTrayFormat.quick5
      ..localPlayer=legacy
      ..peerPlayer=legacy;
    expect(session.trayCompatible,isTrue);
    session.dispose();
  });

  test('M2.20 validates exact format, known IDs, Being minimum, and copies',(){
    expect(LocalDulaLanSession.validateTrayManifest(manifest(
      LocalDulaTrayFormat.quick5,const {'being:aswang':2,'trap:snare_wire':2,'power:ipo_ipo':1},
    )),isTrue);
    expect(LocalDulaLanSession.validateTrayManifest(manifest(
      LocalDulaTrayFormat.quick5,const {'trap:snare_wire':2,'power:ipo_ipo':2,'trap:guardian_veil':1},
    )),isFalse);
    expect(LocalDulaLanSession.validateTrayManifest(manifest(
      LocalDulaTrayFormat.quick5,const {'being:unknown':2,'being:aswang':3},
    )),isFalse);
  });

  test('M2.20 snapshot preserves private asymmetric trays and format rule',(){
    final match=DulaMatchController(
      beingTrayQuantities:const {'aswang':2},
      playerABeingTrayQuantities:const {'aswang':2},
      playerBBeingTrayQuantities:const {'sirena':1,'duwende':1},
      playerATrapTrayQuantities:const {'snare_wire':2},
      playerBPowerTrayQuantities:const {'ipo_ipo':1},
      beingEliminationVictoryEnabled:true,
    );
    final restored=DulaMatchSnapshotCodec.decode(DulaMatchSnapshotCodec.encode(match));
    expect(restored.playerABeingTrayQuantities,{'aswang':2});
    expect(restored.playerBBeingTrayQuantities,{'sirena':1,'duwende':1});
    expect(restored.playerATrapTrayQuantities,{'snare_wire':2});
    expect(restored.playerBPowerTrayQuantities,{'ipo_ipo':1});
    expect(restored.beingEliminationVictoryEnabled,isTrue);
  });

  test('Quick 5 and Standard 8 elimination can declare win or draw',(){
    final win=DulaMatchController(
      playerABeingTrayQuantities:const {'aswang':1},
      playerBBeingTrayQuantities:const {'sirena':1},
      beingEliminationVictoryEnabled:true,
    );
    win.playerBBeingCopiesUsed['sirena']=1;
    expect(win.evaluateBeingEliminationVictory(),isTrue);
    expect(win.winnerPlayerId,'player_a');

    final draw=DulaMatchController(
      playerABeingTrayQuantities:const {'aswang':1},
      playerBBeingTrayQuantities:const {'sirena':1},
      beingEliminationVictoryEnabled:true,
    );
    draw.playerABeingCopiesUsed['aswang']=1;
    draw.playerBBeingCopiesUsed['sirena']=1;
    expect(draw.evaluateBeingEliminationVictory(),isTrue);
    expect(draw.winnerPlayerId,'draw');
  });

  test('Full 12 uses the same Being elimination victory condition',(){
    final match=DulaMatchController(
      playerABeingTrayQuantities:const {'aswang':1},
      playerBBeingTrayQuantities:const {'sirena':1},
    );
    match.playerBBeingCopiesUsed['sirena']=1;
    expect(LocalDulaTrayFormat.full12.usesBeingElimination,isTrue);
    expect(match.evaluateBeingEliminationVictory(),isTrue);
    expect(match.matchOver,isTrue);
    expect(match.winnerPlayerId,'player_a');
  });
}

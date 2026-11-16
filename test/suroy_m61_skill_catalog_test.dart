import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_skill_runtime.dart';

void main() {
  test('M61 Replay exposes canonical skill sets for all seven allied Beings', () {
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.aswang)
          .map((skill) => skill.label),
      containsAll(<String>['KALMOT', 'TIK-TIK', 'BALAT-KAYO']),
    );
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.tikbalang)
          .map((skill) => skill.label),
      containsAll(<String>['SIPA', 'IKOT-IKOT', 'HAGIS-SANGA']),
    );
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.kapre)
          .map((skill) => skill.label),
      containsAll(<String>['HAMPAS', 'USOK']),
    );
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.manananggal)
          .map((skill) => skill.label),
      containsAll(<String>['DAGIT', 'HAGUPIT', 'PAGASPAS']),
    );
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.duwende)
          .map((skill) => skill.label),
      containsAll(<String>['PITIK-BATO', 'PUNSO', 'TABI-TABI PO']),
    );
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.sirena)
          .map((skill) => skill.label),
      containsAll(<String>['BUNTOT-HAMPAS', 'FLASH FLOOD', 'LURING SONG']),
    );
    expect(
      SuroyReplaySkillCatalog.forBeing(SuroyPlayerBeingKind.tiyanak)
          .map((skill) => skill.label),
      containsAll(<String>['KAGAT', 'TAE THROW', 'BAKHO']),
    );
  });
}

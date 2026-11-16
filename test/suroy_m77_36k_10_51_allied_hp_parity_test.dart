import 'dart:convert';
import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_repository.dart';
import 'package:pisonet_adventures/features/suroy/pve/data/suroy_player_party_snapshot.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_party_runtime.dart';

const oldHp = <SuroyPlayerBeingKind, int>{
  SuroyPlayerBeingKind.duwende: 30, SuroyPlayerBeingKind.aswang: 50,
  SuroyPlayerBeingKind.tiyanak: 35, SuroyPlayerBeingKind.tikbalang: 60,
  SuroyPlayerBeingKind.sirena: 45, SuroyPlayerBeingKind.kapre: 80,
  SuroyPlayerBeingKind.manananggal: 45,
};
const expectedHp = <SuroyPlayerBeingKind, int>{
  SuroyPlayerBeingKind.duwende: 105, SuroyPlayerBeingKind.aswang: 125,
  SuroyPlayerBeingKind.tiyanak: 39, SuroyPlayerBeingKind.tikbalang: 110,
  SuroyPlayerBeingKind.sirena: 85, SuroyPlayerBeingKind.kapre: 150,
  SuroyPlayerBeingKind.manananggal: 100,
};
Map<String, Object> legacy(SuroyPlayerBeingKind kind, {bool dead = false}) =>
  SuroyPlayerPartySnapshot(mapId: 'davao', traySignature: 'tray',
    party: SuroyPlayerPartyState(nextOrdinal: 8, beings: {
      'reached': SuroyPlayerBeing(runtimeId: 'reached', kind: kind, hex: 10,
        secondaryHex: kind == SuroyPlayerBeingKind.manananggal ? 11 : null,
        maxHp: oldHp[kind]!, hp: dead ? 0 : oldHp[kind]! - 7,
        attackDamage: 19, attackRange: 2,
        status: dead ? SuroyPlayerBeingStatus.defeated : SuroyPlayerBeingStatus.active),
    })).toJson()..['version'] = 2;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('K51 all seven fresh allies use exact Dula HP without runtime coupling', () {
    final dula = File('lib/data/prototype_combat_profiles.dart').readAsStringSync();
    for (final kind in SuroyPlayerBeingKind.values) {
      final match = RegExp("being: _being\\('${kind.name}'\\),[\\s\\S]*?maxHp: (\\d+),").firstMatch(dula);
      expect(match, isNotNull, reason: kind.name);
      expect(int.parse(match!.group(1)!), expectedHp[kind]);
      final state = const SuroyPlayerPartyRuntime().manifest(
        state: const SuroyPlayerPartyState(), kind: kind, hex: 10);
      final ally = state.firstActive!;
      expect(ally.maxHp, expectedHp[kind]);
      expect(ally.hp, expectedHp[kind]);
    }
    final source = File('lib/features/suroy/pve/domain/suroy_player_being.dart').readAsStringSync();
    expect(source, isNot(contains('prototype_combat_profiles')));
    expect(source, isNot(contains('features/dula')));
  });
  test('K51 legacy maxima upgrade without healing or altering reached fields', () {
    for (final kind in SuroyPlayerBeingKind.values) {
      final input = legacy(kind);
      final restored = SuroyPlayerPartySnapshot.fromJson(input)!;
      final being = restored.party.beings['reached']!;
      expect(being.maxHp, expectedHp[kind]);
      expect(being.hp, oldHp[kind]! - 7);
      expect(being.hex, 10);
      expect(being.secondaryHex, kind == SuroyPlayerBeingKind.manananggal ? 11 : null);
      expect(being.attackDamage, 19); expect(being.attackRange, 2);
      expect(being.status, SuroyPlayerBeingStatus.active);
      expect(restored.party.nextOrdinal, 8);
      expect(restored.traySignature, 'tray');
      final again = SuroyPlayerPartySnapshot.fromJson(restored.toJson())!;
      expect(again.toJson(), restored.toJson());
    }
  });
  test('K51 defeated legacy allies never resurrect', () {
    for (final kind in SuroyPlayerBeingKind.values) {
      final being = SuroyPlayerPartySnapshot.fromJson(legacy(kind, dead: true))!.party.beings['reached']!;
      expect(being.maxHp, expectedHp[kind]); expect(being.hp, 0);
      expect(being.status, SuroyPlayerBeingStatus.defeated);
    }
  });
  test('K51 legacy payload must be valid before increasing its maximum', () {
    final input = legacy(SuroyPlayerBeingKind.aswang);
    ((input['beings'] as List).single as Map)['hp'] = 51;
    expect(SuroyPlayerPartySnapshot.fromJson(input), isNull);
  });
  test('K51 authored custom maximum and current-version snapshots remain exact', () {
    final input = legacy(SuroyPlayerBeingKind.aswang);
    ((input['beings'] as List).single as Map)['maxHp'] = 77;
    expect(SuroyPlayerPartySnapshot.fromJson(input)!.party.beings['reached']!.maxHp, 77);
    final current = legacy(SuroyPlayerBeingKind.aswang)..['version'] = 3;
    expect(SuroyPlayerPartySnapshot.fromJson(current)!.party.beings['reached']!.maxHp, 50);
  });
  test('K51 repository loads legacy HP without writing; next save persists upgrade', () async {
    const repo = SuroyPlayerPartyRepository();
    final key = repo.storageKeyForMap('davao');
    final raw = jsonEncode(legacy(SuroyPlayerBeingKind.aswang));
    SharedPreferences.setMockInitialValues({key: raw});
    final reached = (await repo.loadForMap('davao'))!;
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(key), raw);
    expect(reached.party.beings['reached']!.maxHp, 125);
    expect(reached.party.beings['reached']!.hp, 43);
    expect(await repo.saveForMap(mapId: reached.mapId,
      traySignature: reached.traySignature, party: reached.party), isTrue);
    expect(jsonDecode(prefs.getString(key)!)['version'], 3);
    expect((await repo.loadForMap('davao'))!.toJson(), reached.toJson());
  });
}

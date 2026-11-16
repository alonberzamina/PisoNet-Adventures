import '../domain/suroy_player_being.dart';
import '../domain/suroy_player_party_runtime.dart';

class SuroyPlayerPartySnapshot {
  const SuroyPlayerPartySnapshot({
    required this.mapId,
    required this.traySignature,
    required this.party,
  });

  final String mapId;
  final String traySignature;
  final SuroyPlayerPartyState party;

  Map<String, Object> toJson() => <String, Object>{
        'version': 3,
        'mapId': mapId,
        'traySignature': traySignature,
        'nextOrdinal': party.nextOrdinal,
        'beings': party.beings.values
            .map(
              (being) => <String, Object>{
                'runtimeId': being.runtimeId,
                'kind': being.kind.name,
                'hex': being.hex,
                'maxHp': being.maxHp,
                'hp': being.hp,
                'attackDamage': being.attackDamage,
                'attackRange': being.attackRange,
                if (being.secondaryHex != null)
                  'secondaryHex': being.secondaryHex!,
                'status': being.status.name,
              },
            )
            .toList(growable: false),
      };

  static SuroyPlayerPartySnapshot? fromJson(Object? json) {
    if (json is! Map) return null;

    final legacyHp = json['version'] == null || json['version'] == 1 || json['version'] == 2;
    final mapId = json['mapId'];
    final traySignature = json['traySignature'];
    final nextOrdinal = json['nextOrdinal'];
    final rawBeings = json['beings'];

    if (mapId is! String ||
        traySignature is! String ||
        nextOrdinal is! num ||
        rawBeings is! List) {
      return null;
    }

    final beings = <String, SuroyPlayerBeing>{};

    for (final rawBeing in rawBeings) {
      if (rawBeing is! Map) return null;

      final runtimeId = rawBeing['runtimeId'];
      final kindName = rawBeing['kind'];
      final hex = rawBeing['hex'];
      final maxHp = rawBeing['maxHp'];
      final hp = rawBeing['hp'];
      final attackDamage = rawBeing['attackDamage'];
      final attackRange = rawBeing['attackRange'];
      final secondaryHex = rawBeing['secondaryHex'];
      final statusName = rawBeing['status'];

      if (runtimeId is! String ||
          kindName is! String ||
          hex is! num ||
          maxHp is! num ||
          hp is! num ||
          attackDamage is! num ||
          attackRange is! num ||
          (secondaryHex != null && secondaryHex is! num) ||
          statusName is! String) {
        return null;
      }

      final kindMatches = SuroyPlayerBeingKind.values.where(
        (value) => value.name == kindName,
      );
      final statusMatches = SuroyPlayerBeingStatus.values.where(
        (value) => value.name == statusName,
      );

      if (kindMatches.isEmpty || statusMatches.isEmpty) return null;

      final being = SuroyPlayerBeing(
        runtimeId: runtimeId,
        kind: kindMatches.single,
        hex: hex.toInt(),
        maxHp: maxHp.toInt(),
        hp: hp.toInt(),
        attackDamage: attackDamage.toInt(),
        attackRange: attackRange.toInt(),
        secondaryHex: kindMatches.single == SuroyPlayerBeingKind.manananggal
            ? (secondaryHex is num ? secondaryHex.toInt() : hex.toInt())
            : null,
        status: statusMatches.single,
      );

      if (being.maxHp <= 0 ||
          being.hp < 0 ||
          being.hp > being.maxHp ||
          being.hex < 0 ||
          being.hex >= 30 ||
          (being.secondaryHex != null &&
              (being.secondaryHex! < 0 || being.secondaryHex! >= 30))) {
        return null;
      }

      // K51: upgrade only known pre-correction maxima after validating the
      // original payload. Preserve reached HP, defeat, identity and positions.
      const priorMaxima = <SuroyPlayerBeingKind, int>{
        SuroyPlayerBeingKind.duwende: 30,
        SuroyPlayerBeingKind.aswang: 50,
        SuroyPlayerBeingKind.tiyanak: 35,
        SuroyPlayerBeingKind.tikbalang: 60,
        SuroyPlayerBeingKind.sirena: 45,
        SuroyPlayerBeingKind.kapre: 80,
        SuroyPlayerBeingKind.manananggal: 45,
      };
      beings[runtimeId] = legacyHp && being.maxHp == priorMaxima[being.kind]
          ? being.copyWith(maxHp: SuroyPlayerBeingStatsCatalog.forKind(being.kind).maxHp)
          : being;
    }

    return SuroyPlayerPartySnapshot(
      mapId: mapId,
      traySignature: traySignature,
      party: SuroyPlayerPartyState(
        beings: Map.unmodifiable(beings),
        nextOrdinal: nextOrdinal.toInt(),
      ),
    );
  }
}

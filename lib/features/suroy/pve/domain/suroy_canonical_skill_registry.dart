import 'suroy_player_being.dart';

enum SuroyCanonicalSkillRole {
  basicAttack,
  special,
}

class SuroyCanonicalSkillIdentity {
  const SuroyCanonicalSkillIdentity({
    required this.id,
    required this.name,
    required this.role,
  });

  final String id;
  final String name;
  final SuroyCanonicalSkillRole role;
}

class SuroyCanonicalSkillRegistry {
  const SuroyCanonicalSkillRegistry._();

  static const Map<SuroyPlayerBeingKind, List<SuroyCanonicalSkillIdentity>>
      _skills = <SuroyPlayerBeingKind, List<SuroyCanonicalSkillIdentity>>{
    SuroyPlayerBeingKind.aswang: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'aswang_claw',
        name: 'Kalmot',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'aswang_pounce',
        name: 'Tik-tik',
        role: SuroyCanonicalSkillRole.special,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'aswang_balat_kayo',
        name: 'Balat-Kayo',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
    SuroyPlayerBeingKind.tikbalang: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'tikbalang_wild_kick',
        name: 'Sipa',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'tikbalang_lost_trail',
        name: 'Ikot-Ikot',
        role: SuroyCanonicalSkillRole.special,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'tikbalang_branch_throw',
        name: 'Hagis-Sanga',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
    SuroyPlayerBeingKind.kapre: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'kapre_heavy_strike',
        name: 'Hampas',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'kapre_smoke_burst',
        name: 'Usok',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
    SuroyPlayerBeingKind.manananggal: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'manananggal_talon_slash',
        name: 'Dagit',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'manananggal_viscera_lash',
        name: 'Hagupit',
        role: SuroyCanonicalSkillRole.special,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'manananggal_pagaspas',
        name: 'Pagaspas',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
    SuroyPlayerBeingKind.duwende: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'duwende_stone_toss',
        name: 'Pitik-Bato',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'duwende_earth_ripple',
        name: 'Punso',
        role: SuroyCanonicalSkillRole.special,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'duwende_tabi_tabi_po',
        name: 'Tabi-Tabi Po',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
    SuroyPlayerBeingKind.sirena: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'sirena_claw',
        name: 'Buntot-Hampas',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'sirena_water_lash',
        name: 'Flash Flood',
        role: SuroyCanonicalSkillRole.special,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'sirena_luring_song',
        name: 'Luring Song',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
    SuroyPlayerBeingKind.tiyanak: <SuroyCanonicalSkillIdentity>[
      SuroyCanonicalSkillIdentity(
        id: 'tiyanak_kagat',
        name: 'Kagat',
        role: SuroyCanonicalSkillRole.basicAttack,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'tiyanak_tae_throw',
        name: 'Tae Throw',
        role: SuroyCanonicalSkillRole.special,
      ),
      SuroyCanonicalSkillIdentity(
        id: 'tiyanak_cry',
        name: 'Bakho',
        role: SuroyCanonicalSkillRole.special,
      ),
    ],
  };

  static List<SuroyCanonicalSkillIdentity> forKind(
    SuroyPlayerBeingKind kind,
  ) =>
      _skills[kind] ?? const <SuroyCanonicalSkillIdentity>[];

  static SuroyCanonicalSkillIdentity basicForKind(
    SuroyPlayerBeingKind kind,
  ) =>
      forKind(kind).firstWhere(
        (skill) => skill.role == SuroyCanonicalSkillRole.basicAttack,
      );

  static SuroyCanonicalSkillIdentity? findById(
    String id,
  ) {
    for (final skills in _skills.values) {
      for (final skill in skills) {
        if (skill.id == id) return skill;
      }
    }
    return null;
  }

  static bool isCanonicalId(String id) => findById(id) != null;

  static const Set<String> legacyPrototypeDisplayNames = <String>{
    'Claw',
    'Wild Kick',
    'Heavy Strike',
    'Talon Slash',
    'Stone Toss',
    'Lost Trail',
    'Smoke Burst',
    'Viscera Lash',
    'Earth Ripple',
  };
}

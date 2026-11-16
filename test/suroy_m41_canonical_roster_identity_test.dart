import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_canonical_skill_registry.dart';
import 'package:pisonet_adventures/features/suroy/pve/domain/suroy_player_being.dart';

void main() {
  test('M41 canonical revised skill identities are locked for all seven Beings', () {
    const expected = <SuroyPlayerBeingKind, List<(String, String)>>{
      SuroyPlayerBeingKind.aswang: <(String, String)>[
        ('aswang_claw', 'Kalmot'),
        ('aswang_pounce', 'Tik-tik'),
        ('aswang_balat_kayo', 'Balat-Kayo'),
      ],
      SuroyPlayerBeingKind.tikbalang: <(String, String)>[
        ('tikbalang_wild_kick', 'Sipa'),
        ('tikbalang_lost_trail', 'Ikot-Ikot'),
        ('tikbalang_branch_throw', 'Hagis-Sanga'),
      ],
      SuroyPlayerBeingKind.kapre: <(String, String)>[
        ('kapre_heavy_strike', 'Hampas'),
        ('kapre_smoke_burst', 'Usok'),
      ],
      SuroyPlayerBeingKind.manananggal: <(String, String)>[
        ('manananggal_talon_slash', 'Dagit'),
        ('manananggal_viscera_lash', 'Hagupit'),
        ('manananggal_pagaspas', 'Pagaspas'),
      ],
      SuroyPlayerBeingKind.duwende: <(String, String)>[
        ('duwende_stone_toss', 'Pitik-Bato'),
        ('duwende_earth_ripple', 'Punso'),
        ('duwende_tabi_tabi_po', 'Tabi-Tabi Po'),
      ],
      SuroyPlayerBeingKind.sirena: <(String, String)>[
        ('sirena_claw', 'Buntot-Hampas'),
        ('sirena_water_lash', 'Flash Flood'),
        ('sirena_luring_song', 'Luring Song'),
      ],
      SuroyPlayerBeingKind.tiyanak: <(String, String)>[
        ('tiyanak_kagat', 'Kagat'),
        ('tiyanak_tae_throw', 'Tae Throw'),
        ('tiyanak_cry', 'Bakho'),
      ],
    };

    for (final entry in expected.entries) {
      final actual = SuroyCanonicalSkillRegistry.forKind(entry.key)
          .map((skill) => (skill.id, skill.name))
          .toList(growable: false);
      expect(actual, entry.value, reason: entry.key.name);
    }
  });
}

import '../court/domain/suroy_court_3x10_foundation.dart';
import '../pve/domain/suroy_player_being.dart';
import '../pve/domain/suroy_player_party_runtime.dart';
import '../tray/domain/suroy_tray_snapshot.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_campaign_state.dart';
import 'suroy_chapter16_prelude_progress.dart';
import 'suroy_exploration_state.dart';
import 'suroy_fog_of_war.dart';

/// Authored production opening. No QA preset, debug flag or future reward.
class SuroyChapter16StoryOpening {
  const SuroyChapter16StoryOpening();

  SuroyCampaignState campaign(String playthroughId) =>
      const SuroyChapter16PreludeProgress().stamp(
        const SuroyBook1EndgamePhaseCatalog().stampSavepoint(
          campaign: SuroyCampaignState(
            campaignId: 'suroy_story', currentChapterId: 'chapter_16',
            currentStoryNodeId: 'chapter16_siquijor_leviathan',
            unlockedCourtIds: const <String>{'siquijor'},
            storyFlags: <String>{'book1.playthrough.$playthroughId'},
          ),
          phase: SuroyBook1EndgamePhase.ch16SiquijorPreTeleport,
        ),
      );

  SuroyTraySnapshot get tray => const SuroyTraySnapshot(
    coinQuantities: <String, int>{'being:aswang': 1, 'being:tikbalang': 1,
      'being:duwende': 1});

  SuroyPlayerPartyState get party {
    SuroyPlayerBeing being(SuroyPlayerBeingKind kind, int hex) {
      final stats = SuroyPlayerBeingStatsCatalog.forKind(kind);
      return SuroyPlayerBeing(runtimeId: 'chapter16_${kind.name}', kind: kind,
        hex: hex, hp: stats.maxHp, maxHp: stats.maxHp,
        attackDamage: stats.attackDamage, attackRange: stats.attackRange);
    }
    return SuroyPlayerPartyState(beings: <String, SuroyPlayerBeing>{
      for (final entry in <(SuroyPlayerBeingKind, int)>[
        (SuroyPlayerBeingKind.aswang, 5), (SuroyPlayerBeingKind.duwende, 2),
        (SuroyPlayerBeingKind.tikbalang, 1), (SuroyPlayerBeingKind.kapre, 8)])
        'chapter16_${entry.$1.name}': being(entry.$1, entry.$2),
    }, nextOrdinal: 5);
  }

  SuroyBook1ExplorationState get exploration => SuroyBook1ExplorationState(
    maps: <String, SuroyMapExplorationState>{
      'siquijor': SuroyMapExplorationState(mapId: 'siquijor', currentHex: 3,
        discoveredHexes: <int>{1, 2, 3, 5, 8,
          ...const SuroyHexVisibilityService().visibleWithin(originHex: 3,
            radius: 2, adjacency: <int, Set<int>>{
              for (var hex = 0; hex < 30; hex++)
                hex: SuroyCourt3x10Foundation.adjacentHexes(hex),
            }),
        }),
    });
}

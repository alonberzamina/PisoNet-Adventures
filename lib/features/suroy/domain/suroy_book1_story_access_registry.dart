import 'suroy_adventure_map_catalog.dart';
import 'suroy_book1_endgame_authored_runtime_seed.dart';
import 'suroy_book1_endgame_phase.dart';
import 'suroy_campaign_state.dart';
import 'suroy_exploration_state.dart';
import '../objectives/domain/suroy_book1_endgame_biringan_profile.dart';
import '../objectives/domain/suroy_book1_endgame_davao_profile.dart';
import 'suroy_hex_access.dart';

class SuroyBook1StoryAccessRegistry {
  const SuroyBook1StoryAccessRegistry();

  SuroyHexAccessProfile resolve({
    required String mapId,
    required SuroyCampaignState? campaign,
  }) {
    final base = SuroyBook1AdventureMapCatalog.byId(mapId).initialProfile();
    if (campaign == null) return base;

    final node = campaign.currentStoryNodeId.toLowerCase();
    final flags = campaign.storyFlags;

    // M77.36K.10.19.1: canonical checkpoint identity takes precedence over
    // legacy chapter/node metadata. Reuse the existing authored-seed catalog.
    const phaseCatalog = SuroyBook1EndgamePhaseCatalog();
    final canonicalPhase = phaseCatalog.phaseForCampaign(campaign);
    final hasCanonicalAuthoredAccess = canonicalPhase != null &&
        const SuroyBook1EndgameAuthoredRuntimeSeedCatalog()
                .seedForPhase(canonicalPhase) !=
            null &&
        phaseCatalog.definitionFor(canonicalPhase).mapId == mapId;

    if (mapId == SuroyBook1MapIds.siquijor) {
      const fullCourtPhases = <SuroyBook1EndgamePhase>{
        SuroyBook1EndgamePhase.ch17SiquijorHoldGround,
        SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss,
        SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated,
        SuroyBook1EndgamePhase.ch17KapreDefeatCinematic,
        SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand,
        SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic,
        SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal,
      };
      if (canonicalPhase != null &&
          fullCourtPhases.contains(canonicalPhase)) {
        return SuroyHexAccessProfile(
          id: switch (canonicalPhase) {
            SuroyBook1EndgamePhase.ch17SiquijorSirenaBoss =>
              'book1.siquijor.chapter17_sirena',
            SuroyBook1EndgamePhase.ch17SiquijorSirenaDefeated =>
              'book1.siquijor.chapter17_post_sirena',
            SuroyBook1EndgamePhase.ch17KapreDefeatCinematic =>
              'book1.siquijor.chapter17_kapre_defeat',
            SuroyBook1EndgamePhase.ch18SiquijorTrioLastStand =>
              'book1.siquijor.chapter18_trio_last_stand',
            SuroyBook1EndgamePhase.ch18CoinShineFogClearCinematic =>
              'book1.siquijor.chapter18_coin_shine',
            SuroyBook1EndgamePhase.ch18SiquijorBakunawaReveal =>
              'book1.siquijor.chapter18_bakunawa_reveal',
            _ => 'book1.siquijor.chapter17_hold',
          },
          mapId: mapId,
          accessibleHexes: {for (var hex = 0; hex < 30; hex++) hex},
          forcedRevealHexes: const {1, 2, 3, 5, 8});
      }
      if (canonicalPhase == SuroyBook1EndgamePhase.ch16SiquijorReturn) {
        return SuroyHexAccessProfile(
          id: 'book1.siquijor.chapter16_return', mapId: mapId,
          accessibleHexes: <int>{...base.accessibleHexes, 1, 2, 3, 5, 8},
          forcedRevealHexes: const <int>{1, 2, 3, 5, 8},
        );
      }
      if (flags.contains(SuroyBook1StoryGates.kaptanEndgame)) {
        return const SuroyHexAccessProfile(
          id: 'book1.siquijor.kaptan_endgame',
          mapId: SuroyBook1MapIds.siquijor,
          accessibleHexes: <int>{
            0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
            10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
            20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
          },
          forcedRevealHexes: <int>{18, 19, 20, 21, 22},
          requiredStoryFlags: <String>{
            SuroyBook1StoryGates.kaptanEndgame,
          },
        );
      }

      if (_matches(node, const <String>['gold_coin', 'tribute', 'chapter_17'])) {
        return _expand(
          base,
          id: 'book1.siquijor.late_story',
          add: const <int>{2, 5, 8, 11, 12, 13, 14, 15, 16, 17},
        );
      }

      if (_matches(node, const <String>['balete', 'grove', 'chapter_8', 'chapter_9'])) {
        return _expand(
          base,
          id: 'book1.siquijor.mid_story',
          add: const <int>{2, 5, 8, 11, 12, 13},
        );
      }

      return base;
    }

    if (mapId == SuroyBook1MapIds.davao) {
      if (hasCanonicalAuthoredAccess ||
          (canonicalPhase == null &&
              campaign.currentChapterId ==
                  SuroyBook1EndgameDavaoProfile.chapterId &&
              campaign.currentStoryNodeId ==
                  SuroyBook1EndgameDavaoProfile.storyNodeId)) {
        return const SuroyHexAccessProfile(
          id: 'book1.davao.endgame_hold_ground',
          mapId: SuroyBook1MapIds.davao,
          accessibleHexes: <int>{
            0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
            10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
            20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
          },
          forcedRevealHexes: <int>{14, 15, 17, 20},
        );
      }
      if (_matches(node, const <String>['davao', 'gaba', 'chapter_10', 'chapter_11', 'chapter_12'])) {
        return _expand(
          base,
          id: 'book1.davao.story_expanded',
          add: const <int>{2, 5, 8, 11, 12, 13, 14, 15},
        );
      }
      return base;
    }

    if (mapId == SuroyBook1MapIds.biringan) {
      if (hasCanonicalAuthoredAccess ||
          (canonicalPhase == null &&
              campaign.currentChapterId ==
                  SuroyBook1EndgameBiringanProfile.chapterId &&
              campaign.currentStoryNodeId ==
                  SuroyBook1EndgameBiringanProfile.storyNodeId)) {
        return const SuroyHexAccessProfile(
          id: 'book1.biringan.endgame_hold_ground',
          mapId: SuroyBook1MapIds.biringan,
          accessibleHexes: <int>{
            0, 1, 2, 3, 4, 5, 6, 7, 8, 9,
            10, 11, 12, 13, 14, 15, 16, 17, 18, 19,
            20, 21, 22, 23, 24, 25, 26, 27, 28, 29,
          },
          forcedRevealHexes:
              SuroyBook1EndgameBiringanProfile.initialRevealHexes,
        );
      }
      if (_matches(node, const <String>['biringan', 'hidden_city', 'chapter_13', 'chapter_14', 'chapter_15'])) {
        return _expand(
          base,
          id: 'book1.biringan.story_expanded',
          add: const <int>{2, 5, 8, 11, 12, 13, 14, 15, 16},
        );
      }
      return base;
    }

    return base;
  }

  static bool _matches(String node, List<String> fragments) =>
      fragments.any(node.contains);

  static SuroyHexAccessProfile _expand(
    SuroyHexAccessProfile base, {
    required String id,
    required Set<int> add,
  }) =>
      SuroyHexAccessProfile(
        id: id,
        mapId: base.mapId,
        accessibleHexes: <int>{...base.accessibleHexes, ...add},
        forcedRevealHexes: base.forcedRevealHexes,
        requiredStoryFlags: base.requiredStoryFlags,
      );
}

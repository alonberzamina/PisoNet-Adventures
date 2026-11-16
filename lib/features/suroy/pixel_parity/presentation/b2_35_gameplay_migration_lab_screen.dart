import 'package:flutter/material.dart';

import 'b1_forest_terrain_prototype_screen.dart';
import '../domain/pisonet_court_services.dart';
import '../domain/affinity_effect_type.dart';
import '../ai/dula_ai_state.dart';

/// B2.35 isolated migration surface.
///
/// The normal DULA route remains untouched. This screen lets us connect the
/// approved gameplay state to the newer Court/HUD presentation incrementally.
class B235GameplayMigrationLabScreen extends StatelessWidget {
  const B235GameplayMigrationLabScreen({
    super.key,
    required this.battleTray,
    this.resumeSavedSession = false,
    this.courtId = BibayCourtManifest.defaultCourtId,
    this.affinityEffectType=AffinityEffectType.type1,
    this.aiPlayerId,
    this.aiSeed = 3100,
    this.aiDifficulty=DulaAiDifficulty.baguhan,
  });

  final Map<String, int> battleTray;
  final bool resumeSavedSession;
  final String courtId;
  final AffinityEffectType affinityEffectType;
  final String? aiPlayerId;
  final int aiSeed;
  final DulaAiDifficulty aiDifficulty;

  @override
  Widget build(BuildContext context) {
    return B1ForestTerrainPrototypeScreen(
      battleTray: Map<String, int>.from(battleTray),
      liveGameplay: true,
      resumeSavedSession: resumeSavedSession,
      courtId: courtId,
      affinityEffectType:affinityEffectType,
      aiPlayerId:aiPlayerId,
      aiSeed:aiSeed,
      aiDifficulty:aiDifficulty,
    );
  }
}

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/suroy_persistence_repository.dart';
import '../domain/suroy_campaign_state.dart';
import '../domain/suroy_free_mode_gate.dart';
import 'suroy_free_battle_screen.dart';

Future<bool> openFreeSuroy(
  BuildContext context, {
  required SuroyCampaignState campaign,
}) async {
  final decision = const SuroyFreeModeGate().resolve(campaign);
  if (!decision.mayEnter) return false;
  if (!context.mounted) return false;

  await Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => const SuroyFreeBattleScreen(),
    ),
  );
  return true;
}

Future<bool> openPersistedFreeSuroy(
  BuildContext context, {
  SuroyPersistenceRepository repository = const SuroyPersistenceRepository(),
}) async {
  final restore = await repository.loadForStartup();
  if (!context.mounted) return false;

  final campaign = restore.campaign;
  if (campaign == null) {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Complete Book 1 Story Mode to unlock Free Suroy.'),
      ),
    );
    return false;
  }

  final decision = const SuroyFreeModeGate().resolve(campaign);
  if (!decision.mayEnter) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(decision.message)),
    );
    return false;
  }

  return openFreeSuroy(
    context,
    campaign: campaign,
  );
}


/// Debug-only access to the production Free battles, without unlocking Story.
/// No repository is read or written along this route.
Future<bool> openDebugFreeSuroy(BuildContext context) async {
  if (!kDebugMode || !context.mounted) return false;
  await Navigator.push<void>(
    context,
    MaterialPageRoute<void>(
      builder: (_) => const SuroyFreeBattleScreen(),
    ),
  );
  return true;
}

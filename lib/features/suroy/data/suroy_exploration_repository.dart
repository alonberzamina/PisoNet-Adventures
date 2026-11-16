import 'package:shared_preferences/shared_preferences.dart';

import '../domain/suroy_exploration_state.dart';
import 'suroy_exploration_codec.dart';

class SuroyExplorationLoad {
  const SuroyExplorationLoad({
    required this.state,
    this.failureCode,
    this.failureMessage,
  });

  final SuroyBook1ExplorationState state;
  final String? failureCode;
  final String? failureMessage;

  bool get succeeded => failureCode == null;
}

/// Independent persistence for Book 1 fog/discovery.
///
/// Exploration corruption never mutates or invalidates campaign/checkpoint
/// persistence. The caller receives an empty exploration state plus a failure
/// reason and may rebuild discovery through play.
class SuroyExplorationRepository {
  const SuroyExplorationRepository({
    this.codec = const SuroyExplorationCodec(),
  });

  final SuroyExplorationCodec codec;

  Future<void> save(SuroyBook1ExplorationState state) async {
    final prefs = await SharedPreferences.getInstance();
    final ok = await prefs.setString(
      SuroyBook1ExplorationState.persistenceNamespace,
      codec.encode(state),
    );
    if (!ok) {
      throw StateError('Failed to persist Suroy exploration state.');
    }
  }

  Future<SuroyExplorationLoad> load() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded =
        prefs.getString(SuroyBook1ExplorationState.persistenceNamespace);

    if (encoded == null) {
      return const SuroyExplorationLoad(
        state: SuroyBook1ExplorationState(),
      );
    }

    try {
      return SuroyExplorationLoad(state: codec.decode(encoded));
    } on SuroyExplorationFormatException catch (error) {
      return SuroyExplorationLoad(
        state: const SuroyBook1ExplorationState(),
        failureCode: error.code,
        failureMessage: error.message,
      );
    }
  }

  Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    final key = SuroyBook1ExplorationState.persistenceNamespace;
    final ok = await prefs.remove(key);
    if (!ok && prefs.containsKey(key)) {
      throw StateError('Failed to clear Suroy exploration state.');
    }
  }
}

class SuroyTraySnapshot {
  const SuroyTraySnapshot({
    this.coinQuantities = const <String, int>{},
  });

  static const int capacity = 12;

  final Map<String, int> coinQuantities;

  int get totalCount =>
      coinQuantities.values.fold<int>(0, (sum, value) => sum + value);

  // The discovered story Coin has its own slot; it cannot evict a player's
  // twelve chosen battle coins.
  bool get isWithinCapacity =>
      totalCount - quantityFor('story:gold_kaptan') <= capacity &&
      quantityFor('story:gold_kaptan') <= 1;

  bool get hasBeingCoin => coinQuantities.entries.any(
        (entry) => entry.key.startsWith('being:') && entry.value > 0,
      );

  Iterable<MapEntry<String, int>> get beingEntries =>
      coinQuantities.entries.where(
        (entry) => entry.key.startsWith('being:') && entry.value > 0,
      );

  int quantityFor(String coinKey) => coinQuantities[coinKey] ?? 0;

  String get signature {
    final entries = coinQuantities.entries.toList()
      ..sort((a, b) => a.key.compareTo(b.key));
    return entries.map((entry) => '${entry.key}=${entry.value}').join('|');
  }

  SuroyTraySnapshot withQuantity(String coinKey, int quantity) {
    final next = <String, int>{...coinQuantities};
    if (quantity <= 0) {
      next.remove(coinKey);
    } else {
      next[coinKey] = quantity;
    }
    return SuroyTraySnapshot(coinQuantities: Map.unmodifiable(next));
  }

  /// Kapre is a Story ally, not a selectable Story tray Coin. Project only
  /// the view of legacy saves: persisted signatures and Story receipts stay
  /// authoritative. Free Suroy uses the original snapshot unchanged.
  SuroyTraySnapshot forBattlePresentation({required bool storyMode}) =>
      storyMode && quantityFor('being:kapre') > 0
          ? withQuantity('being:kapre', 0) : this;

  Map<String, Object> toJson() => <String, Object>{
        'version': 1,
        'coins': <String, int>{...coinQuantities},
      };

  static SuroyTraySnapshot fromJson(Object? json) {
    if (json is! Map) return const SuroyTraySnapshot();
    final rawCoins = json['coins'];
    if (rawCoins is! Map) return const SuroyTraySnapshot();

    final parsed = <String, int>{};
    for (final entry in rawCoins.entries) {
      final key = entry.key;
      final value = entry.value;
      if (key is String && value is num && value.toInt() > 0) {
        parsed[key] = value.toInt();
      }
    }

    final snapshot = SuroyTraySnapshot(
      coinQuantities: Map.unmodifiable(parsed),
    );
    return snapshot.isWithinCapacity ? snapshot : const SuroyTraySnapshot();
  }
}

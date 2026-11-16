/// Visibility policy for the two Player Heart groups in the Court HUD.
///
/// Each physical device always shows its owner's Hearts. The opponent's Hearts
/// stay hidden unless that Player/Bisig is participating in a direct-attack
/// presentation.
abstract final class Court15HeartHudVisibility {
  static bool shouldShow({
    required bool locallyOwned,
    required bool directTarget,
    required bool attackHeld,
    required bool impact,
  }) => locallyOwned || directTarget || attackHeld || impact;
}

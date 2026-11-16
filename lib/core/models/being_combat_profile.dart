import 'being.dart';
import 'being_attack.dart';

enum CombatRole {
  tank,
  bruiser,
  skirmisher,
  controller,
  ranged,
  support,
}

class BeingCombatProfile {
  const BeingCombatProfile({
    required this.being,
    required this.role,
    required this.maxHp,
    required this.move,
    required this.attacks,
    required this.balanceNote,
  }) : assert(move >= 1 && move <= 3),
       assert(attacks.length > 0);

  final Being being;
  final CombatRole role;
  final int maxHp;

  /// Maximum tactical zones that may be crossed in one movement action.
  /// Move +N may choose any legal distance from 1 through [move].
  final int move;

  /// Full selectable attack toolkit for this Being.
  final List<BeingAttack> attacks;

  final String balanceNote;

  /// Compatibility convenience for UI/default selection.
  BeingAttack get basicAttack => attacks.first;

  /// Current prototype convention: final toolkit entry is the signature attack.
  BeingAttack get signatureAttack => attacks.last;
}

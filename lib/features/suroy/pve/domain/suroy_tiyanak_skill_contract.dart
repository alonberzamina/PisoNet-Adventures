class SuroyTiyanakSkillContract {
  const SuroyTiyanakSkillContract._();

  static const String kagatId = 'tiyanak_kagat';
  static const String kagatName = 'Kagat';

  /// Explicit Suroy PvE tuning.
  static const int kagatDamage = 10;
  static const int kagatRange = 1;

  static const String taeThrowId = 'tiyanak_tae_throw';
  static const String taeThrowName = 'Tae Throw';
  static const int taeThrowDamage = 0;
  static const int taeThrowRange = 2;

  /// One real enemy-turn ATTACK opportunity is denied.
  static const int taeThrowAttackDisabledTurns = 1;

  static const String bakhoId = 'tiyanak_cry';
  static const String bakhoName = 'Bakho';

  /// Bakho remains a self-centered radius-1 mobility zone.
  static const int bakhoRadius = 1;

  /// M54 deliberately does not invent a separate Bakho cooldown.
  /// Existing shared ATTACK action economy remains authoritative.
  static const bool bakhoHasSeparateCooldown = false;
}

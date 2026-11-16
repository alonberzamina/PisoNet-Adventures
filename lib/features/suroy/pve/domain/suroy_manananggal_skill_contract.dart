class SuroyManananggalSkillContract {
  const SuroyManananggalSkillContract._();

  static const String dagitId = 'manananggal_talon_slash';
  static const String dagitName = 'Dagit';

  /// Initial Suroy PvE tuning. This is independent of Dula balance.
  static const int dagitDamage = 31;
  static const int dagitRange = 1;

  static const String hagupitId = 'manananggal_viscera_lash';
  static const String hagupitName = 'Hagupit';

  /// Initial Suroy PvE tuning. This is independent of Dula balance.
  static const int hagupitDamage = 25;
  static const int hagupitRange = 2;

  static const String pagaspasId = 'manananggal_pagaspas';
  static const String pagaspasName = 'Pagaspas';

  /// Self-centered Upper Body wind burst: self hex + radius-1 neighbors.
  static const int pagaspasRadius = 1;

  /// Push surviving affected GABA one legal exact hex outward.
  static const int pagaspasPushHexes = 1;

  /// R used, R+1 blocked, R+2 ready.
  static const int pagaspasReuseRounds = 2;
}

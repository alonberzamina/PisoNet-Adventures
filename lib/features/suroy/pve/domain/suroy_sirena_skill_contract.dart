class SuroySirenaSkillContract {
  const SuroySirenaSkillContract._();

  static const String buntotHampasId = 'sirena_claw';
  static const String buntotHampasName = 'Buntot-Hampas';
  static const int buntotHampasDamage = 28;
  static const int buntotHampasRange = 1;

  static const String flashFloodId = 'sirena_water_lash';
  static const String flashFloodName = 'Flash Flood';
  static const int flashFloodRange = 2;
  static const int flashFloodRadius = 1;
  static const int flashFloodMaximumHexes = 7;
  static const int flashFloodDurationRoundTransitions = 2;

  static const String luringSongId = 'sirena_luring_song';
  static const String luringSongName = 'Luring Song';
  static const int luringSongRange = 3;
  static const int luringSongPullHexes = 1;
  static const int luringSongReuseRounds = 2;

  /// Suroy PvE movement tuning. The route and destination must all be Water.
  static const int waterTravelMaxHexes = 3;
}

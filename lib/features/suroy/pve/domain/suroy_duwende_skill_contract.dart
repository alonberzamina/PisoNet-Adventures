class SuroyDuwendeSkillContract {
  const SuroyDuwendeSkillContract._();

  static const String pitikBatoId = 'duwende_stone_toss';
  static const String pitikBatoName = 'Pitik-Bato';

  /// Initial Suroy PvE tuning. Independent of Dula balance.
  static const int pitikBatoDamage = 16;
  static const int pitikBatoAffinityDamage = 22;
  static const int pitikBatoRange = 2;

  static const String punsoId = 'duwende_earth_ripple';
  static const String punsoName = 'Punso';
  static const int punsoRange = 2;
  static const int punsoAffectedHexLimit = 3;

  static const String tabiTabiPoId = 'duwende_tabi_tabi_po';
  static const String tabiTabiPoName = 'Tabi-Tabi Po';
  static const int tabiTabiShield = 8;

  /// R used, R+1 blocked, R+2 ready.
  static const int reuseRounds = 2;
}

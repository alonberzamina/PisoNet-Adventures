enum SummoningDeviceStyle {
  tribalWoven,
  tribalGilded,
  tribalSteel,
  angkolHeirloom,
  angkolNightHunter,
  angkolBaleteGuardian,
}

extension SummoningDeviceStyleKind on SummoningDeviceStyle {
  bool get isGauntlet=>switch(this){
    SummoningDeviceStyle.tribalWoven ||
    SummoningDeviceStyle.tribalGilded ||
    SummoningDeviceStyle.tribalSteel=>true,
    _=>false,
  };
}

class SummoningDeviceAssignment {
  const SummoningDeviceAssignment._();

  static SummoningDeviceStyle forPlayer({
    required String courtId,
    required String playerId,
    SummoningDeviceStyle? selectedStyle,
  }){
    if(selectedStyle!=null)return selectedStyle;
    var seed=17;
    for(final unit in '$courtId|$playerId'.codeUnits){
      seed=(seed*31+unit)&0x7fffffff;
    }
    return SummoningDeviceStyle.values[seed%SummoningDeviceStyle.values.length];
  }
}

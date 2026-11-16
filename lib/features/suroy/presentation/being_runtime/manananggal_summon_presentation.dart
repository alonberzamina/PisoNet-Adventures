String manananggalSummonPoseName(double progress) {
  final t = progress.clamp(0.0, 1.0);

  if (t < .24) return 'summon_manifest';
  if (t < .50) return 'summon_emerge';
  if (t < .76) return 'summon_wing_open';
  return 'summon_settle';
}

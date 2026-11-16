String manananggalHitPoseName(
  double progress, {
  required bool facesRight,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (t < .22) return 'hit_brace';
  if (t < .48) return 'hit_recoil';
  if (t < .72) return 'hit_heavy_recoil';
  return 'hit_recover';
}

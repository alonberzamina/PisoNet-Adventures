String manananggalHagupitPoseName(
  double progress, {
  required bool facesRight,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (t < .18) return 'hagupit_anticipation';
  if (t < .40) return 'hagupit_sweep_start';
  if (t < .72) return 'hagupit_impact';
  if (t < .84) return 'hagupit_followthrough';
  if (t < .94) return 'hagupit_recovery';
  return 'hagupit_reset';
}

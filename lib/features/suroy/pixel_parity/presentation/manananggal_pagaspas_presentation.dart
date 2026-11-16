String manananggalPagaspasPoseName(
  double progress, {
  required bool facesRight,
}) {
  final t = progress.clamp(0.0, 1.0);

  if (t < .16) return 'pagaspas_anticipation';
  if (t < .32) return 'pagaspas_upstroke';
  if (t < .48) return 'pagaspas_peak';
  if (t < .66) return 'pagaspas_downstroke';
  if (t < .84) return 'pagaspas_recovery';
  return 'pagaspas_reset';
}

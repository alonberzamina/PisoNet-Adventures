String manananggalDefeatPoseName(double progress) {
  final t = progress.clamp(0.0, 1.0);

  if (t < .22) return 'defeat_stagger';
  if (t < .48) return 'defeat_fold';
  if (t < .76) return 'defeat_descend';
  return 'defeat_defeated';
}

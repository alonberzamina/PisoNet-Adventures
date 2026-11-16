import 'being_animation_framework.dart';

/// M13.3B draft: presentation only. Does not resolve attacks or mutate HP.
/// Durations and hit markers remain in manananggal_animation_runtime.dart.
enum ManananggalDagitPhase { anticipation, lunge, impact, recovery }

const double manananggalDagitImpactProgress = 0.58;
const double manananggalDagitRecoveryProgress = 0.72;

ManananggalDagitPhase manananggalDagitPhaseAt(double progress) {
  final t = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
  if (t < 0.30) {
    return ManananggalDagitPhase.anticipation;
  }
  if (t < manananggalDagitImpactProgress) {
    return ManananggalDagitPhase.lunge;
  }
  if (t < manananggalDagitRecoveryProgress) {
    return ManananggalDagitPhase.impact;
  }
  return ManananggalDagitPhase.recovery;
}

String manananggalDagitPoseName(double progress) =>
    'dagit_${manananggalDagitPhaseAt(progress).name}';

String manananggalDagitAsset(double progress, {required bool facesRight}) {
  final direction = facesRight ? 'right' : 'left';
  return 'assets/beings/manananggal_production_atlas/'
      'manananggal_${direction}_${manananggalDagitPoseName(progress)}.png';
}

/// Existing slash artwork is secondary; it cannot appear during wind-up.
double manananggalDagitEffectOpacity(double progress) {
  if (!progress.isFinite || progress < manananggalDagitImpactProgress) {
    return 0.0;
  }
  if (progress <= 0.68) {
    return 0.92;
  }
  if (progress >= 0.88) {
    return 0.0;
  }
  return 0.92 * (1.0 - (progress - 0.68) / 0.20);
}

BeingMotionSample sampleManananggalDagitMotion(
  double progress, {
  required bool facesRight,
  bool reduceMotion = false,
}) {
  if (reduceMotion) {
    return const BeingMotionSample();
  }
  final t = progress.isFinite ? progress.clamp(0.0, 1.0) : 0.0;
  final direction = facesRight ? 1.0 : -1.0;
  double smooth(double value) {
    final u = value.clamp(0.0, 1.0);
    return u * u * (3.0 - 2.0 * u);
  }

  // Whole-figure motion supports independently drawn poses; no limb warping.
  if (t < 0.30) {
    final u = smooth(t / 0.30);
    return BeingMotionSample(
      x: -direction * 0.04 * u,
      y: -0.025 * u,
      rotation: -direction * 0.06 * u,
    );
  }
  if (t < manananggalDagitImpactProgress) {
    final u = smooth((t - 0.30) / 0.28);
    return BeingMotionSample(
      x: direction * (-0.04 + 0.24 * u),
      y: -0.025 - 0.045 * 4.0 * u * (1.0 - u),
      rotation: direction * (-0.06 + 0.12 * u),
    );
  }
  if (t < manananggalDagitRecoveryProgress) {
    // 126 ms hold within the existing 900 ms attack, not an added delay.
    return BeingMotionSample(
      x: direction * 0.20,
      y: -0.025,
      rotation: direction * 0.06,
    );
  }
  final u = smooth((t - 0.72) / 0.28);
  return BeingMotionSample(
    x: direction * 0.20 * (1.0 - u),
    y: -0.025 * (1.0 - u),
    rotation: direction * 0.06 * (1.0 - u),
  );
}

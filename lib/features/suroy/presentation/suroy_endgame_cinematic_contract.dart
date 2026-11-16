enum SuroyEndgameCinematicStage {
  idle,
  tributeVow,
  tributeGather,
  tributeRelease,
  goldCoinFocus,
  legendaryAwakening,
  kaptanReveal,
  complete,
}

/// Presentation-only timing contract for the Court15 KAPTAN sequence.
///
/// Domain state remains authoritative. These durations only control how long
/// the visible Court presentation holds each beat before advancing the
/// existing Tribute / legendary-manifestation services.
class SuroyEndgameCinematicTiming {
  const SuroyEndgameCinematicTiming({
    this.tributeVow = const Duration(milliseconds: 900),
    this.tributeGather = const Duration(milliseconds: 1050),
    this.tributeRelease = const Duration(milliseconds: 850),
    this.goldCoinFocus = const Duration(milliseconds: 850),
    this.legendaryCue = const Duration(milliseconds: 650),
    this.kaptanReveal = const Duration(milliseconds: 1200),
  });

  final Duration tributeVow;
  final Duration tributeGather;
  final Duration tributeRelease;
  final Duration goldCoinFocus;
  final Duration legendaryCue;
  final Duration kaptanReveal;

  Duration delayFor(SuroyEndgameCinematicStage stage) => switch (stage) {
        SuroyEndgameCinematicStage.tributeVow => tributeVow,
        SuroyEndgameCinematicStage.tributeGather => tributeGather,
        SuroyEndgameCinematicStage.tributeRelease => tributeRelease,
        SuroyEndgameCinematicStage.goldCoinFocus => goldCoinFocus,
        SuroyEndgameCinematicStage.legendaryAwakening => legendaryCue,
        SuroyEndgameCinematicStage.kaptanReveal => kaptanReveal,
        SuroyEndgameCinematicStage.idle ||
        SuroyEndgameCinematicStage.complete => Duration.zero,
      };
}

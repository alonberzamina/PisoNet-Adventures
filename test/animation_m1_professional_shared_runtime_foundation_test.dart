import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/professional_being_animation_runtime.dart';

void main() {
  test('all finalized Beings have stable Court scale and idle timing', () {
    const expectedScale = <String, double>{
      'tiyanak': .60,
      'duwende': .60,
      'aswang': .82,
      'sirena': .82,
      'manananggal': .88,
      'tikbalang': .95,
      'kapre': 1,
    };

    expect(
      ProfessionalBeingAnimationRuntime.profiles.keys,
      unorderedEquals(expectedScale.keys),
    );
    for (final entry in expectedScale.entries) {
      final profile = ProfessionalBeingAnimationRuntime.profileFor(entry.key);
      expect(profile.beingId, entry.key);
      expect(profile.occupiedHexScale, entry.value);
      expect(profile.idleDuration, greaterThanOrEqualTo(const Duration(seconds: 2)));
      expect(profile.idleDuration, lessThanOrEqualTo(const Duration(milliseconds: 3200)));
    }
  });

  test('Maya and Diego retain explicit opposing Court directions', () {
    expect(
      ProfessionalBeingAnimationRuntime.facingForOwner('player_a'),
      BeingCourtFacing.mayaRight,
    );
    expect(
      ProfessionalBeingAnimationRuntime.facingForOwner('player_b'),
      BeingCourtFacing.diegoLeft,
    );
  });

  test('shared transient timing is readable and device independent', () {
    expect(
      ProfessionalBeingAnimationRuntime.durationFor(
        'aswang',
        ProfessionalBeingMotion.attack,
      ),
      const Duration(milliseconds: 820),
    );
    expect(
      ProfessionalBeingAnimationRuntime.durationFor(
        'kapre',
        ProfessionalBeingMotion.move,
      ),
      const Duration(milliseconds: 760),
    );
    expect(
      ProfessionalBeingAnimationRuntime.durationFor(
        'duwende',
        ProfessionalBeingMotion.defeat,
      ),
      const Duration(milliseconds: 1200),
    );
    expect(
      ProfessionalBeingAnimationRuntime.maxSimultaneousTransientEffects,
      3,
    );
  });

  test('Reduced Motion resolves essential feedback and stops idle motion', () {
    expect(
      ProfessionalBeingAnimationRuntime.presentationProgress(
        animatedProgress: .3,
        reduceMotion: true,
        motion: ProfessionalBeingMotion.attack,
      ),
      1,
    );
    expect(
      ProfessionalBeingAnimationRuntime.presentationProgress(
        animatedProgress: .8,
        reduceMotion: true,
        motion: ProfessionalBeingMotion.idle,
      ),
      0,
    );
    expect(
      ProfessionalBeingAnimationRuntime.presentationProgress(
        animatedProgress: .4,
        reduceMotion: false,
        motion: ProfessionalBeingMotion.move,
      ),
      .4,
    );
  });
}

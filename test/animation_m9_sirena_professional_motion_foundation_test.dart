import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/sirena_animation_runtime.dart';

void main() {
  test('Sirena professional animation states are complete', () {
    expect(
      sirenaAnimationContracts.keys.toSet(),
      SirenaAnimationState.values.toSet(),
    );
    expect(
      sirenaAnimationContracts.values.every((contract) => contract.frameCount >= 2),
      isTrue,
    );
  });

  test('skills expose distinct readable release and impact timing', () {
    expect(
      sirenaAnimationContracts[SirenaAnimationState.buntotHampas]!
          .impactProgress,
      .60,
    );
    expect(
      sirenaAnimationContracts[SirenaAnimationState.flashFlood]!
          .releaseProgress,
      .58,
    );
    expect(
      sirenaAnimationContracts[SirenaAnimationState.luringSong]!
          .releaseProgress,
      .52,
    );
  });

  test('directional motion mirrors and Reduce Motion remains still', () {
    final maya = sampleSirenaMotion(
      SirenaAnimationState.buntotHampas,
      .5,
      facesRight: true,
    );
    final diego = sampleSirenaMotion(
      SirenaAnimationState.buntotHampas,
      .5,
      facesRight: false,
    );
    expect(maya.x, -diego.x);
    expect(maya.rotation, -diego.rotation);

    final reduced = sampleSirenaMotion(
      SirenaAnimationState.luringSong,
      .5,
      facesRight: true,
      reduceMotion: true,
    );
    expect(reduced.x, 0);
    expect(reduced.y, 0);
    expect(reduced.rotation, 0);
    expect(reduced.scaleX, 1);
    expect(reduced.scaleY, 1);
  });
}

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/dula/presentation/duwende_animation_runtime.dart';

void main() {
  test('Duwende professional animation states are complete', () {
    expect(
      duwendeAnimationContracts.keys.toSet(),
      DuwendeAnimationState.values.toSet(),
    );
    expect(
      duwendeAnimationContracts.values.every((contract) => contract.frameCount >= 2),
      isTrue,
    );
  });

  test('personalized skills expose readable release and impact timing', () {
    final pitik = duwendeAnimationContracts[DuwendeAnimationState.pitikBato]!;
    final punso = duwendeAnimationContracts[DuwendeAnimationState.punso]!;
    final tabi = duwendeAnimationContracts[DuwendeAnimationState.tabiTabiPo]!;
    expect(pitik.releaseProgress, .48);
    expect(pitik.impactProgress, .68);
    expect(punso.releaseProgress, .56);
    expect(tabi.releaseProgress, .62);
  });

  test('directional motion mirrors and Reduce Motion is still', () {
    final maya = sampleDuwendeMotion(
      DuwendeAnimationState.pitikBato,
      .5,
      facesRight: true,
    );
    final diego = sampleDuwendeMotion(
      DuwendeAnimationState.pitikBato,
      .5,
      facesRight: false,
    );
    expect(maya.x, -diego.x);
    expect(maya.rotation, -diego.rotation);

    final reduced = sampleDuwendeMotion(
      DuwendeAnimationState.tabiTabiPo,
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

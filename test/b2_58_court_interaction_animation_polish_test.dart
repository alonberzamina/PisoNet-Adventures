import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main(){
  final source=File(
    'lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart',
  ).readAsStringSync();

  test('B2.58 trap deploy focuses legal hexes and respects Zoom Lock Y',(){
    expect(source.contains('void _panToAvailableTrapHexes()'),isTrue);
    expect(source.contains('final available = _legalTrapHexes();'),isTrue);
    expect(source.contains('if (available.isEmpty || _smallCourtViewport) return;'),isTrue);
    expect(source.contains('final targetY = _manualCameraLocked'),isTrue);
    expect(source.contains('_panToAvailableTrapHexes();'),isTrue);
    expect(source.contains('_trapCameraMotionToken++;\n        setState((){_pendingTrapHex=globalHex;'),isTrue);
  });

  test('B2.58 small screens default locked and deploy pan remains conservative',(){
    expect(source.contains('MediaQuery.sizeOf(context).shortestSide<600'),isTrue);
    expect(source.contains('_manualCameraLocked=true;'),isTrue);
    expect(source.contains('bool get _smallCourtViewport'),isTrue);
    expect(source.contains('if (available.isEmpty || _smallCourtViewport) return;'),isTrue);
    final summonSection=source
        .split('void _panToAvailableSummonHexes()').last
        .split('void _panToAvailableTrapHexes()').first;
    expect(summonSection.contains('_smallCourtViewport'),isFalse);
  });

  test('B2.58 HUD uses responsive fitted composition',(){
    expect(source.contains('B2.58: keep the complete HUD contract'),isTrue);
    expect(source.contains('FittedBox('),isTrue);
    expect(source.contains('fit:BoxFit.scaleDown'),isTrue);
  });

  test('B2.58 movement and affinity visual contracts are present',(){
    expect(source.contains('class _B258MoveVisual'),isTrue);
    expect(source.contains("duration:const Duration(milliseconds:680)"),isTrue);
    expect(source.contains('class _AffinityAura extends StatefulWidget'),isTrue);
    expect(source.contains('class _AffinityAuraPainter extends CustomPainter'),isTrue);
    expect(source.contains("_healPulseByInstance[id]=(_healPulseByInstance[id]??0)+1"),isTrue);
  });
}

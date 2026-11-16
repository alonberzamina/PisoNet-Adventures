import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.19.1.2 GABA creature transform avoids unsupported Matrix4 scale cascade', () {
    final art = File(
      'lib/features/suroy/pixel_parity/presentation/being_battle_art.dart',
    ).readAsStringSync();

    expect(
      art,
      contains('transform: Matrix4.diagonal3Values('),
    );
    expect(
      art,
      contains('..setEntry(\n                        0,\n                        3,'),
    );
    expect(
      art,
      contains('..setEntry(\n                        1,\n                        3,'),
    );

    final creatureLayerStart = art.indexOf(
      'Positioned(\n'
      '                  left: widget.size * .02,',
    );
    expect(creatureLayerStart, greaterThanOrEqualTo(0));

    final gabaTransformStart = art.indexOf(
      'transform: Matrix4.diagonal3Values(',
      creatureLayerStart,
    );
    expect(gabaTransformStart, greaterThanOrEqualTo(0));

    final scaleChild = art.indexOf(
      'child:Transform.scale(',
      gabaTransformStart,
    );
    expect(scaleChild, greaterThan(gabaTransformStart));

    final matrixSection = art.substring(gabaTransformStart, scaleChild);
    expect(matrixSection, isNot(contains('..scale(')));
    expect(matrixSection, isNot(contains('..translate(')));
  });
}

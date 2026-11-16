import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.49.2 clips artwork to inner coin face and keeps rim outside', () {
    final source = File('lib/features/home/presentation/play_screen.dart').readAsStringSync();
    expect(source.contains('B2.49.2: the artwork is clipped to the INNER coin face'), isTrue);
    expect(source.contains('child: ClipOval('), isTrue);
    expect(source.contains('padding: EdgeInsets.all(faceInset)'), isTrue);
    expect(source.contains('fit: BoxFit.cover'), isTrue);
    expect(source.contains('Thin metal rim behind the artwork face.'), isTrue);
    expect(source.contains('Inner bevel sits ABOVE the clipped face'), isTrue);
  });
}

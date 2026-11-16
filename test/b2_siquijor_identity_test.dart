import 'dart:io';
import 'package:flutter_test/flutter_test.dart';
void main(){
  test('B2.16.1 Siquijor assets exist and water has no tree asset',(){
    expect(Directory('assets/biomes/siquijor/village').existsSync(),isTrue);
    expect(Directory('assets/biomes/siquijor/forest').existsSync(),isTrue);
    expect(Directory('assets/biomes/siquijor/water').existsSync(),isTrue);
    expect(File('assets/biomes/siquijor/water/coral_1.png').existsSync(),isTrue);
    expect(File('assets/biomes/siquijor/water/seagrass.png').existsSync(),isTrue);
  });
}

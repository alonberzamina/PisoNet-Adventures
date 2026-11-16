import 'dart:io';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('B2.59 keeps five-stage time cycle and independent visual weather', () {
    final source = File('lib/features/dula/presentation/b1_forest_terrain_prototype_screen.dart').readAsStringSync();
    expect(source, contains('enum _CourtTimeStage { morning, midday, afternoon, darkNight, dawn }'));
    expect(source, contains('enum _CourtWeather { clear, cloudy, rainy }'));
    expect(source, contains('_advanceB259Weather'));
    expect(source, contains('_B259CourtEnvironmentLayer'));
    expect(source, contains('Duration(milliseconds:1500)'));
    expect(source, contains('weatherRoundsRemaining'));
    expect(source, contains('courtWeather'));
  });
}

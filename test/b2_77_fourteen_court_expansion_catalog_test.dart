
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('planned Courts cannot leak into the playable Dev selector', () {
    final source = File(
      'lib/features/home/presentation/play_screen.dart',
    ).readAsStringSync();
    final compact = source.replaceAll(RegExp(r'\s+'), '');

    final selectorStart =
        compact.indexOf('items:BibayCourtManifest.devDulaCourts.map(');
    expect(selectorStart, greaterThanOrEqualTo(0));

    final selectorWindow = compact.substring(
      selectorStart,
      (selectorStart + 1200).clamp(0, compact.length),
    );

    expect(selectorWindow, isNot(contains('plannedCourts')));
    expect(selectorWindow, isNot(contains('allCourts')));
    expect(selectorWindow, isNot(contains('futureCourts')));
  });
}

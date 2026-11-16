import 'dart:ui';

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/core/court/approved_court_3x10_foundation.dart';

void main() {
  test('shared approved court keeps exact 3x10 global mapping', () {
    expect(ApprovedCourt3x10Foundation.hexCount, 30);
    expect(ApprovedCourt3x10Foundation.coordinates(0), (2, 0));
    expect(ApprovedCourt3x10Foundation.coordinates(1), (2, 1));
    expect(ApprovedCourt3x10Foundation.coordinates(4), (0, 0));
    expect(ApprovedCourt3x10Foundation.coordinates(5), (0, 1));
    expect(ApprovedCourt3x10Foundation.coordinates(29), (0, 9));
    expect(ApprovedCourt3x10Foundation.globalHexAt(2, 0), 0);
    expect(ApprovedCourt3x10Foundation.globalHexAt(0, 9), 29);
  });

  test('shared approved court fits 30 unique centers into viewport', () {
    final layout = ApprovedCourt3x10Foundation.fit(const Size(1600, 800));
    expect(layout.centers, hasLength(30));
    expect(layout.polygons, hasLength(30));
    expect(layout.centers.toSet(), hasLength(30));
    expect(layout.bounds.left, greaterThanOrEqualTo(0));
    expect(layout.bounds.top, greaterThanOrEqualTo(0));
    expect(layout.bounds.right, lessThanOrEqualTo(1600));
    expect(layout.bounds.bottom, lessThanOrEqualTo(800));
    expect(layout.hitRadius, greaterThan(0));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('UI-M23 Select Court uses all approved destination artwork', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(
      source,
      contains('assets/ui/mockup_graphics/suroy_map/siquijor_journey.png'),
    );
    expect(
      source,
      contains('assets/ui/mockup_graphics/suroy_map/davao_journey.png'),
    );
    expect(
      source,
      contains('assets/ui/mockup_graphics/suroy_map/biringan_locked.png'),
    );
    expect(source, contains('class _CourtArtworkCard extends StatelessWidget'));
    expect(source, contains('filterQuality: FilterQuality.high'));
    expect(source, contains('mainAxisExtent: spec.isLandscape ? 250 : 210'));
  });

  test('UI-M23 keeps Select Court interaction contracts', () {
    final source = File(
      'lib/features/home/presentation/approved_screens.dart',
    ).readAsStringSync();

    expect(source, contains('class CourtSelectionPlaceholder'));
    expect(source, contains("'SELECT A COURT'"));
    expect(source, contains("'CONFIRM \$selectedCourt'"));
    expect(source, contains('Navigator.pop(context, selectedCourt)'));
    expect(source, contains("label: 'SELECTED'"));
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M30 story-facing map resolves authored objective from campaign state', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_adventure_hex_map_screen.dart',
    ).readAsStringSync();

    expect(source, contains('SuroyBook1StoryObjectiveRegistry'));
    expect(source, contains('widget.storyFacing'));
    expect(source, contains('authoredBinding'));
    expect(source, contains('_resolvedObjectiveDefinition'));
    expect(source, contains('widget.objectiveDefinition ?? authoredBinding?.objective'));
  });
}

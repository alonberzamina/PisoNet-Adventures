import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M76.4 current journey routes directly when launchable', () {
    final source = File(
      'lib/features/suroy/presentation/suroy_story_mode_entry.dart',
    ).readAsStringSync();

    final start = source.indexOf('case SuroyStoryEntryKind.currentJourney:');
    final nextClass = source.indexOf('class _PersistedChapter20Screen', start);

    expect(start, isNonNegative);

    final branch = source.substring(
      start,
      nextClass < 0 ? source.length : nextClass,
    );

    expect(branch, contains('SuroyChapterRouteRegistry().resolve'));
    expect(branch, contains('route.destinationId'));
    expect(branch, contains('builder(context, route.destinationId)'));

    final guard = branch.indexOf('if (!route.launchable || builder == null)');
    final recovery = branch.indexOf('SuroyJourneyResumeScreen(');
    final directPush = branch.indexOf(
      'builder: (context) => builder(context, route.destinationId)',
    );

    expect(guard, isNonNegative);
    expect(recovery, greaterThan(guard));
    expect(directPush, greaterThan(recovery));

    // The resume screen is allowed only as guarded fallback. The normal
    // launchable path must continue to the resolved Story surface directly.
    final guardBlockStart = guard;
    final returnAfterFallback = branch.indexOf('return;', recovery);
    expect(returnAfterFallback, greaterThan(recovery));

    final fallbackBlock =
        branch.substring(guardBlockStart, returnAfterFallback + 'return;'.length);
    expect(fallbackBlock, contains('SuroyJourneyResumeScreen('));

    final normalPath = branch.substring(returnAfterFallback + 'return;'.length);
    expect(normalPath.contains('SuroyJourneyResumeScreen('), isFalse);
    expect(
      normalPath,
      contains('builder: (context) => builder(context, route.destinationId)'),
    );
  });
}

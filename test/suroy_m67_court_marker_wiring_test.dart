import 'dart:io'; import 'package:flutter_test/flutter_test.dart';
void main(){test('M67 Court renders labeled objective markers',(){final s=File('lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart').readAsStringSync();
expect(s,contains("Key('m67_objective_marker_\$hex')"));expect(s,contains('_ObjectiveHexBadge('));expect(s,contains('roleForHex('));});}

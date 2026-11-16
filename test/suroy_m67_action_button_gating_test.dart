import 'dart:io'; import 'package:flutter_test/flutter_test.dart';
void main(){test('M67 action button is exact-hex gated',(){final s=File('lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart').readAsStringSync();
expect(s,contains('actionReady('));expect(s,contains('selectedBeingHex: selectedBeingHex'));expect(s,contains("Key('m66_objective_action')"));});}

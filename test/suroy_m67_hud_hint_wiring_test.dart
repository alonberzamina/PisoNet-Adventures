import 'dart:io'; import 'package:flutter_test/flutter_test.dart';
void main(){test('M67 HUD carries scenario tactical hint',(){final s=File('lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart').readAsStringSync();
expect(s,contains("Key('m67_objective_hint')"));expect(s,contains('tacticalHint('));});}

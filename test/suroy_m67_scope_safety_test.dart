import 'dart:io'; import 'package:flutter_test/flutter_test.dart';
void main(){test('M67 stays Suroy isolated',(){for(final p in ['lib/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart','lib/features/suroy/replay/presentation/suroy_replay_court_screen.dart']){final s=File(p).readAsStringSync();
expect(s.contains('DulaMatchController'),isFalse);expect(s.contains('LocalDula'),isFalse);expect(s.contains('saveCampaign'),isFalse);expect(s.contains('consumedCoinIds'),isFalse);}});}

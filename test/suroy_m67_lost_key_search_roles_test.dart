import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/domain/suroy_replay_runtime.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 Lost Key candidate hexes telegraph SEARCH before recovery',(){
final s=const SuroyReplayRuntime().beginLostKey(seed:1);
for(final h in s.scenario.objective.possibleItemHexes){
expect(SuroyReplayObjectivePresentation.roleForHex(s,h),SuroyReplayObjectiveHexRole.search);}});}

import 'package:flutter_test/flutter_test.dart';
import 'package:pisonet_adventures/features/suroy/replay/presentation/suroy_replay_objective_presentation.dart';
void main(){test('M67 defines distinct Court telegraph roles',(){
expect(SuroyReplayObjectiveHexRole.values,containsAll(<SuroyReplayObjectiveHexRole>[
SuroyReplayObjectiveHexRole.search,SuroyReplayObjectiveHexRole.hold,
SuroyReplayObjectiveHexRole.defend,SuroyReplayObjectiveHexRole.extraction,
SuroyReplayObjectiveHexRole.escape,SuroyReplayObjectiveHexRole.ritual]));});}

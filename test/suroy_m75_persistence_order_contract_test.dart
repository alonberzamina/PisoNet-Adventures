import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('M75 saves destination party before committing campaign transition', () {
    final source = File(
      'lib/features/suroy/data/suroy_book1_endgame_transition_service.dart',
    ).readAsStringSync();

    final saveParty = source.indexOf('partyRepository.saveForMap(');
    final saveCampaign = source.indexOf('campaignRepository.saveCampaign(');
    final clearSource = source.indexOf('partyRepository.clearForMap(');

    expect(saveParty, isNonNegative);
    expect(saveCampaign, greaterThan(saveParty));
    expect(clearSource, greaterThan(saveCampaign));
    expect(source, contains('destinationPartySaved: true'));
  });
}

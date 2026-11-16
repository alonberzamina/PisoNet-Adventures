import '../../../core/enums/affinity_type.dart';

/// The three identities of a Story Mode Being are deliberately separate.
///
/// A manifestation identity answers "what appeared?", a gameplay identity
/// answers "what rule/profile does it use?", and a story identity answers
/// "which narrative actor is speaking/being referenced?".
class SuroyBeingIdentity {
  const SuroyBeingIdentity({
    required this.beingId,
    required this.manifestationIdentityId,
    required this.gameplayIdentityId,
    required this.storyIdentityId,
  });

  final String beingId;
  final String manifestationIdentityId;
  final String gameplayIdentityId;
  final String storyIdentityId;
}

enum SuroyManifestationState {
  manifested,
  hidden,
  battleActive,
  becomingTribute,
  returnedToCore,
  dismissed,
}

/// Runtime representation of one Being manifestation in a Suroy encounter.
///
/// This is intentionally not a BattleBeingInstance. Tribute is a lifecycle
/// transition, not defeat or HP reaching zero.
class SuroyManifestation {
  const SuroyManifestation({
    required this.instanceId,
    required this.identity,
    required this.state,
    this.currentHex,
    this.sourceCoinId,
    this.affinities = const <AffinityType>{},
  });

  final String instanceId;
  final SuroyBeingIdentity identity;
  final SuroyManifestationState state;
  final int? currentHex;
  final String? sourceCoinId;
  final Set<AffinityType> affinities;

  String get beingId => identity.beingId;

  bool get isActiveManifestation =>
      state == SuroyManifestationState.manifested ||
      state == SuroyManifestationState.hidden ||
      state == SuroyManifestationState.battleActive;

  SuroyManifestation copyWith({
    SuroyManifestationState? state,
    int? currentHex,
    bool clearCurrentHex = false,
    String? sourceCoinId,
    bool clearSourceCoinId = false,
    Set<AffinityType>? affinities,
  }) {
    return SuroyManifestation(
      instanceId: instanceId,
      identity: identity,
      state: state ?? this.state,
      currentHex: clearCurrentHex ? null : (currentHex ?? this.currentHex),
      sourceCoinId:
          clearSourceCoinId ? null : (sourceCoinId ?? this.sourceCoinId),
      affinities: affinities ?? this.affinities,
    );
  }
}

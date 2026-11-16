# Local Dula M2.21 — Production Match Rules Domain

## Scope
Adds the production Local Dula host-configurable match-rules contract only. This milestone intentionally does not change LAN room creation, discovery, lobby UI, readiness, or Dula runtime behavior yet.

## Approved settings
- Initial ALN Energy: 3 / 4 / 5
- ALN Gain per Round: +1 / +2
- Move / Attack per Being: 1 / 2 / 3
- Actions per Turn: 3 / 4 / 5
- Maximum Summoned Beings per Game: 3 / 4 / 5
- Battle Tray Coin Limit: 5 / 8 / 12

## Production defaults
Current Local Dula opening behavior is preserved for the next migration step:
- Initial ALN 3
- Gain +1
- Move/Attack 1
- Actions 3
- Summons 3
- Coin limit 5 (current Quick 5 default)

## Contract behavior
`LocalDulaMatchRules` is independent of Dev Tray settings and provides:
- strict approved-value validation
- immutable `copyWith`
- complete JSON serialization
- strict `tryFromJson` rejection of missing/illegal contracts
- value equality/hashCode
- stable rules fingerprint for future room advertisement/snapshot integrity

## Deferred to M2.21.1+
- host pre-room Match Settings screen
- host tray validation against selected coin limit before room creation
- immutable room advertisement contract
- pre-join joiner tray validation
- locked post-join lobby settings
- runtime application of the selected rules
- reconnect/rematch snapshot preservation

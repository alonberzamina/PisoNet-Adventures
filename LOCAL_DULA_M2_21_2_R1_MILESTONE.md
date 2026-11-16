# Local Dula M2.21.2 R1 — Recovery Handshake Compatibility

Repairs reconnect/desync regression introduced by immutable room-contract handshake validation.

## Contract behavior
- Discovered-room joins remain strict: Court, tray format and rules fingerprint must match the selected advertisement.
- Maya rejects a discovered join when the requested advertised contract changed.
- Manual/legacy low-level connections without an advertised fingerprint remain compatible with pre-M2.21.2 helloAck fixtures.
- If a manual connection supplies match rules, those rules and fingerprint are still validated.
- Match recovery/resume continues to use the already-preserved authoritative snapshot contract.

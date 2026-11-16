# Local Dula M2.21.2 — Immutable Room Advertisement Contract

- Advertised rooms now carry the host-selected Court and complete `LocalDulaMatchRules`.
- The six-rule payload is protected by the stable `LocalDulaMatchRules.fingerprint`.
- Discovery ignores malformed rules, fingerprint mismatches, and tray-format/coin-limit mismatches.
- The discovered room model retains the exact match contract for pre-join inspection.
- The hello/ack handshake carries and verifies the same contract so discovery cannot silently become a different match during connection.
- Nearby room cards expose coin limit, Court, ALN start/gain, actions, move/attack, and summon cap.
- This milestone does not yet introduce the stricter M2.21.3 pre-join eligibility/rejection UX.

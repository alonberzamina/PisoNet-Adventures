# Local Dula M2.21.3 — Pre-Join Match Requirement Validation

## Scope
- Uses the immutable M2.21.2 room contract as the source of join requirements.
- Validates Diego's saved tray for the advertised 5/8/12 coin format before a discovered-room socket is opened.
- Requires exact coin count, matching format, normal Local Dula tray legality, at least one Being, known coin IDs, copy limits, and a matching tray fingerprint.
- Shows invalid discovered rooms as locked and offers EDIT BATTLE TRAY.
- Revalidates after returning from the Tray editor.
- Maya independently validates the incoming manifest during hello and rejects `trayRequirementsNotMet` if it does not satisfy the frozen room contract.
- Manual/recovery protocol compatibility is preserved; recovery of an already-started match does not re-run fresh-room tray admission.

## Not in this milestone
- Runtime enforcement of configurable ALN/actions/movement/summon values in DulaMatchController.
- Match snapshot/rematch persistence of the full match-rules object.

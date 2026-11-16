# B2.54 — Zoom Lock + Session Continue Foundation

- Added New Court manual camera Zoom Lock. Lock preserves the current transform and blocks only manual pan/pinch gestures.
- Automatic/game-directed camera behavior remains independent of the manual lock.
- Added an in-process Dula session snapshot foundation that preserves the live match controller, timer, Court Being hex positions, Day/Night shift, selected tray coin, camera transform, and Zoom Lock state when leaving an unfinished live Dula.
- Test Tray exposes CONTINUE DULA whenever an unfinished local Dula session exists.
- Starting a new Dula clears/replaces the prior local continue session.
- Online 1v1 server-authoritative disconnect/reconnect persistence remains a future backend milestone; B2.54 establishes the UI/session contract only.
- Suroy remains Coming Soon and can reuse the same session contract later.
- Legacy Court remains outside this feature.

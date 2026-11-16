# Local Dula M2.21.1 — Host Pre-Room Match Setup

## Scope
Maya now configures the Local Dula match before a LAN room is created.

## Implemented
- Removes automatic Quick 5 room creation when the Host screen opens.
- Adds Host Match Setup with:
  - Initial ALN: 3 / 4 / 5
  - ALN gain / round: +1 / +2
  - Move / Attack per Being: 1 / 2 / 3
  - Actions / turn: 3 / 4 / 5
  - Summons / game: 3 / 4 / 5
  - Battle Tray coin limit: 5 / 8 / 12
  - Court selection
- Maps 5 / 8 / 12 to the existing Quick 5 / Standard 8 / Full 12 saved Battle Trays.
- CREATE ROOM is disabled until the Court is selected and the Host has a valid tray with the exact selected coin count.
- EDIT TRAY opens the correct saved tray format before room creation.
- Room creation passes the completed LocalDulaMatchRules and Court into the LAN session.
- Once the room exists, Court and tray-limit configuration are locked in the lobby.

## Deliberately deferred
- Advertising the full match-rules object to discovered rooms.
- Pre-join Joiner validation against the advertised rules contract.
- Runtime combat-controller enforcement of the five variable gameplay rules.

Those belong to the following milestones.

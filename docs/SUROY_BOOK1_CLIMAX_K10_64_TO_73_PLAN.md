# Suroy Book 1 Climax — K.10.64 to K.10.73

## Current milestone — Chapter 16–20 Continuous Story R1

Implemented; target automated validation and continuous-play visual acceptance pending.
The playable Story begins at Chapter 16. Chapters 1–15 are deferred by the user.
BOOKS → BOOK 1 → CONTINUE resumes the reached canonical chapter directly.
START CHAPTER 16 is a separate explicit action: it archives the replaced Story
owners, saves the authored opening party/tray/exploration/campaign, and enters the
production Court. RESTORE PREVIOUS STORY restores those exact archived owners.
An empty Story slot presents the same start action without writing until selected.
Canonical Chapter 16–19 savepoints route through the existing Story maps, not the
older prototype Tribute-checkpoint recovery screen. Chapter 20 and the epilogue
retain their existing completion routes. Corrupt/missing combat snapshots still
fail closed in the existing Court loader.

Incoming baseline: CH19–CH20 Stabilization R1 accepted visually by the user;
3,249 tests passed, 140 Dula hashes matched, and analysis reported zero errors /
zero warnings with 161 informational findings under --no-fatal-infos. All R1
combat and ending fixes are retained. Historical notes below remain historical.


## Current implementation — 16 October 2026

**SUROY CH19–CH20 Stabilization R1: implemented; Windows validation and visual acceptance pending.**

The source includes Chapter 19 Tribute, Kaptan/Bakunawa combat, four victory panels,
Court victory dialogue, eight farewell lines, and Chapter 20's five illustrated credits.
Stabilization R1 adds repeatable safe rear reinforcements, consistent rain-sequence
interruption for ordinary Kidlat targets, and idempotent ending-completion recovery.
Historical K-series fields and notes below are retained for regression compatibility;
they do not describe the latest implemented feature boundary.

Incoming evidence: 3,240 tests passed on the user's Windows target; 140 Dula hashes
match the supplied baseline. The previous analyzer exit code was 1 without diagnostic
output. R1 analyzer, focused/full tests, and visual QA must be run before COMPLETE.
Next: validate this patch, then resolve any remaining analyzer or visual findings.


Status: **K.10.69 IMPLEMENTED — validate before K.10.70**

Validated incoming baseline: **M77.36K.10.68.2, +3197 tests passed**

The authoritative machine-auditable companion is:

`lib/features/suroy/domain/suroy_book1_climax_milestone_contract.dart`

Every future implementation chat must read that contract and this document
before changing Trio Last Stand, the former Coin Shine checkpoint, GABA
Bakunawa reveal, Gold Kaptan Coin, Tribute, or Kaptan.

## Locked sequence

### M77.36K.10.64 — Trio Last Stand Endurance and Nanai Hints

Implementation status: **IMPLEMENTED**

- Preserve the existing tense three-response Last Stand.
- Make it longer through at least two authored pressure beats per response,
  not enemy HP inflation.
- Nanai gives exactly three messages: one at each response boundary.
- Response 1 warns the trio not to scatter.
- Response 2 directs them to break the nearest threat and move together.
- Response 3 identifies the final response and promises to tear away the fog
  if they survive.
- Normal Being-style GABA turns, movement, attacks, damage, cooldowns, save,
  resume, and failure rules remain authoritative.
- Do not enter the reveal or show any Gold Coin.

Implemented boundary:

- Each response now owns two separate two-GABA pressure groups, for six
  pressure beats total. No GABA max HP was increased.
- Pass resolves an ordinary hostile phase while a pressure group survives; it
  cannot skip that group or increment the response.
- Clearing beat one atomically saves and opens beat two. Clearing beat two
  atomically advances to the next response and its single Nanai boundary hint.
- The endurance and delivered-hint cursor persists beside the historical
  three-response counter; legacy K.10.62/K.10.63 saves derive a safe beat-one
  cursor without a new storage owner.
- Completed K.10.64 gameplay holds on the live Court until K.10.68 atomically
  enters Nanai's reveal; the trio-mounted Coin Shine route stays disabled.

### M77.36K.10.65 — Gold Kaptan Coin Visual Identity

Implementation status: **IMPLEMENTED — VISUAL V1 APPROVED**

- Design and obtain explicit visual approval for one aged Gold Kaptan Coin.
- It needs a cinematic close-up source and a readable Battle Tray rendition.
- It comes only from the old pouch inside the Balete tree.
- It never appears above Aswang, Tikbalang, or Duwende.
- Register assets only; do not grant or consume the Coin yet.

Implemented boundary:

- Approved V1 is one transparent 1254 × 1254 aged-gold source with a bold sun,
  layered storm-cloud and central lightning relief.
- The design contains no portrait, text, Baybayin, pseudo-writing or Greek /
  Roman deity imagery, preserving K.10.67's independent Kaptan design.
- The registered cinematic diameter is 420 logical pixels and the Battle Tray
  diameter is 64 logical pixels; both use the same source asset.
- The art remains unmounted. No panel, inventory grant, Coin use, Tribute,
  consumption or Kaptan manifestation is reachable from K.10.65.

### M77.36K.10.66 — GABA Bakunawa Court Asset

Implementation status: **IMPLEMENTED — NORMAL V1 WITH COURT GABA EFFECT**

- Design and approve the large GABA Bakunawa Court artwork.
- It is staged on the physical right and faces the trio.
- Provide reveal and required established final-battle presentation states.
- Reuse dedicated Bakunawa architecture. Never add it to the ordinary generic
  GABA kind enum.
- Asset validation only; no live reveal or active fight.

Implemented boundary:

- The transparent 1620 × 971 master is a clean normal Bakunawa with intact
  blue-black scales and aquatic fins; no GABA corruption is baked into it.
- Its registered Court surface spans five columns and all three rows, stages
  on the physical right, and faces left toward the trio.
- A dormant reusable wrapper applies the established purple/red animated GABA
  aura around the normal source, with a static Reduce Motion frame.
- Hidden, partial-emergence, shrouded, exposed, final-invocation, defeated and
  overwhelmed styles map to the existing dedicated Bakunawa presentation
  phases. The asset is not mounted by K.10.66.

### M77.36K.10.67 — Kaptan Court Asset

Implementation status: **IMPLEMENTED — FACELESS V2 APPROVED**

- Design and approve a precolonial Visayan sky ruler, not a Greek Zeus copy.
- Provide Tribute arrival, idle, movement, attack, hit, departure/defeat, and
  victory presentation states required by the existing climax.
- Reuse the established Kaptan identity and runtime.
- Asset validation only; Tribute remains unreachable.

Implemented boundary:

- Approved V2 is one transparent 1024 × 1536 full-body Kaptan master staged
  on the physical left and facing right toward Bakunawa.
- Kaptan's face remains completely hidden beneath supernatural storm-shadow;
  the headpiece and subtle blue profile rim preserve his orientation.
- Precolonial Visayan woven textiles, indigenous goldwork, shell ornaments,
  bare feet and Pintados-style tattoos replace Greek/Roman deity imagery.
- Code-owned styles register Tribute arrival, idle, movement, Holy Rain
  attack, hit, departure/defeat and victory around one stable identity.
- The asset remains unmounted. Coin use, Tribute, manifestation and live
  climax handoff remain deferred.

### M77.36K.10.68 — Nanai Alitaptap Battlefield Reveal

Implementation status: **IMPLEMENTED**

- The old trio-mounted Coin Shine presentation is superseded and removed.
- After the final Last Stand response, Nanai casts a spell.
- Her alitaptap sweep all 30 Siquijor hexes and permanently clear the fog.
- The live Court reveals many GABA Beings and GABA Bakunawa on the physical
  right while commands remain blocked.
- Existing K.10.63 Coin Shine checkpoint saves migrate into this reveal once;
  they must never replay coins on the trio or duplicate the one-shot.
- Panels and Tribute remain deferred.

Implemented boundary:

- Completed K.10.64 Last Stand now enters the registered Chapter 18 Bakunawa
  reveal checkpoint instead of the trio-mounted Coin Shine scene.
- Nanai's Court-bound spell circle releases the isolated, established tutorial
  Alitaptap guide across the live Court while a left-to-right hex sweep clears
  all 30 fog hexes. K.10.68.1 removes the substitute 42-dot renderer and keeps
  the tutorial's three-second orbit, lime/warm colors, white wings, halos and
  accessibility semantics without importing the frozen Dula implementation.
- K.10.68.2 replaces polygon-only reveal holes with a full-height Court sweep.
  Every pixel of fog behind the Alitaptap front is removed, so no lower-row
  zigzag or between-hex fog residue can survive the completed reveal.
- Seven presentation-only ordinary GABA Beings stage on authored physical-right
  hexes. They create no PvE enemy, HP, turn, action or persistence owner.
- The approved normal Bakunawa master mounts on the physical right in its
  dedicated shrouded phase with the existing Court GABA aura wrapper.
- HUD, Pass, navigation, Court commands, hex borders and numbers remain behind
  the full-screen cinematic gate and black bars through the visible reveal.
- Armed and previously completed K.10.63 Coin Shine saves both project into
  the new destination and play the Alitaptap reveal exactly once. The legacy
  Coin one-shot is preserved; the new reveal owns its own consumed ID.
- Destination party/runtime are saved before the reveal. Completion atomically
  saves the 30-hex exploration state and one-shot with rollback of live owners.
- Canonical QA composes the same reveal without writing player storage.
- After completion the fully revealed army and Bakunawa remain visible, while
  K.10.69 Balete panels and all Tribute behavior remain unreachable.

### M77.36K.10.69 — Balete Gold Coin Discovery Panels

Implementation status: **IMPLEMENTED**

Play exactly four resumable cinematic panels after the battlefield reveal:

1. The faceless Boy searches inside the old Balete tree.
2. The Boy finds an old tied coin pouch.
3. The Boy reveals the Gold Kaptan Coin from the pouch.
4. Aswang, Tikbalang, and Duwende look sincerely at the Boy.

Each beat uses its own full-screen 16:9 cinematic artwork. Do not reconstruct
these panels from Court actors, filtered sprites, code-painted props, or a
runtime collage. The approved Boy, Coin, Aswang, Tikbalang, Duwende, Balete
setting, and Chapter 16 painterly lighting are the visual continuity anchors.

Return to the same revealed Court after panel four. Do not grant the Coin or
start Tribute in this milestone.

### M77.36K.10.70 — Revealed Court Dialogue and Boy Refusal

Implementation status: **IMPLEMENTED**

- Court-only cinematic dialogue occurs over the visible GABA army and
  Bakunawa.
- The dialogue acknowledges the overwhelming force.
- Nanai explains how Tribute can call Kaptan and that the offered Coin cannot
  return.
- The Boy refuses.
- The trio speaks sincerely; they do not command him or erase his choice.
- End without automatic Tribute. The player must perform the decision.

Nine campaign-owned lines resume exactly where interrupted. The revealed GABA
army and shrouded Bakunawa remain mounted on the same Court. Nanai and the Boy
use Court dialogue while Aswang, Tikbalang, and Duwende speak from their actual
hexes. The final acknowledgement consumes only the K.10.70 one-shot; no Coin
inventory, tray tutorial, Tribute transaction, Kaptan summon, combatant, turn,
or hostile handoff is introduced.

### M77.36K.10.71 — Gold Coin Battle Tray and Alitaptap Tribute Tutorial

- Atomically grant the discovered Gold Kaptan Coin to the Suroy Battle Tray.
- Return to the live Court with the tray interactive.
- Reuse the established Nanai alitaptap tutorial language and behavior; do not
  create detached arrows or a parallel tutorial system.
- Guide: open tray -> select Gold Kaptan Coin -> choose Tribute Summon ->
  explicitly confirm OFFER THE COIN.
- Persist every tutorial cursor.
- Pass, hostile handoff, and unrelated commands remain blocked until the
  guided decision finishes.
- Kaptan manifestation remains deferred.

### M77.36K.10.72 — Kaptan Tribute Transaction and Climax Handoff

- Reuse the existing Tribute transaction.
- Consume the Gold Kaptan Coin exactly once only after the durable commit.
- Play Kaptan's Tribute arrival on the live Court.
- Preserve reached trio, GABA, Bakunawa, fog, turn, and presentation owners.
- Hand off to the existing Kaptan/GABA Bakunawa climax runtime.
- Failed commits restore the Coin and armed Tribute for safe retry.
- Do not redesign Holy Rain, anchors, exposed phases, or victory behavior.

### M77.36K.10.73 — Integrated Climax Acceptance and Compatibility

- Validate the complete K.10.64–K.10.72 Story sequence and canonical QA.
- Resume-test every response, reveal, panel, dialogue, tutorial, Tribute, and
  handoff cursor.
- Validate Reduce Motion, phone readability, Court occupancy, asset bounds,
  timing, and performance.
- Validate old K.10.63 checkpoint compatibility.
- Full analyzer, focused regressions, full Flutter suite, Dula SHA-256 guard,
  and dedicated-boss architecture guards must pass.

## Global prohibitions

- No Gold Coin or Coin Shine on the trio.
- No automatic Tribute after the Boy refuses.
- No parallel Tribute, tutorial, Kaptan, or Bakunawa engine.
- No ordinary generic GABA Bakunawa or Manananggal branch.
- No Dula imports or Dula source edits.
- No unrelated economy, Replay, or post-climax scope expansion.

## Superseded plan text

The former broad M79–M81 wording and its authored
`Aswang -> Tikbalang -> Duwende` Tribute order are superseded for this climax
by K.10.64–K.10.73. Historical code may remain until its replacement milestone
can migrate it safely; do not delete working foundations merely because the
new narrative route supersedes them.

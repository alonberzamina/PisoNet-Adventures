# B2.74 — Isolated Turn Clock and Round 20 Pressure

B2.74 repairs intermittent time carryover between Maya and Diego and adds the
approved late-match timer rule.

## Timer rules

- Rounds 1–19 give each incoming player a complete 3:00 turn.
- Round 20 onward gives each incoming player a complete 1:30 turn.
- Every handoff cancels the outgoing periodic timer and creates a guarded timer
  for the incoming player.
- Delayed transition callbacks are generation-checked and cannot affect a newer
  turn.
- Manual PASS and automatic timeout share the same protected transition path.
- The countdown pauses during the turn banner and resumes only when the new
  turn becomes playable.
- Saved Dula sessions restart their clock and normalize restored time against
  the current round's maximum.

No Court, affinity, combat, art, animation, or audio behavior changes.

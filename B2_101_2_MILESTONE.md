# B2.101.2 — Nanai scale and test matcher repair

- Increases fixed lower-right Nanai by approximately 18 percent while keeping
  the approved message bubble position unchanged.
- Replaces the invalid `doesNotContain` test call with Flutter Test's supported
  `isNot(contains(...))` matcher composition.
- Contains no Court gameplay, ALN, tutorial-flow, or bubble-layout changes.

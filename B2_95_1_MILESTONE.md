# B2.95.1 — Summon Camera Multi-Ticker Repair

Evidence: Android runtime reported that the Court used
`SingleTickerProviderStateMixin` while multiple tickers were created.

- Replaces the Court's single-ticker provider with `TickerProviderStateMixin`.
- Centralizes stop, dispose, and reference cleanup for summon camera animation controllers.
- Cleans a completed controller in a microtask after its status notification.
- Adds sequential Maya → Diego → Maya animation coverage.
- Preserves B2.94 Home geometry and B2.95 controller reattachment.
- Makes no gameplay, gauntlet, affinity, Court asset, or Trap changes.

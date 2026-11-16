# SUROY BOOK 1 ENTRY STYLE R1.4

Restyles the Chapter 16 start page to use the app's shared menu components:
PisonetScreenScaffold, MythicBackdrop, OrnateFrame, PisonetOrnateButton and Cinzel
headings. The existing Suroy artwork forms the story header. Wide screens use
artwork beside the actions; narrow screens stack them in a scrollable panel.

Existing start, archive, restore, loading and retry behavior is retained.
There are no new assets, story changes, save schema changes or Dula edits.
Requires Story Defeat Overlay R1.3. Installer runs analysis, existing Story entry
and defeat/retry focused checks, then the full suite and Dula hash guard.

Local package/hash checks passed. Flutter and visual acceptance remain pending
on Windows. Verify the page in landscape and portrait, including an existing
save with Restore Previous Story visible, and at enlarged text size.

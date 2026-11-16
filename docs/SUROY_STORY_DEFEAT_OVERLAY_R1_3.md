# SUROY STORY DEFEAT OVERLAY R1.3

Requires validated Story Defeat Retry R1.2.

The existing Court and HUD remain mounted behind Defeat. A translucent dark
scrim and compact centered panel show the fallen companion, Retry Encounter
and Back to Menu. The panel scrolls on short screens and respects safe areas.

Court pointer input, keyboard focus, accessibility interaction and animations
are paused under the overlay. The scrim cannot be dismissed by tapping outside.
Automatic turn scheduling and pending turn validity reject defeat. Existing
combat guards, persistence, checkpoint retry and scripted exemptions remain.

Regression updates assert the Court remains mounted, a modal barrier and input
blocker are present, Court MOVE and Pass are disabled, animation ticking is
paused, and Retry still restores the saved healthy checkpoint.

Packaging validation checks source/payload hashes and the 140-file Dula guard.
Flutter validation is pending on Windows; the installer runs analysis, affected
focused tests and the full suite. Visual acceptance: defeat must retain the
battlefield beneath the dimming, block Court actions, and allow Retry normally.

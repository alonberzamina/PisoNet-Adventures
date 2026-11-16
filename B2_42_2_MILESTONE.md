# B2.42.2 — New Court Interaction & Direct Attack Fixes

- Legal direct Player attacks now complete Heart-loss resolution on the New Court. Until B2.43 replaces legacy reactive Trap handling, an engine-opened legacy reactive hand window is declined by the New Court presentation so a legal HUD attack cannot appear inert.
- Home Guard behavior is preserved: guarded Player HUDs are not direct targets.
- MOVE / ATTACK / SUMMON instruction banners are removed from normal battle flow.
- Invalid MOVE and SUMMON taps no longer create queued/stuck SnackBars; they remain in the active mode and emit only lightweight non-blocking SFX.
- Successful MOVE and SUMMON no longer show routine completion popups.
- Repeated legal Home-zone summons remain one-Being-per-hex, not one-Being-per-zone.
- Being Action Ring and attack-choice overlays use a safe top inset so controls remain below the top HUD/zone-label edge while staying topmost over Court content.
- New Court BGM uses the supplied `dula ta suroy ta - siquijor - mellow.MP3`, loops continuously during Court play, and is presentation-only.
- Battle SFX foundation centralizes reusable event hooks for focus/ring/summon/move/attack/damage/Heart loss/defeat/invalid/trap events. Initial fallback uses platform system sounds; authored SFX assets can replace them later without gameplay changes.
- Trap exact-hex deployment and hidden Trap Activation Protocol remain B2.43.

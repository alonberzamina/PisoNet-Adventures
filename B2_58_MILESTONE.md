# B2.58 — Court Interaction & Animation Polish

Baseline: B2.57.

## Locked implementation

- Trap DEPLOY auto-focus now targets currently legal deployment hexes for deployable traps such as Snare Wire and Ipo-ipo.
- Zoom Lock rules apply to automatic DEPLOY focus: when locked, camera scale and vertical/Y framing are preserved while horizontal X focus is allowed.
- Small-screen live Court disables automatic SUMMON and Trap DEPLOY panning because the full Court is already visible.
- Small-screen live Court defaults Zoom Lock to ON. Continue Dula restores the saved lock preference instead of forcing the default.
- Trap placement selection cancels any remaining automatic camera frames so the second tap remains a reliable confirmation gesture.
- Top HUD uses responsive scale-down composition to avoid RenderFlex overflow while retaining Maya/Diego, Round, active player, Day/Night, timer, pause, and Zoom Lock information.
- Being movement now has a short presentation animation from source hex toward destination hex before the field placement map settles at the destination.
- Zone Affinity has a constant subtle green aura while a Being occupies qualifying affinity terrain, including full-HP Beings.
- Actual affinity healing adds a stronger brief healing burst plus the existing floating actual heal amount. Healing remains +30 HP per round, capped at max HP.
- Sirena Aquatic Affinity remains Coast + Water/Ocean.

## Protected behavior

- B2.57 affinity mechanics and B2.56.1 summon confirmation remain intact.
- B2.55 navigation-friendly Zoom Lock remains: locked scale + locked vertical manual drag + horizontal navigation.
- Guardian Veil remains tray activation only and does not use Trap DEPLOY focus.
- AOE, Snare, trap ownership/visibility, Day/Night HUD, Battle Tray transparency, Continue Dula, and Legacy/tutorial routes are not intentionally redesigned.

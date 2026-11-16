# B2.64 — Davao Visual Consistency Recovery

Recovery milestone rebuilt from the clean B2.62.1 baseline. The rejected B2.63/B2.63.1 generated landscape presentation is not carried forward.

## Restored
- Davao Court 02 uses the same modular asset scale, painterly styling, density and placement architecture as Siquijor Court 01.
- Foothill Village uses small houses and village props.
- Tropical Rainforest and Mossy Highland Forest use independently placed broadleaf trees, shrubs and ferns.
- Volcanic Clearing uses sparse clearing vegetation plus the existing pointer-transparent Davao rock identity cues.
- Mountain Lake uses ripples and reeds without coral, reef, beach or ocean accents.
- Davao keeps its Mount Apo silhouette, cooler highland palette, zone labels, moss/mist cues and freshwater identity.

## Removed from runtime/package
- No `assets/biomes/davao/` generated landscape directory.
- No large full-scene Davao compositions.
- No clipped wallpaper strips or `davaoShoulder` renderer.

## Protected
- Siquijor Court 01 remains unchanged and remains the default/fallback Court.
- Davao Court 02 registry data, five-zone order and 30-hex geometry remain unchanged.
- No gameplay, affinity, camera, weather, Battle Tray, Being, Trap or balance behavior changed.

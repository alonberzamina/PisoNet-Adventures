# B2.78 — Extensible Multi-Affinity System

B2.78 prepares Court 04 and later expansion Courts with reusable multi-affinity
gameplay while preserving every existing match result.

## Affinity system

- Introduces core `AffinityType`, independent from visual biome and terrain.
- Preserves Village, Forest, Clearing, Coast, and Water.
- Adds Mountain, Cavern, and Enchanted.
- Court zones may expose multiple affinities while retaining a primary legacy
  affinity for compatibility.
- Beings may declare new affinities directly; existing `primaryBiome` and
  `affinityBiomes` data migrate automatically.
- Duday resolves healing and visible aura through the same affinity-set match.
- Court validation requires every multi-affinity zone to include its declared
  primary affinity.

No existing Being receives Mountain, Cavern, or Enchanted automatically.
Enchanted is a PisoNet Adventures project-canon condition, not a claim about a
real sacred location or living religious practice.

Siquijor, Davao, Biringan, all assets, timers, combat, and approved visuals
retain their existing behavior.

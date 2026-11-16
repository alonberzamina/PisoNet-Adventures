# B2.69 — Data-Driven Court Visual Architecture

Architecture milestone preparing PisoNet Adventures for the phased Philippine Court expansion without adding unfinished Court placeholders.

## Court data

- Extends the established `CourtDefinition` rather than replacing it.
- Separates each zone's visual biome from its combat affinity.
- Adds stable region, category, lore, visual-profile, audio, neutral environment-rule, Dula, Suroy, unlock, hidden-location, entry-requirement, story-node, and encounter metadata.
- Keeps Siquijor as the default and unknown-ID fallback.
- Marks Biringan as a hidden Suroy location with an explicit future invitation requirement while retaining development/Dula selection.

## Visual profiles

- Adds a reusable `CourtVisualRegistry` with Siquijor, Davao, and Biringan profiles.
- Replaces location-ID presentation branching with profile-family selection.
- Declares ambient effects as reusable typed data with zone attachment, position, scale, opacity, speed, randomized-interval, and reduced-motion metadata.
- Connects existing Siquijor fish, Davao geyser, and Biringan foreground animation selection to profile data.
- Adds reduced-motion fallbacks to all current Court-specific ambient animations; Flutter ticker lifecycle continues to pause inactive routes.

## Non-regression

- No new Courts or unapproved visual assets are added.
- Siquijor, Davao, and Biringan preserve their approved five-zone order, terrain, foreground anchors, visual treatment, and gameplay.
- Dula still receives the selected stable `courtId`; battle rules remain unchanged.


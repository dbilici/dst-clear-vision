# Changelog

## 1.0.0 - 2026-08-11

- Prepared the initial public release of Clear Vision.
- Added independent configuration for intrusive equipment screen effects.
- Preserved item models, gameplay behavior, vision benefits, radar pings, and
  the player's real sanity or lunacy state.
- Kept the mod fully client-only; servers and other players do not need it.
- Added release-ready English metadata, documentation, Workshop artwork, and a
  minimalist DST-style mod icon.
- Restricted diagnostics to the optional Debug Logging setting, disabled by
  default.

## 0.3.0 - Development build

- Correct Brightshade Helm handling by hiding DST's shared decorative goggle
  frame instead of forcing local night vision.
- Extend the goggle-frame option to Desert Goggles, Moonstorm Goggles, and
  Pumpkin Hat while preserving their vision benefits.
- Add optional overlay suppression for Nutrient Goggles, Scrap Monocle, and
  Rose-Colored Glasses.
- Hide only the Inspectacles frame while preserving directional radar pings.
- Rename the mod to `Clear Vision` and add a new Workshop preview image.

## 0.2.0 - Development build

- Move every user-facing option to DST's standard Mods configuration menu.
- Remove the F6 settings screen, hotkey, and custom preference storage.
- Reclassify the Brightshade visual as world darkness rather than HUD vignette
  and apply a local visual-lighting override while the helm is equipped.
- Add Mole Hat colour-filter suppression while preserving night-vision
  brightness and gameplay.
- Keep all Brightshade helmet glow and particle FX vanilla.

## 0.1.5 - Development build

- Limit the Brightshade Helm option to the screen-edge vignette; all helmet
  glow and particle FX remain vanilla.
- Add Nightmare Amulet (`purpleamulet`) forced-insanity visual suppression.
- Migrate existing three-option preferences without resetting user choices.
- Expand the in-game panel to fit the new equipment option.

## 0.1.4 - Development build

- Keep the Brightshade full-helm follow entities visible so the helmet and
  character head are rendered correctly.

## 0.1.3 - Development build

- Neutralize sanity values only when DST's colour-cube visual component reads
  them, while leaving the replicated gameplay state and sanity HUD untouched.
- Hide the Brightshade Helm's local glow symbols without changing protection,
  light immunity, or server behavior.

## 0.1.2 - Development build

- Hook DST's actual PostProcessor method table so vanilla colour-cube updates
  cannot restore suppressed headgear effects on the following frame.
- Detect supported headgear across all replicated equipment slots for better
  compatibility with inventory and equipment UI mods.
- Add a single equipment-state diagnostic line whenever equipped items change.

## 0.1.1 - Development build

- Fixed suppressed effects briefly disappearing and then returning after a
  supported item was equipped.
- Added a final per-frame visual pass after the vanilla colour-cube update.

## 0.1.0

- Added a client-only presentation layer for three headgear screen effects.
- Added Bone Helm insanity screen-effect suppression.
- Added Enlightened Crown lunacy screen-effect suppression.
- Added Brightshade Helm edge-vignette suppression.
- Added an F6 in-game settings panel with local persistent preferences.

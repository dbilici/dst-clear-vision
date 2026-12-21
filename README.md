# Clear Vision

Clear Vision is a client-only Don't Starve Together mod for hiding intrusive
screen effects caused by selected equipment without hiding the equipped item
or changing its gameplay behavior.

![Clear Vision](workshop_preview.png)

## Supported effects

- Bone Helm: suppresses the forced insanity vignette, colour filter, and
  distortion while equipped.
- Enlightened Crown: suppresses its lunacy colour and overlay post-processing
  while equipped, without depending on a transient replicated charge tag.
- Nightmare Amulet: suppresses the forced insanity vignette, colour filter,
  and distortion while equipped.
- Mole Hat: removes its colour-cube filter while preserving night-vision
  brightness.
- Goggle screen frame: removes the decorative full-screen frame used by
  Brightshade Helm, Desert Goggles, Moonstorm Goggles, and Pumpkin Hat while
  preserving their storm and miasma vision benefits.
- Nutrient Goggles: hides the full-screen tint while keeping plant information.
- Scrap Monocle: hides the animated frame while keeping its camera and vision
  benefits.
- Rose-Colored Glasses: hides the screen frame while keeping revealed world
  information.
- Inspectacles: hides only the frame; directional radar pings remain visible.

Equipment models, durability, protection, combat effects, sanity state, and
creature interactions remain vanilla. The mod does not need to be installed on
the server or by other players.

All preferences are available in the standard Mods configuration menu and
apply only to the current client. There is no in-game settings screen or
hotkey.

## Implementation notes

`v1.0.0` presents neutral sanity values only to
DST's colour-cube visual component, leaving the real replicated sanity state
and gameplay behavior intact. Equipped items are detected across all replicated
equipment slots for compatibility with inventory UI mods. Decorative HUD
frames are hidden at the widget layer without disabling the vision events that
drive item functionality.

Optional debug logging is disabled by default and writes equipment and visual
state changes to the client log only when explicitly enabled.

## License

[MIT](LICENSE)

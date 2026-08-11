# Development notes

## Safety boundary

This mod must remain presentation-only. Do not remove or modify the server-side
`SetInducedInsanity`, `SetInducedLunacy`, equipment, combat, light, grue, or
creature-spawning behavior of the supported items.

## Manual test matrix

For each supported item:

1. Set its Mods configuration option to `Hidden` and enter a world.
2. Confirm the character model and item visuals remain visible.
3. Confirm the targeted screen effect is absent.
4. Leave the world, set the option to `Vanilla`, and confirm the effect returns.
5. Unequip and confirm normal sanity/lunacy/world rendering resumes.
6. Repeat after death/respawn, cave travel, reconnect, and skin changes.

Also verify that Bone Helm shadow-creature behavior and Enlightened Crown
abilities remain unchanged. Test the Crown both below full charge and with the
`lunarseedmaxed` state active; the local screen filter should stay stable in
both states. Verify that the Nightmare Amulet still consumes fuel and keeps its
server-side induced-insanity gameplay behavior. For Brightshade Helm, Desert
Goggles, Moonstorm Goggles, and Pumpkin Hat, confirm that the decorative goggle
frame is hidden while storm and miasma visibility still works. For Mole Hat,
confirm that night vision still works and only its colour filter is removed.
Verify Nutrient Goggles plant information, Scrap Monocle vision and camera
range, Rose-Colored Glasses world reveals, and Inspectacles radar pings with
their decorative frames hidden.

Run the regression test from the repository root:

```sh
lua tests/modmain_smoke.lua
```

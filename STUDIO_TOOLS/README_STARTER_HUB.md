# Starter Hub — Roblox Studio Build

This milestone creates the first editable environment for the Original Galactic MMO. It is deliberately a one-time Studio builder, not a runtime server script.

## Important separation
- Open only the **Original Galactic MMO – Development** place.
- Do not run this in the separate Star Wars project.
- The builder creates `Workspace/OGMM_StarterHub`.
- It replaces only a previous `OGMM_StarterHub` folder that carries the `OGMM_Generated=true` attribute. It will stop rather than delete an unmarked object with that name.
- Save a backup copy of the development place before running.

## Run it in Studio
1. Pull branch `feature/starter-hub-world-build` in GitHub Desktop.
2. Open `STUDIO_TOOLS/BuildStarterHub.command.lua` in a text editor.
3. In Roblox Studio, open the separate Original Galactic MMO development place.
4. Enable the Command Bar from the View tab.
5. Copy the entire Lua file and paste it into the Command Bar.
6. Press Enter once and wait for the Output message: `[OGMM] Starter hub generated.`
7. Inspect `Workspace > OGMM_StarterHub`, then save the place.

## Included blockout
- Central arrival plaza and spawn point.
- Five original service buildings: operations, trade/fabrication, flight services, habitation, exploration.
- Flight apron with two starter craft pads.
- Contract-network terminal kiosk with an interaction prompt (visual placeholder; mission logic is a later milestone).
- Quartermaster, flight coordinator, and exploration guide stations (visual placeholders; NPC dialogue logic is a later milestone).
- Navigation walkways, perimeter beacons, and a basic atmosphere/lighting pass.

## Not yet implemented
This is a first greybox/world blockout. It does not yet include functional missions, dialogue, player ships, interiors, live NPC rigs, streaming/teleport systems, or final Blender assets. Those will be built as separate, testable milestones after the hub layout is reviewed.

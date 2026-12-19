# TASK-004 — Character Creator Interface

**Status:** Prototype implemented; requires Roblox Studio validation  
**Branch:** `feature/player-persistence-prototype`

## Delivered

- Runtime-built character creation ScreenGui in `GAME_CODE/Client/CharacterCreator.client.lua`.
- Server RemoteFunction handler in `GAME_CODE/Server/Services/CharacterCreatorService.lua`.
- Server-provided faction and career catalogs.
- Server-side name validation and Roblox TextService filtering.
- Server-side validation of faction, career, and appearance preset IDs.
- One-time character creation operation that updates identity, faction, career, and appearance fields together after validation.
- Immediate save attempt after creation.
- Profile schema version 3 with migration from version 2 and persisted body-style/color-preset selections.
- Rojo mapping for `StarterPlayer/StarterPlayerScripts`.

## Current UI choices

- Character name: 3–20 characters, basic letters/numbers/spaces/apostrophes/hyphens validation before TextService filtering.
- Factions: Asterion Compact, Nacre Freeholds, Vanguard Synod.
- Careers: Explorer, Pilot, Engineer, Trader, Security Specialist.
- Body frame presets: Standard, Slim, Broad.
- Color presets: Azure, Crimson, Amber, Jade, Violet, Monochrome.

## Important limitations

- Appearance choices are saved but are not yet applied to the live avatar rig.
- No 3D character preview, outfit/armor editor, face/hair selection, or body-part customization exists yet.
- Name filtering requires a functioning Roblox TextService environment. A filtering failure blocks creation.
- The UI and server flow have not been executed in Roblox Studio.
- The underlying DataStore prototype still lacks session locking and production-grade conflict protection.

## Acceptance tests

Follow `TESTING/PLAYER_PERSISTENCE_TEST_PLAN.md`. Do not merge or release until the UI, filtering, persistence, duplicate-submission, and migration cases pass.

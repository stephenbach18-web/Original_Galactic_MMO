# Roblox Studio integration — development only

This repository currently contains source files and architecture documents. It does not automatically write into a running Roblox Studio session.

## Recommended sync workflow

Use Rojo to sync this repository into the separate **Original Galactic MMO – Development** experience.

1. Install the Rojo command-line tool and the Rojo Studio plugin using their official instructions.
2. Clone this repository and check out `feature/player-persistence-prototype`.
3. From the repository root, run `rojo serve default.project.json`.
4. In Roblox Studio, open only **Original Galactic MMO – Development**.
5. Use the Rojo plugin to connect to the local Rojo server.
6. Inspect the mapped instances before accepting sync. The mapping creates:
   - `ReplicatedStorage/Shared`
   - `ServerScriptService/Services`
   - `ServerScriptService/Bootstrap`
   - `StarterPlayer/StarterPlayerScripts/CharacterCreator`
7. Confirm the mapped folders and scripts appear in the expected locations. Do not sync this project into the Star Wars experience.

## Important safety notes

- The player data service uses the development-only DataStore name `OGMM_PlayerProfiles_DEV_v1`.
- Keep Studio API access enabled only for this isolated development experience.
- Do not test against a production experience or real player data.
- The persistence code is a prototype, not production-ready MMO storage. The character creator currently saves a selected body-style and color preset; applying those presets to the live avatar rig is a separate implementation step. Session locking, reconciliation/conflict handling, bounded data validation, and automated tests remain required before production.
- Do not publish or merge this branch to the production/default branch as a release.

## Current source mapping

- `GAME_CODE/Shared/ProfileSchema.lua` → `ReplicatedStorage/Shared/ProfileSchema`
- `GAME_CODE/Shared/FactionCatalog.lua` → `ReplicatedStorage/Shared/FactionCatalog`
- `GAME_CODE/Shared/CareerCatalog.lua` → `ReplicatedStorage/Shared/CareerCatalog`
- `GAME_CODE/Server/Services/PlayerDataService.lua` → `ServerScriptService/Services/PlayerDataService`
- `GAME_CODE/Server/Services/CharacterProgressionService.lua` → `ServerScriptService/Services/CharacterProgressionService`
- `GAME_CODE/Server/Services/CharacterCreatorService.lua` → `ServerScriptService/Services/CharacterCreatorService`
- `GAME_CODE/Server/Bootstrap.server.lua` → `ServerScriptService/Bootstrap`
- `GAME_CODE/Client/CharacterCreator.client.lua` → `StarterPlayer/StarterPlayerScripts/CharacterCreator`

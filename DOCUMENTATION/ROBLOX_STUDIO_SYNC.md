# Roblox Studio integration — development only

This repository contains the source files and architecture documents for the separate **Original Galactic MMO – Development** experience. It does not automatically write into a running Roblox Studio session.

## Recommended sync workflow

1. Install Rojo CLI and the Rojo Studio plugin using their official instructions.
2. Clone the repository and check out `feature/task-006-persistence-hardening`.
3. From the repository root, run `rojo serve default.project.json`.
4. In Roblox Studio, open only **Original Galactic MMO – Development**.
5. Connect the Rojo plugin to the local Rojo server.
6. Inspect the mapped instances before accepting sync.
7. Confirm all mapped folders and scripts appear in the expected locations. Never sync this project into the separate Star Wars experience.

## Current source mapping

- `GAME_CODE/Shared` → `ReplicatedStorage/Shared`
- `GAME_CODE/Server/Services` → `ServerScriptService/Services`
- `GAME_CODE/Server/Bootstrap.server.lua` → `ServerScriptService/Bootstrap`
- `GAME_CODE/Server/StudioTests` → `ServerStorage/StudioTests`
- `GAME_CODE/Client` → `StarterPlayer/StarterPlayerScripts`

## Persistence safeguards and test instructions

- The current development DataStore is `OGMM_PlayerProfiles_DEV_v1`.
- The persistence service now uses per-player session leases, ownership-checked saves, bounded deep snapshots, bounded retries, and coordinated release.
- The profile format is wrapped in an envelope while still accepting the original unwrapped profile format for migration.
- Keep Studio API access enabled only for this isolated development experience.
- Use disposable test accounts and data. Never test against production or valuable player data.
- The manual persistence test runner is mapped to `ServerStorage/StudioTests`. Move a copy into `ServerScriptService` only in a private development test session, inspect Output, then remove the temporary copy.
- Cross-server lease contention, shutdown races, and DataStore failure recovery still require live Studio testing. No such tests have been executed by ChatGPT.
- Do not treat this implementation as production-ready until the test plan and independent review are complete.

## Important project separation

The new original-universe MMO is separate from the existing Star Wars project. Do not copy, sync, or publish these files into the Star Wars experience. Do not merge this development branch into `main` as a release without explicit review and approval.

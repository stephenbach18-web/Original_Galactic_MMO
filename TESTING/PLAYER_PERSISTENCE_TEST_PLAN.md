# Player Persistence — Development Test Plan

**Status:** Manual test plan; not yet executed  
**Target:** Original Galactic MMO – Development only  
**Branch:** feature/player-persistence-prototype

## Before testing

- Confirm the open Roblox Studio place is the separate Original Galactic MMO – Development experience.
- Confirm the Place ID is the owner-provided development Place ID, not the separate Star Wars project.
- Confirm the experience is published and Studio Access to API Services is enabled only for this isolated development experience.
- Sync the feature branch with Rojo and inspect the resulting instances before pressing Play.
- Use a test account. Never use production player data.
- Keep Output visible.

## Current expected mapping

- `GAME_CODE/Shared/ProfileSchema.lua` → `ReplicatedStorage/Shared/ProfileSchema`
- `GAME_CODE/Server/Services/PlayerDataService.lua` → `ServerScriptService/Services/PlayerDataService`
- `GAME_CODE/Server/Bootstrap.server.lua` → `ServerScriptService/Bootstrap`

## Manual smoke tests

1. **Module mapping:** Verify all three instances exist at the paths above. Confirm there is only one PlayerDataService ModuleScript.
2. **First join:** Start a private Studio test session. Confirm Output reports a successful profile load and no require/path errors.
3. **Clean leave:** Stop the test session and inspect Output for save errors.
4. **Rejoin:** Re-run with the same test account. Confirm the service loads without errors. The current prototype has no gameplay progression mutation, so this only tests basic persistence plumbing.
5. **DataStore unavailable:** Temporarily test in an environment where API access is unavailable. Expected behavior is a safe kick after load retries; it must not create a default profile after a failed read.
6. **Shutdown:** Stop a session with a player present. Inspect Output for final-save errors and confirm shutdown completes.

## Known limitations — do not treat as production ready

- No cross-server session lock or lease. Two simultaneous servers could load and overwrite the same player's data.
- Save snapshots are shallow copies; nested tables are not isolated from mutation during a save.
- The in-memory profile is currently only a prototype and has no gameplay-facing mutation API.
- Validation checks basic shape and numeric finiteness but does not yet enforce strict bounds, array sizes, item identifiers, or payload-size limits.
- PlayerRemoving and BindToClose may overlap; shutdown/save orchestration needs hardening.
- No automated tests or executed Studio test results are included.

## Release gate

Do not use this service for a public release until session locking, deep-copy snapshots, bounded schema validation, save/release coordination, failure recovery, automated tests, and independent code review are complete.


## Character, faction, and career foundation checks

- Confirm `ReplicatedStorage/Shared/FactionCatalog` and `CareerCatalog` load without errors.
- Confirm `ServerScriptService/Services/CharacterProgressionService` is present and required by Bootstrap.
- Verify a new profile has no selected faction or career and begins at level 1 with zero XP.
- In a server-only test harness, select each valid faction once; confirm a second selection is rejected.
- Try an unknown faction ID; confirm it is rejected without changing the profile.
- Select one valid career; confirm a second career selection is rejected.
- Grant a valid server-issued XP amount and confirm level thresholds are applied.
- Try zero, negative, fractional, non-number, and over-limit XP grants; confirm all are rejected.
- Test a version 1 profile migration and confirm its existing character name, level, currency, and faction data are retained while version 2 fields are added.

**Important:** These checks are test instructions, not executed test results. No client RemoteEvents or character-creation UI have been added yet.


## Character creator UI checks

- Confirm the client LocalScript appears under `StarterPlayer/StarterPlayerScripts`.
- Start a private test session and verify the creator waits for the server-created `ReplicatedStorage/Remotes/CharacterCreatorRequest` RemoteFunction.
- Confirm the faction and career choices populate from server catalogs.
- Try an invalid name, missing faction, unknown career, and invalid appearance key; verify the server rejects each.
- Submit a valid name and choices. Confirm server-side TextService filtering runs and the profile is saved.
- Rejoin and verify the selected name, faction, career, and appearance preset load into the profile.
- Try invoking Create a second time; confirm the server rejects duplicate character creation.
- Verify the UI does not allow a client to grant XP, edit currency, or submit an arbitrary profile table.

**Appearance limitation:** The body-style and color-preset choices are persisted as profile data. They are not yet applied to the Roblox character's live Humanoid/avatar appearance.

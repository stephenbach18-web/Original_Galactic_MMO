# Player Persistence — Development Test Plan

**Status:** Test instructions only; no Roblox Studio or live DataStore tests have been executed by ChatGPT.  
**Target:** Original Galactic MMO – Development only  
**Implementation branch:** `feature/task-006-persistence-hardening`

## Before testing

- Confirm the open Studio place is the separate Original Galactic MMO – Development experience.
- Confirm the Place ID belongs to that development experience, not the separate Star Wars project.
- Publish only to the isolated development experience and enable Studio Access to API Services there.
- Use disposable test accounts and development data only.
- Keep Output visible. Never test against production player data.

## Rojo mapping

- `GAME_CODE/Shared` → `ReplicatedStorage/Shared`
- `GAME_CODE/Server/Services` → `ServerScriptService/Services`
- `GAME_CODE/Server/Bootstrap.server.lua` → `ServerScriptService/Bootstrap`
- `GAME_CODE/Server/StudioTests` → `ServerStorage/StudioTests`
- `GAME_CODE/Client` → `StarterPlayer/StarterPlayerScripts`

## Manual safety test runner

1. Sync this branch with Rojo.
2. Confirm `ServerStorage/StudioTests/PersistenceSafetyTests` exists.
3. In a private development test session, move a copy of that Script into `ServerScriptService` to execute it.
4. Review Output for `[OGMM TEST PASS]`, `[OGMM TEST FAIL]`, and the final summary.
5. Remove the temporary test Script from `ServerScriptService`; keep the source copy in ServerStorage.

The runner checks:
- Session lease acquisition eligibility, expiry, token ownership, and renewal.
- Default profile schema validity.
- Deep snapshot isolation and JSON encoding.
- Rejection of cyclic tables, Instances, and NaN values.
- Rejection of unknown faction/career identifiers.
- Rejection of oversized inventory collections.
- Rejection of future schema versions.

These are local module tests only. They do not prove DataStore lease behavior.

## Persistence smoke tests

1. **First join:** Confirm Output reports `profile_loaded` and a lease was acquired.
2. **Save:** Create a character and confirm `profile_saved` appears after save.
3. **Leave:** Confirm `profile_released` appears only after final save and lease clearing.
4. **Rejoin:** Confirm the saved character data loads.
5. **Failed read:** In an isolated test environment, temporarily disable API access. Confirm the player is kicked after bounded retries and no default profile is written.
6. **Corrupt/future profile:** Seed a disposable test key with invalid data. Confirm load fails closed and existing stored data is not replaced.
7. **Lease contention:** With a disposable test key, seed an unexpired lease owned by a different token. Confirm acquisition is rejected and the record remains unchanged.
8. **Expired lease:** Seed an expired lease. Confirm a new session can acquire it.
9. **Ownership loss:** Change the lease token in a disposable test key while a test server is active. Confirm subsequent save/renewal fails closed and the player is removed.
10. **Shutdown:** Stop a session with a player present. Confirm final save/release finishes within the shutdown budget.

Lease seeding and ownership-loss tests require a disposable test harness or controlled DataStore setup. Do not experiment with a real player's valuable profile key.

## Current implementation safeguards

- Uses a versioned envelope around the existing profile format, retaining backward compatibility with legacy unwrapped profiles.
- Acquires a per-user lease with a unique token, server/job identity, and expiry before exposing the profile.
- Renews leases periodically and checks ownership on every save.
- Cancels DataStore updates when ownership or validation checks fail.
- Uses bounded retry delays with jitter for DataStore exceptions.
- Deep-copies supported values and rejects cycles, metatables, unsupported types, excessive nesting, and oversized JSON payloads.
- Coalesces concurrent save requests into a follow-up pass.
- Coordinates in-flight saves with final release and makes concurrent release calls wait for the same result.
- On final-save failure, leaves the lease in place until expiry rather than unlocking potentially unsaved data.
- Validates faction/career IDs and bounds inventory, ship, and reputation collection sizes.

## Known limitations / release blockers

- No automated test runner or Roblox Studio test has been executed in this environment.
- Cross-server lease behavior still requires live DataStore contention and fault-injection testing in a disposable development experience.
- Profile mutation is currently performed by trusted server services through direct table references. Each mutation must call `PlayerDataService.MarkProfileDirty(player)`; the current character and XP operations do this. Future services must follow the same rule. A centralized mutation API remains a future improvement for stronger auditability.
- Roblox server clock skew and long DataStore outages require operational testing; leases are deliberately conservative.
- The character appearance live-avatar implementation from Task 005 has not yet been imported into this branch. Appearance presets currently remain profile/UI data only.
- The development DataStore name is not a production storage strategy.

## Release gate

Do not use this service for public release until Studio integration tests, cross-server contention tests, failure recovery tests, independent code review, and a controlled migration/recovery plan are complete.

# TASK-006 — Persistence Reliability and Session Safety

**Status:** First implementation committed; integration and independent review pending  
**Priority:** Critical — required before any public playtest using persistent accounts  
**Branch:** `feature/task-006-persistence-hardening`  
**Target:** Original Galactic MMO – Development only  
**Do not modify:** The separate Star Wars project, production experiences, or the `main` branch.

## Implemented in this branch

- Added `GAME_CODE/Server/Services/ProfileSnapshot.lua` for bounded deep-copy snapshots.
- Added `GAME_CODE/Server/Services/SessionLease.lua` for pure, testable lease ownership and expiry rules.
- Reworked `PlayerDataService.lua` to use a versioned storage envelope and backward-compatible loading of legacy unwrapped profiles.
- Added per-player lease acquisition, periodic renewal, token-checked saves, and final-save lease release.
- Added fail-closed behavior for lock contention, corrupt profiles, invalid migrations, and ownership mismatch.
- Added bounded retries with exponential delay and jitter.
- Added coordinated save/release state handling for overlapping save requests, PlayerRemoving, and BindToClose.
- Added profile revision/dirty tracking. Character creation and XP grants mark the profile dirty; changes during a save trigger a follow-up save.
- Added collection bounds and known faction/career checks to ProfileSchema.
- Added a manual Studio safety test runner under ServerStorage and updated the persistence test plan.

## Important implementation details

The envelope stores:
- `_ogmmEnvelopeVersion`
- `profile`
- `session.token`
- `session.serverJobId`
- `session.serverSessionId`
- `session.leaseExpiresAt`

A session must acquire a lease before its profile becomes available. Saves and lease renewals verify the token. A failed final save intentionally leaves the lease in place until expiry rather than unlocking data that may not have been persisted.

Legacy records written directly as profile tables are accepted and migrated on successful acquisition. The development DataStore remains `OGMM_PlayerProfiles_DEV_v1`.

## Validation still required

No Roblox Studio, live DataStore, cross-server contention, or shutdown test has been executed by ChatGPT. Run the manual instructions in `TESTING/PLAYER_PERSISTENCE_TEST_PLAN.md` using disposable development data.

Before public playtesting, independently review:
1. Two-server lock contention and expired-lease recovery.
2. DataStore throttling/outage behavior and clock skew.
3. PlayerRemoving/BindToClose overlap and final-save failure recovery.
4. Profile payload size and schema migration behavior.
5. Character creation save failure behavior.

## Known limitation

Server gameplay services still mutate the trusted in-memory profile table directly. Every mutation must call `PlayerDataService.MarkProfileDirty(player)`; the current character/faction/career and XP operations do this. Future services must follow the same rule or their changes may not be autosaved promptly. Snapshotting protects each DataStore write from nested-table aliasing, and revision tracking queues a follow-up save when a mutation occurs during a save.

Task 005 live avatar appearance work has not been imported into this branch. Do not assume the character appearance is currently applied to the live Roblox rig.

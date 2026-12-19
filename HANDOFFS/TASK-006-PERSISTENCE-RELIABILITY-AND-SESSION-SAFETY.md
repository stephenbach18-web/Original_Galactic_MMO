# TASK-006 — Persistence Reliability and Session Safety

**Status:** Ready for implementation after Task 005 is imported and reviewed  
**Priority:** Critical — required before any public playtest using persistent accounts  
**Target:** Original Galactic MMO – Development only  
**Do not modify:** The separate Star Wars project, production experiences, or the `main` branch.

## Context

The current `PlayerDataService` is a development prototype. Review of the current branch identified several risks that must be addressed before public testing:

1. There is no cross-server session lock or lease. Two servers can load the same profile and overwrite each other's changes.
2. Save snapshots use `table.clone`, which is shallow. Nested tables can still change while a save is in progress.
3. `PlayerRemoving` and `BindToClose` can overlap and race while releasing the same profile.
4. The service clears its save flag and active profile without a durable release state or coordinated retry path.
5. DataStore update callbacks must be idempotent and must not yield.
6. Validation needs bounded collection sizes, known identifiers where catalogs exist, and a serialized-size budget.
7. A failed load must never be interpreted as a new player or overwritten with defaults.

## Required implementation

### A. Session ownership

- Implement a server-side lease/session-lock mechanism using `UpdateAsync` on the same player key or a carefully designed companion lock key.
- Lock ownership must include a unique server-session token, server/job identity, and lease expiry.
- Acquire the lock before exposing the profile to gameplay.
- Renew the lease periodically with a bounded heartbeat.
- Every save must verify that the current session still owns the lease.
- A server that loses ownership must stop accepting profile mutations, stop saving, and safely remove/kick the player.
- Release the lease only after the final save succeeds, or preserve a recoverable state if the final save fails.
- Never steal a non-expired lease merely because another server cannot read it.
- Handle stale lease expiry conservatively and document clock assumptions.

### B. Save correctness

- Replace shallow snapshots with a safe recursive copy for supported profile data (plain tables, strings, booleans, finite numbers); reject cycles, unsupported values, excessive depth, and excessive node counts.
- Serialize saves per player. Coalesce repeated autosave requests rather than starting concurrent writes.
- Track a profile revision/dirty state so changes made during a save are not accidentally marked saved.
- Use `UpdateAsync` with an idempotent callback that verifies session ownership and writes a normalized snapshot.
- Use bounded exponential backoff with jitter for transient DataStore failures.
- Do not retry permanent validation/ownership errors as if they were transient.

### C. Load and release lifecycle

- Model lifecycle explicitly, e.g. `Loading → Active → Saving → Releasing → Released` and `Failed`.
- Prevent duplicate loads and duplicate releases for the same Player instance.
- Handle `PlayerRemoving` and `BindToClose` through one idempotent release function.
- On shutdown, stop accepting new profile mutations, request final saves/releases for all active players, and wait within Roblox's shutdown budget.
- If load fails, do not create defaults or allow gameplay to proceed.
- If save/release fails, emit actionable structured logs and preserve the safest available ownership behavior.

### D. Schema and payload validation

- Keep schema migrations deterministic and non-destructive.
- Enforce maximum lengths and counts for inventory, owned ships, reputation keys, and nested data.
- Enforce known faction/career/appearance identifiers using shared catalogs where possible.
- Reject NaN, infinities, negative balances/experience, invalid levels, unexpected key types, deep nesting, and oversized serialized profiles.
- Do not silently discard valuable unknown data during migration; explicitly version and document any normalization.
- Keep all profile writes server-authoritative.

### E. Observability and tests

Add automated offline tests where practical and a Roblox Studio test harness for:
- Two simulated sessions contending for one profile.
- Expired and non-expired leases.
- Lease renewal and ownership loss.
- Save while a mutation occurs.
- Concurrent autosave requests.
- PlayerRemoving racing BindToClose.
- DataStore transient failure followed by recovery.
- Permanent failure / ownership mismatch.
- Corrupt profile and unsupported future schema.
- Oversized/cyclic/unsupported profile values.
- No default profile creation after a failed read.
- Final save and lease release on clean leave and shutdown.

Tests must distinguish executed results from test instructions. Do not claim Studio tests passed unless they were actually run in Studio.

## Compatibility and integration rules

- Preserve existing public service APIs unless a migration is explicitly documented.
- Inspect the latest branch before editing. Task 005 appearance work may update Bootstrap, CharacterCreatorService, ProfileSchema, and client code; do not overwrite or revert those changes.
- Do not edit the same files concurrently with another agent. Use a dedicated branch and PR.
- Do not expose session tokens, raw DataStore payloads, or arbitrary profile mutation endpoints to clients.
- Keep development DataStore names separate from production names. Never change production data stores as part of this task.
- Do not add real-money or pay-to-win systems.

## Definition of done

- Session locking prevents simultaneous writers from owning one profile.
- Every save is ownership-checked and uses a deep immutable snapshot.
- Release is idempotent and safe under PlayerRemoving/BindToClose overlap.
- Profile validation has documented resource bounds.
- Offline tests pass in the supported test runtime, and Studio tests are clearly reported as pending or passed.
- Documentation describes lease behavior, failure modes, operational recovery, and remaining risks.
- Independent review finds no path where a failed load can overwrite an existing profile with defaults.

## Recommended implementation order

1. Define profile lifecycle and lease data contract.
2. Implement and test lease acquisition/renewal/ownership verification.
3. Implement deep-copy snapshotting and serialized saves.
4. Unify release and shutdown handling.
5. Tighten schema/payload validation.
6. Add fault-injection tests and update the test plan.
7. Request independent review before any public playtest.

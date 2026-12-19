# TASK-002 — Player Persistence Prototype Design

**Status:** Ready to assign after owner review  
**Recommended owner:** Claude Code  
**Reviewer:** Codex  
**Branch:** Create a new feature branch from the approved foundation branch

## Confirmed development target
- **Roblox experience:** Original Galactic MMO – Development
- **Owner-provided Place ID:** `10790517149`
- **Universe ID:** Not yet independently verified. Do not treat the Place ID as the Universe ID.
- **Environment:** Dedicated development/test experience; never use the separate Star Wars project or production player data.

The owner supplied the Place ID above. Before any DataStore implementation or Studio API testing, verify that this Place ID belongs to the intended development experience, resolve its Universe ID, and confirm the experience is published and Studio API access is configured for safe testing. If verification is unavailable, stop and ask the owner rather than guessing.

## Goal
Design and implement a minimal, safe player profile load/save prototype in the dedicated Roblox test experience. Do not connect it to a public production game.

## Read first
- MASTER_BLUEPRINT/TECHNICAL_FOUNDATION.md
- MASTER_BLUEPRINT/PLAYER_DATA_SCHEMA.md
- AI_INSTRUCTIONS/AI_TEAM_RULES.md

## Scope
- Inspect the existing Roblox place and repository structure before changing anything.
- Propose the smallest server-side profile service.
- Add schema versioning and validation.
- Handle load failure without overwriting existing data.
- Handle save retries, shutdown, and player disconnect.
- Provide a test harness or documented Studio test procedure.

## Out of scope
- Character creator UI.
- Faction gameplay.
- Currency trading or player-to-player transfers.
- Ship ownership and docking.
- Production deployment or live player data.

## Security requirements
- Client must never choose or overwrite its authoritative profile.
- Validate all data on the server.
- Never expose secrets or credentials.
- Do not silently reset profiles after an error.

## Acceptance tests
1. New test account receives a valid default profile.
2. Rejoining restores saved test progress.
3. Invalid or oversized values are rejected.
4. A simulated load failure does not overwrite prior data.
5. Repeated save requests do not corrupt the profile.
6. Disconnect and shutdown paths are documented and tested as far as Studio permits.

## Deliverables
- Focused code changes on a feature branch.
- Schema and API documentation.
- Test results and known limitations.
- A short handoff for Codex review.

## Stop conditions
Stop and ask the project owner if the task requires production place IDs, live DataStores, credentials, destructive changes, or editing files outside the approved scope.

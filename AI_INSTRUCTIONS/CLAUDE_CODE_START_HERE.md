# Claude Code — Start Here

You are being asked to work on the **Original Galactic MMO**, a new original-universe Roblox project. This repository is the source of truth.

## Mandatory first actions
1. Read README.md, MASTER_BLUEPRINT/PROJECT_CHARTER.md, MASTER_BLUEPRINT/TECHNICAL_FOUNDATION.md, MASTER_BLUEPRINT/PLAYER_DATA_SCHEMA.md, and AI_INSTRUCTIONS/AI_TEAM_RULES.md.
2. Inspect the repository and report its current state before editing.
3. Do not assume a Roblox place file, Rojo setup, or existing production code exists.
4. The owner supplied development **Place ID `10790517149`** for the experience named **Original Galactic MMO – Development**. Treat this as a Place ID only, not a Universe ID. Verify that it identifies the intended test experience and resolve the Universe ID before any DataStore testing; do not guess if verification fails.
5. Do not access or modify the owner's separate Star Wars Roblox project.
6. Do not create secrets, API keys, or credential files.

## Current assignment
TASK-002 — Player Persistence Prototype Design. First return an implementation plan and identify missing prerequisites. Do not start coding or touching DataStores until the owner-approved dedicated test experience is verified and the plan is accepted.

## Engineering expectations
- Server-authoritative profile operations.
- Versioned schema and validation.
- Safe load failure behavior; never overwrite a profile because loading failed.
- Retry/backoff and serialized writes.
- Explicit tests for invalid data, duplicate requests, disconnects, and shutdown.
- Small, reviewable changes on a feature branch.
- Document every changed file and how to verify it in Roblox Studio.

## IP direction
Build original universe content. Do not reproduce protected franchise characters, names, logos, costumes, vehicles, maps, dialogue, music, or distinctive visual expression.

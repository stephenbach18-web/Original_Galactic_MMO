# GitHub Copilot instructions — Original Galactic MMO

## Project identity and safety
- This repository is for the original-IP Roblox experience **Original Galactic MMO – Development**.
- This is not the user's separate Star Wars project. Do not introduce Star Wars names, characters, ships, factions, symbols, maps, dialogue, music, or copied assets/designs.
- Never connect, sync, publish, or deploy this repository to the separate Star Wars Roblox experience.
- Work only on the branch explicitly named in the task. Never push directly to `main`, production, or an unrelated branch.
- Use a dedicated feature branch and open a pull request. Do not merge your own pull request.
- Preserve unrelated user work. Inspect the current branch and working tree before editing.

## Roblox engineering rules
- Runtime: Roblox Luau. Follow Roblox server/client boundaries.
- Server owns all authoritative profile, progression, inventory, currency, faction, career, and ship state. Never trust client-provided values for rewards or profile writes.
- Validate every RemoteEvent/RemoteFunction input on the server; rate-limit requests and return safe, minimal errors.
- Do not expose DataStore keys, session tokens, raw profile payloads, or arbitrary mutation endpoints to clients.
- Use `UpdateAsync` callbacks that are deterministic, idempotent, and do not yield.
- Never replace a failed profile load with defaults or save defaults over an existing profile.
- Keep development DataStore names separate from production. Do not access or modify production stores.
- Preserve public service APIs unless a migration is explicitly documented and all call sites are updated.
- Avoid yielding inside critical state transitions and DataStore transform callbacks.
- Add structured, actionable logs without secrets or full player profile contents.

## Repository structure
- `GAME_CODE/Shared`: shared catalogs and pure shared modules.
- `GAME_CODE/Server/Services`: server-only services.
- `GAME_CODE/Server/Bootstrap.server.lua`: server composition/initialization.
- `GAME_CODE/Client`: client UI and presentation only.
- `TESTING`: offline and Roblox Studio test plans/harnesses.
- `HANDOFFS`: task requirements and agent handoffs.
- `default.project.json`: Rojo mapping. Do not change mappings casually.

## Change and testing rules
- Read the task handoff and all affected current files before coding.
- Make the smallest safe change set; do not rewrite unrelated systems.
- Add or update offline tests for deterministic logic and Studio test instructions for Roblox-only behavior.
- Run every available test command and report exact commands/results. Never claim a test passed if it was not run.
- If the runtime/tooling is unavailable, state that clearly and provide reproducible steps.
- Update relevant docs, test plans, and decision log when behavior or operational procedures change.
- Include migration notes and failure/recovery behavior for persistence changes.
- Before finishing, inspect the diff for accidental deletions, secrets, unrelated changes, and server/client boundary violations.

## Coordination
- ChatGPT is coordinating project architecture and task sequencing; Claude may implement separate tasks.
- Do not assume another agent's unmerged work is present. Inspect the branch.
- Do not edit files another agent is actively changing. If task ownership is unclear, stop and report the conflict.
- Do not add third-party dependencies without explaining why and documenting setup.
- Keep the game original, scalable, secure, and fair; no pay-to-win mechanics.

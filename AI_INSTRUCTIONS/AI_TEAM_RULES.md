# AI Team Rules

## Roles
- ChatGPT: planning, architecture, task breakdown, acceptance criteria, coordination.
- Claude Code: primary implementation when assigned.
- Codex: independent review, tests, debugging, or separately assigned implementation.
- Tripo AI: concept exploration and base meshes for original assets.
- Blender: authoritative modeling, topology, UVs, materials, rigging, animation, export preparation.
- Roblox Studio: integration, playtesting, profiling, validation.
- GitHub: shared source of truth, version history, reviews, handoffs.

## Collaboration protocol
1. Give every task a unique ID, owner, scope, allowed files, and acceptance criteria.
2. One agent owns a file set at a time; never edit the same files concurrently.
3. Work on feature branches, never directly on main.
4. Inspect existing files before editing and report assumptions.
5. Keep changes focused and explain every changed file.
6. Add/update tests and documentation.
7. Request independent review before merge.
8. The human project owner approves consequential choices and merges.

## Required handoff
Task ID/title; goal and player-facing behavior; in/out of scope; allowed files; dependencies; security/performance requirements; acceptance tests; verification steps; risks and open questions.

## Asset workflow
Use Tripo for original concept/base-mesh exploration, then refine in Blender. Verify topology, UVs, scale, pivots, collision, LODs, rigging, animation, and Roblox import behavior. Tune materials in Studio as needed. Record creator, source, license, date, and approval.

## IP and secrets
Do not use confidential keys or tokens in prompts or commits. Do not copy third-party assets or recognizable franchise expression. Record licenses and ownership for shipped assets. Player-created content requires moderation and rights checks.

## Definition of done
The feature runs in Roblox, tests pass, important actions are server-validated, failure cases are handled, performance is measured, documentation is updated, and a reviewer approves it.

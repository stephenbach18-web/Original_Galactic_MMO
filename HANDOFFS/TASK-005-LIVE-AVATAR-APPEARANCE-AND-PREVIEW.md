# TASK-005 — Live Avatar Appearance and Character Preview

**Status:** Ready for Claude Code implementation  
**Branch:** `feature/player-persistence-prototype`  
**Priority:** Next vertical-slice milestone

## Goal

Implement the saved character appearance choices on the player's actual Roblox avatar and add a safe, lightweight character preview to the existing creator. Work only in this original-universe development project.

## Mandatory first steps

1. Read the project charter, technical foundation, player data schema, AI team rules, current Claude start guide, Task 004 handoff, and current source files.
2. Inspect the current branch and report the exact files you intend to change before editing.
3. Preserve existing character creation, server validation, TextService filtering, profile schema, and persistence behavior unless a necessary bug fix is documented.
4. Do not access or modify the separate Star Wars Roblox project.
5. Do not test or write to DataStores unless the dedicated development experience and Universe ID have been verified and the owner has enabled the required Studio API setting.

## Implementation requirements

### A. Apply appearance to live avatars

- Add a focused server-side service, for example `CharacterAppearanceService.lua`.
- Apply saved appearance after `CharacterAdded` and when a character is created while the player is already spawned.
- Read the appearance from the server-owned loaded profile; never trust a client-supplied appearance payload for spawning.
- Implement the six existing color presets: AZURE, CRIMSON, AMBER, JADE, VIOLET, MONOCHROME.
- Implement STANDARD, SLIM, BROAD body-style presets with safe, bounded R15 HumanoidDescription scale values where supported.
- Preserve clothing, accessories, face, and other user avatar choices unless the project explicitly documents a deliberate replacement. Prefer targeted changes over replacing the entire HumanoidDescription.
- Handle missing Humanoid/character, respawns, R6 rigs, and API failures safely. For unsupported rig features, retain a safe default and warn rather than breaking character spawning.
- Ensure application is idempotent and does not stack changes on repeated respawns.
- Do not allow clients to request arbitrary body colors, scales, asset IDs, or HumanoidDescription values.

### B. Character preview

- Add a preview to the existing character creator only if it can be implemented reliably with a local `ViewportFrame` and a safe cloned rig.
- Do not require external asset IDs or unapproved third-party assets. If a preview rig asset is required but unavailable, implement a clear placeholder panel and document the exact owner action needed.
- Ensure preview clones are anchored, non-interactive, cleaned up, and do not leak connections or affect the live character.
- Update the preview when body style or color preset changes.

### C. Integration and documentation

- Wire the service into the existing server bootstrap and document service dependencies.
- Update `default.project.json` only if a new file requires mapping.
- Add focused test cases for initial spawn, respawn, each preset, invalid/missing appearance data, R6 fallback, and preview cleanup.
- Update the Studio sync instructions and Task 005 handoff with exact verification steps.
- Do not build the starter hub in this task; keep scope limited to appearance and preview.

## Security and quality gates

- Server is authoritative for saved appearance.
- Validate all preset IDs against the shared schema/catalog.
- No client profile writes and no client authority over avatar asset IDs.
- No destructive edits to existing systems or maps.
- Small, reviewable commits on this feature branch only.
- Run available static checks/tests and report exactly what was and was not run.
- Roblox Studio runtime validation remains required; do not claim it passed unless actually tested in Studio.

## Acceptance criteria

1. A newly created character receives its saved appearance on the next safe application point.
2. The appearance persists through respawn using the loaded profile.
3. All valid presets behave consistently and invalid values fall back safely.
4. Existing clothing/accessories are preserved.
5. Preview reflects current selections without altering the live avatar.
6. Existing character creation and server validation continue to work.
7. Documentation and test plan describe reproducible Studio checks.

## Required completion report

Return:
- Summary of behavior implemented.
- Files created/changed.
- Commit SHAs.
- Tests/checks run and results.
- Any Studio-only verification still needed.
- Any risks or deferred items.

Do not merge to the default branch.

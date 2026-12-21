# AI Agent Workflow

## Roles
- ChatGPT: project coordination, requirements, architecture proposals, task breakdown, and acceptance criteria.
- Claude Code: primary feature implementation in the local cloned repository.
- Codex: independent code review, debugging, tests, and secondary implementation when explicitly assigned.
- Tripo AI: concept exploration and base meshes for original assets.
- Blender: authoritative modeling, retopology, UVs, materials, rigging, animation, collision preparation, and export.
- Roblox Studio: integration, profiling, and gameplay testing.
- GitHub: shared source of truth, branches, issue tracking, review, and history.

## Rules for every agent
1. Read the repository README and relevant design documents before starting.
2. Never touch the user's separate existing Star Wars project.
3. Do not overwrite or reorganize unrelated files.
4. Work only on the assigned issue and named files.
5. Inspect the current branch and working tree before editing.
6. Use a dedicated feature branch; do not commit directly to main.
7. Do not edit the same files as another agent at the same time.
8. Add or update tests and documentation with each feature.
9. Report changed files, implementation details, tests run, risks, and follow-up work.
10. Never add secrets or credentials to source, prompts, logs, or commits.

## Handoff format
- Task ID and title
- Goal and non-goals
- Files allowed to change
- Dependencies and interfaces
- Acceptance criteria
- Test plan and results
- Risks and unresolved questions
- Commit SHA and pull request link, if applicable

## Branch and review policy
- main is the stable baseline.
- Use short-lived branches such as feature/player-profile or fix/data-retry.
- Open a pull request for each coherent change.
- A second reviewer checks security, correctness, performance, maintainability, and tests.
- Merge only after review and required tests. The project owner makes final approval decisions.

## Asset workflow
Create original concepts. Use Tripo only where its license and output terms fit the project. Refine and validate assets in Blender, then test imports and materials in Roblox Studio. Keep editable source files, textures, export settings, attribution, licenses, and provenance records.

## Security
Do not paste API keys into AI chats or commit them. Use local environment variables or an approved secret store. Validate client requests on the server. Apply least-privilege permissions to external tools and integrations.

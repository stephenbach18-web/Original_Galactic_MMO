# Roblox Place Architecture — Initial Proposal

**Status:** Proposed for review; not yet implemented.

## Initial experience topology
1. **Galaxy Hub** — entry, onboarding, character creation, social space, faction introduction.
2. **Starter World** — first explorable zone, NPCs, tutorial missions, basic gathering and encounters.
3. **Space Test Arena** — isolated flight and docking test environment.
4. **Development Test Place** — controlled testing of persistence, remotes, exploit resistance, and performance.

Do not build all places at once. Start with the Galaxy Hub and a test place. Add other places only when the first vertical slice requires them.

## Travel contract
Travel requests must be initiated by the client but validated by the server. The server verifies player state, destination eligibility, party/mission rules, and any required permissions. Transfer only the minimum necessary, non-authoritative context. On arrival, reload authoritative profile and entitlement data from trusted server-side storage.

## Environment separation
Use separate development and production experiences where practical. Test DataStores and test assets must not overwrite live player data. Document place IDs only after the owner creates and confirms the places.

## Open decisions
- Final experience title and universe terminology.
- Whether the starter hub and starter world are separate places or one place for the first prototype.
- Target devices and minimum performance budget.
- Initial player cap per place, to be measured rather than guessed.

# Player Data Schema — Draft v0

**Status:** Design draft only. Do not deploy or write live player data until reviewed and tested.

## Design rules
- Store only data needed to restore player progression.
- Include a schema version and migration strategy.
- Never accept client-supplied profile data as authoritative.
- Use server-side validation and safe defaults.
- Keep temporary combat, physics, and session state out of persistent profiles.
- Avoid storing sensitive personal information.

## Proposed profile shape
```lua
{
    schemaVersion = 0,
    createdAt = 0,
    updatedAt = 0,

    identity = {
        displayName = "",
        selectedFactionId = nil,
        characterAppearance = {}
    },

    progression = {
        level = 1,
        experience = 0,
        careerId = nil,
        reputationByFaction = {}
    },

    inventory = {
        items = {},
        currency = 0
    },

    ownedAssets = {
        vehicles = {},
        ships = {},
        personalSpaces = {}
    },

    settings = {
        accessibility = {},
        controls = {}
    }
}
```

This is a conceptual schema, not production-ready code. Validate field types, maximum collection sizes, allowed IDs, numeric ranges, and migration behavior before implementation.

## Required persistence behavior
- Load profile before enabling gameplay that can modify it.
- Handle load failure safely; do not create a blank profile over existing data.
- Serialize writes and avoid concurrent conflicting saves.
- Use retry/backoff for transient failures.
- Save on meaningful changes and orderly shutdown, not every frame.
- Protect valuable transactions against duplicate requests.
- Test server crash, disconnect, throttling, and migration scenarios.

## Not included yet
No real-money purchase receipts, trading escrow, organization treasury, player-to-player asset transfer, or marketplace data should be added in this first prototype.

# Technical Foundation

## Principles
- Server-authoritative gameplay: clients request; servers validate and commit.
- Separate persistent records from temporary physics and character state.
- Use modular services with explicit interfaces.
- Version persistent schemas and provide safe migrations.
- Design for retries, disconnects, shutdowns, and partial failures.
- Keep secrets and credentials out of source control, prompts, and logs.

## Roblox topology
Use a hub plus separate places or reserved instances for planetary zones, space encounters, capital-ship interiors, and special missions. Define travel contracts and transfer payloads. Revalidate identity and permissions after every transfer.

## Proposed service boundaries
PlayerIdentity, ProfilePersistence, CharacterCustomization, Inventory, CurrencyEconomy, ProgressionReputation, Faction, Organization, Mission, VehicleOwnership, ShipFlight, Docking, TravelInstance, Combat, ModerationAudit, Telemetry. Implement only what the current milestone needs.

## Persistence and security
Use versioned profiles, retries, throttling, idempotency for valuable transactions, and safe shutdown. Never trust client-provided balances, inventory, rank, ownership, damage, or permissions. Validate all remote inputs, rate-limit requests, and check distance, state, ownership, and permissions server-side.

## Performance
Set budgets for active NPCs, physics assemblies, network traffic, memory, and streaming. Use simplified distant representations and bounded event simulation. Activate detailed ship compartments only when needed.

## Quality gates
Test normal use, invalid requests, exploit attempts, disconnects, shutdown, and recovery before merge.

# Server Code

Place authoritative server services here. Validate all client requests, apply rate limits, protect valuable transactions, and log high-impact actions.

## Persistence services

- `Services/PlayerDataService.lua` owns profile loading, per-player session leases, ownership-checked saves, autosaves, and final release.
- `Services/ProfileSnapshot.lua` creates bounded deep snapshots for DataStore writes.
- `Services/SessionLease.lua` contains pure lease ownership/expiry rules used by the service and manual tests.
- `StudioTests` contains manual test scripts mapped into `ServerStorage`; they do not run automatically.

Keep DataStore names development-specific until an independently reviewed production storage design exists. Never expose session tokens or raw profile writes to clients.

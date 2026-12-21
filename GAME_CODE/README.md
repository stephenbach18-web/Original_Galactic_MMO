# Game Code

This folder will hold Roblox Luau source organized by responsibility.

## Planned layout
- Shared/: shared types, constants, configuration schemas, and utilities safe for client/server use.
- Client/: UI, input, camera, local presentation, and client controllers.
- Server/: authoritative gameplay services, persistence, economy, permissions, missions, and validation.

## Architecture rules
- The server is authoritative for currency, inventory, ownership, rewards, progression, permissions, mission completion, and combat outcomes.
- Clients may request actions but must never validate their own rewards or permissions.
- Keep modules small and interfaces documented.
- Avoid circular dependencies and global mutable state.
- Add tests for important pure logic and integration boundaries.
- Never store secrets in source code.

No production game systems are implemented here yet. Establish the architecture and test harness before adding features.

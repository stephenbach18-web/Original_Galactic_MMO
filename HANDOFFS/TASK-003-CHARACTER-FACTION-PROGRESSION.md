# TASK-003 — Character Identity, Faction, and Career Foundation

**Status:** Prototype implemented; requires Studio tests and code review  
**Branch:** `feature/player-persistence-prototype`

## Delivered

- Profile schema version 2 with migration from version 1.
- Three original starter faction definitions: Asterion Compact, Nacre Freeholds, and Vanguard Synod.
- Five initial career definitions: Explorer, Pilot, Engineer, Trader, and Security Specialist.
- Server-only CharacterProgressionService methods for character naming, one-time faction selection, one-time career selection, and bounded XP grants.
- Bootstrap requires the new service.
- Sync documentation and manual test plan updated.

## Authority and safety

- These methods are server-side ModuleScript APIs. No client RemoteEvents are exposed.
- Gameplay systems must call the service only after the player's profile has loaded.
- Do not let clients supply XP rewards, faction authority, rank changes, or profile tables.
- Character-name syntax validation is not a substitute for Roblox TextService filtering. Filter names before displaying user-generated text to other players.
- Faction and career names are initial placeholders for owner review and can be renamed before public launch.

## Review items

1. Test version 1 → version 2 migration with representative stored test profiles.
2. Add automated tests for name validation, faction/career selection, and XP thresholds.
3. Review character-name filtering and moderation flow before building public UI.
4. Add a controlled server-to-client read-only profile view when UI is implemented.
5. Add faction switching only as a deliberate future game mechanic with cooldowns, consequences, and audit history.

## Not done

- No character creator UI, appearance persistence, faction story missions, faction rank ladder, or client remotes.
- No Studio test execution has been performed.
- Player persistence remains a prototype without session locking and production conflict protection.

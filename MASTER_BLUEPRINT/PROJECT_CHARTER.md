# Original Galactic MMO — Project Charter

## Project status
Pre-production foundation for a new, original-universe Roblox open-world sci-fi MMORPG. This repository is separate from any existing Star Wars project.

## Vision
Build a persistent-feeling, social sci-fi galaxy where players explore worlds, choose careers and factions, customize characters and ships, form organizations, trade, undertake missions, and participate in large-scale conflicts.

## Originality requirement
Use broad genre inspiration only. Do not copy protected characters, faction names, logos, dialogue, music, maps, distinctive costumes, vehicle silhouettes, or proprietary assets from existing franchises or games. Create original names, visual language, lore, symbols, models, sounds, and storylines. Fan-made labels do not automatically make copied material copyright-free.

## Core pillars
1. Exploration across connected worlds and space regions.
2. Meaningful careers, progression, reputation, and faction identity.
3. Player-owned and organization-operated vehicles and ships.
4. Cooperative missions, social groups, and large-scale objectives.
5. Player-driven crafting, trading, logistics, and economy.
6. Character, armor, equipment, and ship customization.
7. A living galaxy driven by bounded, server-managed events.
8. Fair monetization focused on cosmetics and non-pay-to-win value.

## Technical reality
Roblox experiences must be divided into places, servers, and coordinated instances. Do not design around one unlimited server or continuous simulation of every NPC and ship in the galaxy. Persist durable player and organization data separately from transient physics and active-session state. Validate purchases, permissions, rewards, ownership, transfers, and combat outcomes on the server.

## Development principles
- Build a small, polished vertical slice before expanding.
- Keep systems modular, documented, testable, and measurable.
- Use feature branches and pull requests; protect the main branch.
- Never commit API keys, passwords, tokens, or private credentials.
- Preserve source files and provenance for art, audio, code, and AI-assisted assets.
- Require human review and playtesting before release.

## First playable target
A starter hub, one nearby explorable zone, character setup, faction selection, one career, a short mission chain, NPC interaction, a starter vehicle, and reliable save/load behavior.

## Decisions still open
Final game title, original universe lore, faction names, starter planet/system, art direction, first career, and exact place topology require approval before implementation expands.

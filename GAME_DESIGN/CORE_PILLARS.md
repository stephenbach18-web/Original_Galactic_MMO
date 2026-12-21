# Core Gameplay Pillars

## Player fantasy
Players become explorers, pilots, builders, traders, specialists, or leaders in an original science-fiction galaxy. Multiple playstyles should be viable without forcing every player into combat.

## Character and identity
- Modular appearance customization with faction-distinct silhouettes, materials, colors, insignias, and equipment.
- Saveable outfits and loadouts.
- Progression through skills, reputation, missions, crafting, and achievements.
- Server-validated unlocks and equipment restrictions.
- Moderation and rights checks for player-submitted designs.

## Careers
Initial categories:
- Defense: infantry, officer, pilot, reconnaissance, fleet operations, logistics.
- Exploration: surveyor, cartographer, researcher, archaeologist, deep-space explorer.
- Industry: miner, engineer, shipwright, technician, fabricator, salvager.
- Independent: courier, trader, contractor, investigator, transport operator.
- Support: medic, rescue specialist, mechanic, instructor, communications.

Start with one fully playable career in the first vertical slice. Expand only after its loop is fun and balanced.

## Ships and vehicles
Start with one starter vehicle/ship and one tested travel loop. Later add ship classes, ownership, naming, customization, crew roles, interiors, maintenance, cargo, and upgrades. Functional modules need meaningful tradeoffs and server-side validation. Large vessels may be organization assets in dedicated encounter instances.

## Ship docking
Planned modes include station docking, hangar docking, airlock docking, and compatible external hard-docking. A server-authoritative state machine validates requests, permissions, compatibility, alignment, latch, transfer, and undocking. Plan for disconnects, collision prevention, ownership checks, and instance boundaries. Prototype with two compatible ships in a test arena before adding boarding or fleet logistics.

## Organizations and fleet headquarters
Organizations may eventually operate a large mobile headquarters with command, crew, engineering, medical, logistics, hangar, and mission spaces. Roles and permissions must be explicit and auditable. Begin with a small carrier prototype only after ship ownership, persistence, flight, and docking are reliable.

## Missions and living galaxy
Mix authored story missions with repeatable contracts: rescue, escort, investigation, recovery, defense, reconnaissance, delivery, salvage, and exploration. Simulate world events within bounded budgets rather than running every NPC and ship continuously.

## Economy and social systems
Introduce trading, crafting, resource gathering, parties, group finder, organization storage, and player markets incrementally. Use secure server-side transactions, audit logs, and economy sinks.

## First playable slice
Starter hub + nearby zone + character setup + faction choice + one career + mission chain + NPCs + starter vehicle + persistence. Capital-ship fleet warfare is out of scope for the first milestone.

# Task 007 — Starter Contract Board

## Goal
Turn the starter hub contract kiosk into a usable, server-validated mission-board prototype.

## Included
- Three original starter contracts in a shared catalog.
- Server-side MissionService with request throttling, character eligibility checks, a three-contract active limit, and validated accept/abandon actions.
- Client ScreenGui opened by the MissionTerminal ProximityPrompt.
- Session-only accepted-contract state.

## Explicit limitations
- Accepted contracts reset when the player leaves or the server shuts down.
- Objectives cannot be completed in this milestone.
- No XP, credits, inventory, or reputation rewards are granted. Reward text is preview-only.
- This is intentional: do not issue rewards until persistence and completion validation are independently tested.
- No NPC dialogue or live NPC rigs are included.

## Integration
1. Sync GAME_CODE/Shared/MissionCatalog.lua to ReplicatedStorage/Shared/MissionCatalog.
2. Sync GAME_CODE/Server/Services/MissionService.lua to ServerScriptService/Services/MissionService.
3. Sync GAME_CODE/Client/MissionBoard.client.lua to StarterPlayer/StarterPlayerScripts/MissionBoard.client.lua.
4. Require MissionService from the server bootstrap.
5. Ensure Workspace/OGMM_StarterHub/MissionTerminal contains a ProximityPrompt.
6. Test in a separate development server with a character already created.

## Test checklist
- Characterless player cannot open or accept contracts.
- Created character can open the board using the kiosk prompt.
- All three catalog entries display.
- Accept changes the button to ABANDON and increments active count.
- Duplicate acceptance is rejected.
- Fourth active contract is rejected.
- Abandon removes the accepted contract.
- A second player sees only their own session state.
- No reward is granted and no objective is marked complete.

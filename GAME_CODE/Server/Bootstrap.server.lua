-- Original Galactic MMO
-- Server bootstrap for the development prototype.

local ServerScriptService = game:GetService("ServerScriptService")

local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))
local CharacterProgressionService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("CharacterProgressionService"))

print("[OGMM] Development services initialized.", PlayerDataService, CharacterProgressionService)

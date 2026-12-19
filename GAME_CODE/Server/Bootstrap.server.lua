-- Original Galactic MMO
-- Server bootstrap for the development prototype.

local ServerScriptService = game:GetService("ServerScriptService")

local services = ServerScriptService:WaitForChild("Services")
local PlayerDataService = require(services:WaitForChild("PlayerDataService"))
local CharacterProgressionService = require(services:WaitForChild("CharacterProgressionService"))
local CharacterAppearanceService = require(services:WaitForChild("CharacterAppearanceService"))
local CharacterCreatorService = require(services:WaitForChild("CharacterCreatorService"))

print("[OGMM] Development services initialized.", PlayerDataService, CharacterProgressionService, CharacterAppearanceService, CharacterCreatorService)

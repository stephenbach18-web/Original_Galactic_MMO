-- Original Galactic MMO
-- Place this Script in ServerScriptService after installing the module files.
-- PlayerDataService starts its PlayerAdded/Removing and autosave handlers when required.

local ServerScriptService = game:GetService("ServerScriptService")
local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))

print("[OGMM] Player data prototype initialized. Service:", PlayerDataService)

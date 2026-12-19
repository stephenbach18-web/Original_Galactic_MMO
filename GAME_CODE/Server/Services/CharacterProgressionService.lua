-- Original Galactic MMO
-- Server-only character identity, faction, career, and XP operations.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))
local Factions = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FactionCatalog"))
local Careers = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CareerCatalog"))

local CharacterProgressionService = {}
local MAX_LEVEL = 100
local MAX_XP_GRANT = 100000
local ALLOWED_BODY_STYLES = { STANDARD = true, SLIM = true, BROAD = true }
local ALLOWED_COLOR_PRESETS = { AZURE = true, CRIMSON = true, AMBER = true, JADE = true, VIOLET = true, MONOCHROME = true }

local function getProfile(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return nil
	end
	return PlayerDataService.GetProfile(player)
end

function CharacterProgressionService.CompleteCharacter(player, filteredName, factionId, careerId, appearance)
	local profile = getProfile(player)
	if not profile then return false, "PROFILE_NOT_READY" end
	if profile.progression.factionId ~= "UNAFFILIATED" or profile.progression.careerId ~= nil then
		return false, "CHARACTER_ALREADY_CREATED"
	end
	if typeof(filteredName) ~= "string" or #filteredName < 3 or #filteredName > 20 then
		return false, "INVALID_FILTERED_NAME"
	end
	if typeof(factionId) ~= "string" or not Factions[factionId] then
		return false, "INVALID_FACTION"
	end
	if typeof(careerId) ~= "string" or not Careers[careerId] then
		return false, "INVALID_CAREER"
	end
	if typeof(appearance) ~= "table"
		or not ALLOWED_BODY_STYLES[appearance.bodyStyle]
		or not ALLOWED_COLOR_PRESETS[appearance.colorPreset] then
		return false, "INVALID_APPEARANCE"
	end

	-- Apply all fields together only after every input has passed validation.
	profile.identity.characterName = filteredName
	profile.identity.selectedFactionId = factionId
	profile.identity.appearance = {
		bodyStyle = appearance.bodyStyle,
		colorPreset = appearance.colorPreset,
	}
	profile.progression.factionId = factionId
	profile.progression.careerId = careerId
	profile.progression.reputationByFaction[factionId] = profile.progression.reputationByFaction[factionId] or 0
	PlayerDataService.MarkProfileDirty(player)
	return true
end

function CharacterProgressionService.GrantExperience(player, amount)
	local profile = getProfile(player)
	if not profile or typeof(amount) ~= "number" or amount ~= amount or amount % 1 ~= 0
		or amount < 1 or amount > MAX_XP_GRANT then
		return false, "INVALID_XP_GRANT"
	end
	local progression = profile.progression
	if progression.level >= MAX_LEVEL then
		return true, { level = progression.level, experience = progression.experience, levelsGained = 0 }
	end
	progression.experience += amount
	local levelsGained = 0
	while progression.level < MAX_LEVEL do
		local required = progression.level * 1000
		if progression.experience < required then break end
		progression.experience -= required
		progression.level += 1
		levelsGained += 1
	end
	if progression.level >= MAX_LEVEL then progression.experience = 0 end
	PlayerDataService.MarkProfileDirty(player)
	return true, { level = progression.level, experience = progression.experience, levelsGained = levelsGained }
end

return CharacterProgressionService

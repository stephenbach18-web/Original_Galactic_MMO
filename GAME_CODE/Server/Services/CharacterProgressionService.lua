-- Original Galactic MMO
-- Server-only character identity, faction, career, and XP operations.
-- Do not expose these methods directly to clients through an unvalidated RemoteEvent.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))
local Factions = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FactionCatalog"))
local Careers = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CareerCatalog"))

local CharacterProgressionService = {}
local MAX_LEVEL = 100
local MAX_XP_GRANT = 100000
local MAX_NAME_LENGTH = 20
local MIN_NAME_LENGTH = 3

local function getProfile(player)
	if typeof(player) ~= "Instance" or not player:IsA("Player") or player.Parent ~= Players then
		return nil
	end
	return PlayerDataService.GetProfile(player)
end

local function normalizeCharacterName(value)
	if typeof(value) ~= "string" then
		return nil
	end
	local name = value:match("^%s*(.-)%s*$")
	if #name < MIN_NAME_LENGTH or #name > MAX_NAME_LENGTH then
		return nil
	end
	if not name:match("^[%w%s%-']+$") then
		return nil
	end
	if name:find("%s%s") then
		return nil
	end
	return name
end

function CharacterProgressionService.SetCharacterName(player, requestedName)
	local profile = getProfile(player)
	local safeName = normalizeCharacterName(requestedName)
	if not profile or not safeName then
		return false, "INVALID_PLAYER_OR_NAME"
	end
	profile.identity.characterName = safeName
	return true, safeName
end

function CharacterProgressionService.SelectFaction(player, factionId)
	local profile = getProfile(player)
	if not profile or typeof(factionId) ~= "string" or not Factions[factionId] then
		return false, "INVALID_PLAYER_OR_FACTION"
	end
	if profile.progression.factionId ~= "UNAFFILIATED" then
		return false, "FACTION_ALREADY_SELECTED"
	end

	profile.identity.selectedFactionId = factionId
	profile.progression.factionId = factionId
	profile.progression.reputationByFaction[factionId] = profile.progression.reputationByFaction[factionId] or 0
	return true, factionId
end

function CharacterProgressionService.SelectCareer(player, careerId)
	local profile = getProfile(player)
	if not profile or typeof(careerId) ~= "string" or not Careers[careerId] then
		return false, "INVALID_PLAYER_OR_CAREER"
	end
	if profile.progression.careerId ~= nil then
		return false, "CAREER_ALREADY_SELECTED"
	end
	profile.progression.careerId = careerId
	return true, careerId
end

function CharacterProgressionService.GrantExperience(player, amount)
	local profile = getProfile(player)
	if not profile or typeof(amount) ~= "number"
		or amount ~= amount or amount % 1 ~= 0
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
		if progression.experience < required then
			break
		end
		progression.experience -= required
		progression.level += 1
		levelsGained += 1
	end

	if progression.level >= MAX_LEVEL then
		progression.experience = 0
	end

	return true, {
		level = progression.level,
		experience = progression.experience,
		levelsGained = levelsGained,
	}
end

return CharacterProgressionService

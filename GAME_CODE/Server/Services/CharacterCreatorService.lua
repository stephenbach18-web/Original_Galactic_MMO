-- Original Galactic MMO
-- Server-authoritative character creator request handler.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local TextService = game:GetService("TextService")

local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))
local services = ServerScriptService:WaitForChild("Services")
local CharacterProgressionService = require(services:WaitForChild("CharacterProgressionService"))
local CharacterAppearanceService = require(services:WaitForChild("CharacterAppearanceService"))
local Factions = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("FactionCatalog"))
local Careers = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("CareerCatalog"))

local remotes = ReplicatedStorage:FindFirstChild("Remotes") or Instance.new("Folder")
remotes.Name = "Remotes"
remotes.Parent = ReplicatedStorage

local request = remotes:FindFirstChild("CharacterCreatorRequest") or Instance.new("RemoteFunction")
request.Name = "CharacterCreatorRequest"
request.Parent = remotes

local lastRequestAt = {}
local MIN_REQUEST_INTERVAL = 1.5

local function getPublicCatalog(source)
	local result = {}
	for id, entry in pairs(source) do
		result[id] = { id = id, displayName = entry.displayName, description = entry.description }
	end
	return result
end

local function validRawName(name)
	if typeof(name) ~= "string" then return false end
	local trimmed = name:match("^%s*(.-)%s*$")
	if #trimmed < 3 or #trimmed > 20 then return false end
	if not trimmed:match("^[%w%s%-']+$") or trimmed:find("%s%s") then return false end
	return true, trimmed
end

request.OnServerInvoke = function(player, action, payload)
	local now = os.clock()
	if lastRequestAt[player] and now - lastRequestAt[player] < MIN_REQUEST_INTERVAL then
		return { ok = false, error = "Please wait a moment before trying again." }
	end
	lastRequestAt[player] = now

	local profile = PlayerDataService.GetProfile(player)
	if not profile then
		return { ok = false, error = "Your character data is still loading. Please try again." }
	end

	if action == "Get" then
		return {
			ok = true,
			created = profile.progression.factionId ~= "UNAFFILIATED" and profile.progression.careerId ~= nil,
			profile = {
				characterName = profile.identity.characterName,
				factionId = profile.progression.factionId,
				careerId = profile.progression.careerId,
				appearance = profile.identity.appearance,
			},
			factions = getPublicCatalog(Factions),
			careers = getPublicCatalog(Careers),
			appearanceOptions = {
				bodyStyles = { "STANDARD", "SLIM", "BROAD" },
				colorPresets = { "AZURE", "CRIMSON", "AMBER", "JADE", "VIOLET", "MONOCHROME" },
			},
		}
	end

	if action ~= "Create" or typeof(payload) ~= "table" then
		return { ok = false, error = "Invalid character creator request." }
	end
	if profile.progression.factionId ~= "UNAFFILIATED" or profile.progression.careerId ~= nil then
		return { ok = false, error = "This character has already been created." }
	end

	local nameOk, trimmedName = validRawName(payload.characterName)
	if not nameOk then
		return { ok = false, error = "Name must be 3–20 characters and use letters, numbers, spaces, apostrophes, or hyphens." }
	end
	if typeof(payload.factionId) ~= "string" or not Factions[payload.factionId] then
		return { ok = false, error = "Choose a valid faction." }
	end
	if typeof(payload.careerId) ~= "string" or not Careers[payload.careerId] then
		return { ok = false, error = "Choose a valid career." }
	end
	if typeof(payload.appearance) ~= "table"
		or typeof(payload.appearance.bodyStyle) ~= "string"
		or typeof(payload.appearance.colorPreset) ~= "string" then
		return { ok = false, error = "Choose a valid appearance." }
	end

	local filteredName
	local filterOk, filterResult = pcall(function()
		local filter = TextService:FilterStringAsync(trimmedName, player.UserId, Enum.TextFilterContext.PublicChat)
		return filter:GetNonChatStringForBroadcastAsync()
	end)
	if not filterOk then
		warn("[CharacterCreatorService] Name filtering failed for user " .. player.UserId .. ": " .. tostring(filterResult))
		return { ok = false, error = "We couldn't verify that name. Please try another." }
	end
	filteredName = filterResult
	if typeof(filteredName) ~= "string" or #filteredName < 3 or #filteredName > 20 then
		return { ok = false, error = "That name cannot be used. Please choose another." }
	end

	local completed, reason = CharacterProgressionService.CompleteCharacter(
		player, filteredName, payload.factionId, payload.careerId, payload.appearance
	)
	if not completed then
		return { ok = false, error = "Character creation failed: " .. tostring(reason) }
	end

	if player.Character then
		CharacterAppearanceService.ApplyToCharacter(player, player.Character)
	end

	local saved, saveError = PlayerDataService.SaveProfile(player)
	if not saved then
		warn("[CharacterCreatorService] Character created in memory but save failed for " .. player.UserId .. ": " .. tostring(saveError))
		return { ok = false, error = "Your character was created for this session, but saving failed. Please do not leave yet; contact support if it continues." }
	end

	return { ok = true, message = "Character created successfully." }
end

Players.PlayerRemoving:Connect(function(player)
	lastRequestAt[player] = nil
end)

return true

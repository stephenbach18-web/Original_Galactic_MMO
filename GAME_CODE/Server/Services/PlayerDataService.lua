-- Original Galactic MMO
-- Server-only prototype. Never expose profile writes to clients.
-- DataStore name is deliberately development-specific.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local ProfileSchema = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProfileSchema"))

local STORE_NAME = "OGMM_PlayerProfiles_DEV_v1"
local AUTOSAVE_INTERVAL_SECONDS = 120
local MAX_ATTEMPTS = 3
local RETRY_DELAY_SECONDS = 2

local store = DataStoreService:GetDataStore(STORE_NAME)
local PlayerDataService = {}
local activeProfiles = {}
local saving = {}

local function profileKey(userId)
	return "Player_" .. tostring(userId)
end

local function retry(operationName, callback)
	local lastError
	for attempt = 1, MAX_ATTEMPTS do
		local ok, result = pcall(callback)
		if ok then
			return true, result
		end
		lastError = result
		warn(("[PlayerDataService] %s failed (attempt %d/%d): %s")
			:format(operationName, attempt, MAX_ATTEMPTS, tostring(result)))
		if attempt < MAX_ATTEMPTS then
			task.wait(RETRY_DELAY_SECONDS * attempt)
		end
	end
	return false, lastError
end

function PlayerDataService.GetProfile(player)
	return activeProfiles[player]
end

function PlayerDataService.LoadProfile(player)
	local key = profileKey(player.UserId)
	local ok, stored = retry("LoadProfile", function()
		return store:GetAsync(key)
	end)

	if not ok then
		return false, "DATASTORE_LOAD_FAILED"
	end

	local profile
	if stored == nil then
		profile = ProfileSchema.CreateDefault()
	else
		local migrated, migrationError = ProfileSchema.Migrate(stored)
		if not migrated then
			warn("[PlayerDataService] Migration rejected for " .. player.UserId .. ": " .. tostring(migrationError))
			return false, "PROFILE_MIGRATION_FAILED"
		end
		profile = migrated
	end

	local valid, validationError = ProfileSchema.Validate(profile)
	if not valid then
		warn("[PlayerDataService] Invalid profile for " .. player.UserId .. ": " .. tostring(validationError))
		return false, "PROFILE_VALIDATION_FAILED"
	end

	activeProfiles[player] = profile
	return true, profile
end

function PlayerDataService.SaveProfile(player)
	local profile = activeProfiles[player]
	if not profile then
		return false, "NO_ACTIVE_PROFILE"
	end
	if saving[player] then
		return false, "SAVE_ALREADY_IN_PROGRESS"
	end

	local valid, validationError = ProfileSchema.Validate(profile)
	if not valid then
		warn("[PlayerDataService] Refusing invalid save for " .. player.UserId .. ": " .. tostring(validationError))
		return false, "PROFILE_VALIDATION_FAILED"
	end

	saving[player] = true
	local key = profileKey(player.UserId)
	local snapshot = table.clone(profile)

	local ok, result = retry("SaveProfile", function()
		return store:UpdateAsync(key, function(_oldValue)
			-- This prototype writes the server's validated in-memory snapshot.
			-- Add session locking/conflict protection before production use.
			return snapshot
		end)
	end)

	saving[player] = nil
	if not ok then
		return false, "DATASTORE_SAVE_FAILED: " .. tostring(result)
	end
	return true
end

function PlayerDataService.ReleaseProfile(player)
	local ok, err = PlayerDataService.SaveProfile(player)
	if not ok then
		warn("[PlayerDataService] Final save failed for " .. player.UserId .. ": " .. tostring(err))
	end
	activeProfiles[player] = nil
	saving[player] = nil
end

Players.PlayerAdded:Connect(function(player)
	local ok, result = PlayerDataService.LoadProfile(player)
	if not ok then
		-- Fail closed: do not allow a player to continue with unsaved defaults.
		player:Kick("Your player data could not be loaded safely. Please rejoin.")
		return
	end
	print("[PlayerDataService] Loaded profile for " .. player.UserId)
end)

Players.PlayerRemoving:Connect(function(player)
	PlayerDataService.ReleaseProfile(player)
end)

task.spawn(function()
	while true do
		task.wait(AUTOSAVE_INTERVAL_SECONDS)
		for player in pairs(activeProfiles) do
			task.spawn(function()
				local ok, err = PlayerDataService.SaveProfile(player)
				if not ok then
					warn("[PlayerDataService] Autosave failed for " .. player.UserId .. ": " .. tostring(err))
				end
			end)
		end
	end
end)

game:BindToClose(function()
	local pending = 0
	for player in pairs(activeProfiles) do
		pending += 1
		task.spawn(function()
			PlayerDataService.ReleaseProfile(player)
			pending -= 1
		end)
	end

	local deadline = os.clock() + 25
	while pending > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
end)

return PlayerDataService

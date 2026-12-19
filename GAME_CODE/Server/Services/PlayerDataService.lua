-- Original Galactic MMO
-- Server-only persistence with conservative cross-server session leases.
-- Development DataStore only. Do not point this service at production data without review.

local Players = game:GetService("Players")
local DataStoreService = game:GetService("DataStoreService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local HttpService = game:GetService("HttpService")

local ProfileSchema = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProfileSchema"))
local services = ServerScriptService:WaitForChild("Services")
local ProfileSnapshot = require(services:WaitForChild("ProfileSnapshot"))
local SessionLease = require(services:WaitForChild("SessionLease"))

local STORE_NAME = "OGMM_PlayerProfiles_DEV_v1"
local AUTOSAVE_INTERVAL_SECONDS = 120
local LEASE_SECONDS = 180
local LEASE_RENEW_INTERVAL_SECONDS = 60
local MAX_ATTEMPTS = 4
local BASE_RETRY_DELAY_SECONDS = 1
local MAX_RETRY_DELAY_SECONDS = 8
local SHUTDOWN_WAIT_SECONDS = 25

local store = DataStoreService:GetDataStore(STORE_NAME)
local PlayerDataService = {}

local states = {}
local loading = {}
local shuttingDown = false
local serverSessionId = HttpService:GenerateGUID(false)
local serverJobId = game.JobId ~= "" and game.JobId or ("STUDIO:" .. serverSessionId)

local function profileKey(userId)
	return "Player_" .. tostring(userId)
end

local function log(level, eventName, player, detail)
	local userId = player and tostring(player.UserId) or "unknown"
	local message = ("[PlayerDataService] event=%s userId=%s detail=%s")
		:format(eventName, userId, tostring(detail or "-"))
	if level == "error" then
		warn(message)
	else
		print(message)
	end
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
			local exponential = math.min(BASE_RETRY_DELAY_SECONDS * (2 ^ (attempt - 1)), MAX_RETRY_DELAY_SECONDS)
			local jitter = 0.75 + (math.random() * 0.5)
			task.wait(exponential * jitter)
		end
	end
	return false, lastError
end

local function decodeStored(stored)
	if stored == nil then
		return nil, nil
	end
	if typeof(stored) ~= "table" then
		return nil, "STORED_PROFILE_NOT_A_TABLE"
	end

	if stored._ogmmEnvelopeVersion ~= nil then
		if stored._ogmmEnvelopeVersion ~= 1 or typeof(stored.profile) ~= "table" then
			return nil, "UNSUPPORTED_OR_CORRUPT_ENVELOPE"
		end
		if stored.session ~= nil and typeof(stored.session) ~= "table" then
			return nil, "CORRUPT_SESSION_METADATA"
		end
		return stored.profile, stored.session
	end

	-- Backward compatibility: the first persistence prototype stored the profile directly.
	return stored, nil
end

local function makeEnvelope(profile, session)
	return {
		_ogmmEnvelopeVersion = 1,
		profile = profile,
		session = session,
	}
end

local function migrateAndValidate(storedProfile)
	local working
	if storedProfile == nil then
		working = ProfileSchema.CreateDefault()
	else
		local copied, copyError = ProfileSnapshot.Create(storedProfile, HttpService)
		if not copied then
			return nil, "PROFILE_SNAPSHOT_REJECTED: " .. tostring(copyError)
		end
		local migrated, migrationError = ProfileSchema.Migrate(copied)
		if not migrated then
			return nil, "PROFILE_MIGRATION_FAILED: " .. tostring(migrationError)
		end
		working = migrated
	end

	local valid, validationError = ProfileSchema.Validate(working)
	if not valid then
		return nil, "PROFILE_VALIDATION_FAILED: " .. tostring(validationError)
	end
	return working
end

local function makeSession()
	return SessionLease.Create(
		HttpService:GenerateGUID(false),
		serverJobId,
		serverSessionId,
		os.time(),
		LEASE_SECONDS
	)
end

local function clearAcquiredLease(userId, token)
	local key = profileKey(userId)
	local ok, err = retry("ClearAbandonedLease", function()
		return store:UpdateAsync(key, function(current)
			local profile, session = decodeStored(current)
			if not profile or not SessionLease.IsOwned(session, token, os.time()) then
				return nil
			end
			return makeEnvelope(profile, nil)
		end)
	end)
	if not ok then
		warn("[PlayerDataService] Could not clear abandoned lease for " .. tostring(userId) .. ": " .. tostring(err))
	end
end

local function getState(player)
	local state = states[player]
	if not state or state.lifecycle ~= "Active" or state.ownershipLost then
		return nil
	end
	return state
end

function PlayerDataService.GetProfile(player)
	local state = getState(player)
	return state and state.profile or nil
end

function PlayerDataService.IsProfileActive(player)
	return getState(player) ~= nil
end

-- Call after every trusted server-side profile mutation. Revision tracking ensures
-- changes made while a DataStore save is yielding are picked up by a follow-up save.
function PlayerDataService.MarkProfileDirty(player)
	local state = getState(player)
	if not state then
		return false, "NO_ACTIVE_PROFILE"
	end
	state.revision += 1
	if state.saving then
		state.saveRequested = true
	end
	return true
end

function PlayerDataService.LoadProfile(player)
	if shuttingDown or player.Parent ~= Players then
		return false, "SERVER_SHUTTING_DOWN_OR_PLAYER_LEFT"
	end
	if states[player] or loading[player] then
		return false, "PROFILE_LOAD_ALREADY_STARTED"
	end

	loading[player] = true
	local key = profileKey(player.UserId)
	local tokenSession = makeSession()
	local rejectionReason

	local ok, storedResult = retry("AcquireSession", function()
		return store:UpdateAsync(key, function(current)
			rejectionReason = nil
			local storedProfile, existingSession = decodeStored(current)
			if current ~= nil and not storedProfile then
				rejectionReason = existingSession or "CORRUPT_STORED_PROFILE"
				return nil
			end

			local now = os.time()
			if not SessionLease.CanAcquire(existingSession, now) then
				rejectionReason = "PROFILE_LOCKED_BY_ANOTHER_SERVER"
				return nil
			end

			local profile, profileError = migrateAndValidate(storedProfile)
			if not profile then
				rejectionReason = profileError
				return nil
			end

			local newSession = table.clone(tokenSession)
			newSession.leaseExpiresAt = now + LEASE_SECONDS
			return makeEnvelope(profile, newSession)
		end)
	end)

	loading[player] = nil
	if not ok then
		log("error", "load_failed", player, storedResult)
		return false, "DATASTORE_LOAD_FAILED"
	end
	if rejectionReason then
		log("error", "load_rejected", player, rejectionReason)
		return false, rejectionReason
	end
	if typeof(storedResult) ~= "table" or storedResult._ogmmEnvelopeVersion ~= 1
		or not SessionLease.IsOwned(storedResult.session, tokenSession.token, os.time()) then
		return false, "SESSION_ACQUISITION_NOT_CONFIRMED"
	end

	local profile, profileError = migrateAndValidate(storedResult.profile)
	if not profile then
		log("error", "loaded_profile_invalid", player, profileError)
		task.spawn(clearAcquiredLease, player.UserId, tokenSession.token)
		return false, profileError
	end

	local state = {
		profile = profile,
		token = tokenSession.token,
		leaseExpiresAt = storedResult.session.leaseExpiresAt,
		lifecycle = "Active",
		ownershipLost = false,
		saving = false,
		saveRequested = false,
		lastSaveOk = true,
		lastSaveError = nil,
		revision = 1,
		persistedRevision = 0,
		saveSignal = Instance.new("BindableEvent"),
		releaseSignal = Instance.new("BindableEvent"),
		releaseResult = nil,
	}
	states[player] = state
	log("info", "profile_loaded", player, "lease acquired")

	if player.Parent ~= Players or shuttingDown then
		PlayerDataService.ReleaseProfile(player)
		return false, "PLAYER_LEFT_OR_SERVER_SHUTTING_DOWN_DURING_LOAD"
	end
	return true, profile
end

local function createSnapshot(state)
	local valid, validationError = ProfileSchema.Validate(state.profile)
	if not valid then
		return nil, "PROFILE_VALIDATION_FAILED: " .. tostring(validationError)
	end
	return ProfileSnapshot.Create(state.profile, HttpService)
end

local function saveSnapshot(player, state, snapshot, releaseAfterSave)
	local key = profileKey(player.UserId)
	local rejectionReason
	local ok, storedResult = retry(releaseAfterSave and "FinalSaveAndRelease" or "SaveProfile", function()
		return store:UpdateAsync(key, function(current)
			rejectionReason = nil
			local storedProfile, session = decodeStored(current)
			if not storedProfile or not SessionLease.IsOwned(session, state.token, os.time()) then
				rejectionReason = "SESSION_OWNERSHIP_MISMATCH"
				return nil
			end

			if releaseAfterSave then
				return makeEnvelope(snapshot, nil)
			end

			local renewedSession, renewError = SessionLease.Renew(session, state.token, os.time(), LEASE_SECONDS)
			if not renewedSession then
				rejectionReason = renewError
				return nil
			end
			return makeEnvelope(snapshot, renewedSession)
		end)
	end)

	if not ok then
		return false, "DATASTORE_SAVE_FAILED: " .. tostring(storedResult)
	end
	if rejectionReason then
		return false, rejectionReason
	end
	if typeof(storedResult) ~= "table" or storedResult._ogmmEnvelopeVersion ~= 1 then
		return false, "SAVE_RESULT_NOT_CONFIRMED"
	end
	if releaseAfterSave then
		if storedResult.session ~= nil then
			return false, "LEASE_RELEASE_NOT_CONFIRMED"
		end
		return true, nil, nil
	end
	if not SessionLease.IsOwned(storedResult.session, state.token, os.time()) then
		return false, "SAVE_OWNERSHIP_NOT_CONFIRMED"
	end
	return true, nil, storedResult.session.leaseExpiresAt
end

function PlayerDataService.SaveProfile(player)
	local state = getState(player)
	if not state then
		return false, "NO_ACTIVE_PROFILE"
	end
	if state.saving then
		state.saveRequested = true
		return false, "SAVE_QUEUED_FOR_NEXT_PASS"
	end

	if state.revision <= state.persistedRevision then
		return true, "PROFILE_CLEAN"
	end

	state.saving = true
	local snapshotRevision = state.revision
	local snapshot, snapshotError = createSnapshot(state)
	if not snapshot then
		state.saving = false
		state.saveSignal:Fire()
		state.lastSaveOk = false
		state.lastSaveError = snapshotError
		log("error", "snapshot_rejected", player, snapshotError)
		return false, snapshotError
	end

	local saved, saveError, renewedExpiry = saveSnapshot(player, state, snapshot, false)
	state.saving = false
	state.saveSignal:Fire()
	state.lastSaveOk = saved
	state.lastSaveError = saveError
	if saved then
		state.leaseExpiresAt = renewedExpiry
		state.persistedRevision = snapshotRevision
		if state.revision > snapshotRevision then
			state.saveRequested = true
		end
		log("info", "profile_saved", player, "snapshot persisted")
	else
		log("error", "profile_save_failed", player, saveError)
		if saveError == "SESSION_OWNERSHIP_MISMATCH" or saveError == "SAVE_OWNERSHIP_NOT_CONFIRMED" then
			state.ownershipLost = true
			state.lifecycle = "Failed"
			player:Kick("Your data session changed unexpectedly. Please rejoin.")
		end
	end

	-- A concurrent caller requests one additional pass. The next autosave is a
	-- fallback if the caller arrives while this pass is finishing.
	if state.saveRequested and state.lifecycle == "Active" then
		state.saveRequested = false
		task.defer(function()
			if getState(player) then
				PlayerDataService.SaveProfile(player)
			end
		end)
	end
	return saved, saveError
end

local function renewLease(player, state)
	if state.lifecycle ~= "Active" or state.ownershipLost then
		return false
	end
	local key = profileKey(player.UserId)
	local rejectionReason
	local ok, result = retry("RenewLease", function()
		return store:UpdateAsync(key, function(current)
			rejectionReason = nil
			local profile, session = decodeStored(current)
			if not profile or not SessionLease.IsOwned(session, state.token, os.time()) then
				rejectionReason = "SESSION_OWNERSHIP_MISMATCH"
				return nil
			end
			local renewed, renewError = SessionLease.Renew(session, state.token, os.time(), LEASE_SECONDS)
			if not renewed then
				rejectionReason = renewError
				return nil
			end
			return makeEnvelope(profile, renewed)
		end)
	end)

	if ok and not rejectionReason and typeof(result) == "table"
		and SessionLease.IsOwned(result.session, state.token, os.time()) then
		state.leaseExpiresAt = result.session.leaseExpiresAt
		return true
	end

	local safetyDeadline = state.leaseExpiresAt - 15
	if rejectionReason or os.time() >= safetyDeadline then
		state.ownershipLost = true
		state.lifecycle = "Failed"
		log("error", "lease_lost", player, rejectionReason or result)
		if player.Parent == Players then
			player:Kick("Your data session could not be secured. Please rejoin.")
		end
	end
	return false
end

function PlayerDataService.ReleaseProfile(player)
	local state = states[player]
	if not state then
		return true
	end
	if state.lifecycle == "Releasing" then
		state.releaseSignal.Event:Wait()
		return state.releaseResult
	end
	if state.lifecycle == "Released" then
		return true
	end

	state.lifecycle = "Releasing"
	-- Wait for an already-running save before taking the final immutable snapshot.
	while state.saving do
		state.saveSignal.Event:Wait()
	end
	local snapshot, snapshotError = createSnapshot(state)
	if not snapshot then
		state.lifecycle = "Failed"
		state.ownershipLost = true
		state.releaseResult = false
		log("error", "release_snapshot_rejected", player, snapshotError)
		states[player] = nil
		state.releaseSignal:Fire()
		return false, snapshotError
	end

	local released, releaseError = saveSnapshot(player, state, snapshot, true)
	if not released then
		-- Leave the lease in place until its TTL expires. This is safer than
		-- unlocking a profile whose final save may not have reached the store.
		state.lifecycle = "Failed"
		state.ownershipLost = true
		state.releaseResult = false
		log("error", "release_failed_lease_retained", player, releaseError)
		states[player] = nil
		state.releaseSignal:Fire()
		return false, releaseError
	end

	state.lifecycle = "Released"
	state.releaseResult = true
	states[player] = nil
	log("info", "profile_released", player, "final save complete; lease cleared")
	state.releaseSignal:Fire()
	return true
end

Players.PlayerAdded:Connect(function(player)
	task.spawn(function()
		local ok, err = PlayerDataService.LoadProfile(player)
		if not ok and player.Parent == Players then
			player:Kick("Your player data could not be loaded safely. Please rejoin shortly.")
			log("error", "player_kicked_after_load_failure", player, err)
		end
	end)
end)

Players.PlayerRemoving:Connect(function(player)
	PlayerDataService.ReleaseProfile(player)
end)

-- Cover players who joined before this module finished initializing.
for _, player in ipairs(Players:GetPlayers()) do
	task.spawn(function()
		local ok, err = PlayerDataService.LoadProfile(player)
		if not ok and player.Parent == Players then
			player:Kick("Your player data could not be loaded safely. Please rejoin shortly.")
			log("error", "existing_player_load_failed", player, err)
		end
	end)
end)

task.spawn(function()
	while not shuttingDown do
		task.wait(AUTOSAVE_INTERVAL_SECONDS)
		for player, state in pairs(states) do
			if state.lifecycle == "Active" and state.revision > state.persistedRevision then
				task.spawn(function()
					PlayerDataService.SaveProfile(player)
				end)
			end
		end
	end
end)

task.spawn(function()
	while not shuttingDown do
		task.wait(LEASE_RENEW_INTERVAL_SECONDS)
		for player, state in pairs(states) do
			if state.lifecycle == "Active" then
				task.spawn(function()
					renewLease(player, state)
				end)
			end
		end
	end
end)

game:BindToClose(function()
	shuttingDown = true
	local pending = 0
	local playersToRelease = {}
	for player in pairs(states) do
		table.insert(playersToRelease, player)
	end
	for _, player in ipairs(playersToRelease) do
		pending += 1
		task.spawn(function()
			PlayerDataService.ReleaseProfile(player)
			pending -= 1
		end)
	end

	local deadline = os.clock() + SHUTDOWN_WAIT_SECONDS
	while pending > 0 and os.clock() < deadline do
		task.wait(0.1)
	end
	if pending > 0 then
		warn(("[PlayerDataService] Shutdown deadline reached with %d profile releases pending"):format(pending))
	end
end)

return PlayerDataService

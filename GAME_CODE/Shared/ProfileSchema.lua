-- Original Galactic MMO
-- Shared profile defaults and validation helpers.
-- This module contains no DataStore calls and is safe to require from server code.

local ProfileSchema = {}

ProfileSchema.CURRENT_VERSION = 1

ProfileSchema.DEFAULT_PROFILE = {
	schemaVersion = ProfileSchema.CURRENT_VERSION,
	identity = {
		characterName = "New Explorer",
	},
	progression = {
		level = 1,
		experience = 0,
		factionId = "UNAFFILIATED",
		rankId = "RECRUIT",
	},
	economy = {
		credits = 0,
	},
	inventory = {},
	ownedShips = {},
	settings = {
		musicEnabled = true,
	},
}

local function isFiniteNumber(value)
	return typeof(value) == "number"
		and value == value
		and value > -math.huge
		and value < math.huge
end

function ProfileSchema.CreateDefault()
	-- Return a fresh table so players never share nested table references.
	return {
		schemaVersion = 1,
		identity = { characterName = "New Explorer" },
		progression = { level = 1, experience = 0, factionId = "UNAFFILIATED", rankId = "RECRUIT" },
		economy = { credits = 0 },
		inventory = {},
		ownedShips = {},
		settings = { musicEnabled = true },
	}
end

function ProfileSchema.Validate(profile)
	if typeof(profile) ~= "table" then
		return false, "Profile is not a table"
	end
	if typeof(profile.schemaVersion) ~= "number" then
		return false, "Missing schemaVersion"
	end
	if typeof(profile.identity) ~= "table" or typeof(profile.identity.characterName) ~= "string" then
		return false, "Invalid identity"
	end
	if typeof(profile.progression) ~= "table"
		or not isFiniteNumber(profile.progression.level)
		or not isFiniteNumber(profile.progression.experience)
		or typeof(profile.progression.factionId) ~= "string"
		or typeof(profile.progression.rankId) ~= "string" then
		return false, "Invalid progression"
	end
	if typeof(profile.economy) ~= "table" or not isFiniteNumber(profile.economy.credits) or profile.economy.credits < 0 then
		return false, "Invalid economy"
	end
	if typeof(profile.inventory) ~= "table" or typeof(profile.ownedShips) ~= "table" then
		return false, "Invalid inventory or ownedShips"
	end
	if typeof(profile.settings) ~= "table" or typeof(profile.settings.musicEnabled) ~= "boolean" then
		return false, "Invalid settings"
	end
	return true
end

function ProfileSchema.Migrate(profile)
	if typeof(profile) ~= "table" then
		return nil, "Cannot migrate non-table profile"
	end

	local version = tonumber(profile.schemaVersion) or 0
	if version > ProfileSchema.CURRENT_VERSION then
		return nil, "Profile was created by a newer game version"
	end

	-- Version 1 is the initial schema. Future migrations are added here,
	-- one version at a time, without discarding unknown player data.
	while version < ProfileSchema.CURRENT_VERSION do
		if version == 0 then
			profile.identity = profile.identity or { characterName = "New Explorer" }
			profile.progression = profile.progression or { level = 1, experience = 0, factionId = "UNAFFILIATED", rankId = "RECRUIT" }
			profile.economy = profile.economy or { credits = 0 }
			profile.inventory = profile.inventory or {}
			profile.ownedShips = profile.ownedShips or {}
			profile.settings = profile.settings or { musicEnabled = true }
			version = 1
			profile.schemaVersion = version
		else
			return nil, "No migration path for schema version " .. tostring(version)
		end
	end

	return profile
end

return ProfileSchema

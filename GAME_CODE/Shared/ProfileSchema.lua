-- Original Galactic MMO
-- Shared profile defaults, migration, and structural validation.

local ProfileSchema = {}
ProfileSchema.CURRENT_VERSION = 3
local MAX_LEVEL = 100
local MAX_EXPERIENCE = 1000000000
local MAX_CREDITS = 1000000000000
local ALLOWED_BODY_STYLES = { STANDARD = true, SLIM = true, BROAD = true }
local ALLOWED_COLOR_PRESETS = { AZURE = true, CRIMSON = true, AMBER = true, JADE = true, VIOLET = true, MONOCHROME = true }

local function isFiniteNumber(value)
	return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function ProfileSchema.CreateDefault()
	return {
		schemaVersion = ProfileSchema.CURRENT_VERSION,
		identity = {
			characterName = "New Explorer",
			appearance = { bodyStyle = "STANDARD", colorPreset = "AZURE" },
		},
		progression = {
			level = 1, experience = 0, factionId = "UNAFFILIATED", rankId = "RECRUIT",
			reputationByFaction = {},
		},
		economy = { credits = 0 },
		inventory = {},
		ownedShips = {},
		settings = { musicEnabled = true },
	}
end

function ProfileSchema.Validate(profile)
	if typeof(profile) ~= "table" or profile.schemaVersion ~= ProfileSchema.CURRENT_VERSION then
		return false, "Unsupported profile schema version"
	end

	local identity = profile.identity
	if typeof(identity) ~= "table" or typeof(identity.characterName) ~= "string"
		or #identity.characterName < 3 or #identity.characterName > 20 then
		return false, "Invalid identity"
	end
	local appearance = identity.appearance
	if typeof(appearance) ~= "table"
		or not ALLOWED_BODY_STYLES[appearance.bodyStyle]
		or not ALLOWED_COLOR_PRESETS[appearance.colorPreset] then
		return false, "Invalid character appearance"
	end
	if identity.selectedFactionId ~= nil and typeof(identity.selectedFactionId) ~= "string" then
		return false, "Invalid selected faction"
	end

	local progression = profile.progression
	if typeof(progression) ~= "table"
		or not isFiniteNumber(progression.level) or progression.level % 1 ~= 0
		or progression.level < 1 or progression.level > MAX_LEVEL
		or not isFiniteNumber(progression.experience) or progression.experience < 0
		or progression.experience > MAX_EXPERIENCE
		or typeof(progression.factionId) ~= "string" or typeof(progression.rankId) ~= "string"
		or (progression.careerId ~= nil and typeof(progression.careerId) ~= "string")
		or typeof(progression.reputationByFaction) ~= "table" then
		return false, "Invalid progression"
	end

	local economy = profile.economy
	if typeof(economy) ~= "table" or not isFiniteNumber(economy.credits)
		or economy.credits < 0 or economy.credits > MAX_CREDITS then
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

	while version < ProfileSchema.CURRENT_VERSION do
		if version == 0 then
			profile.identity = profile.identity or { characterName = "New Explorer" }
			profile.progression = profile.progression or {
				level = 1, experience = 0, factionId = "UNAFFILIATED", rankId = "RECRUIT",
			}
			profile.economy = profile.economy or { credits = 0 }
			profile.inventory = profile.inventory or {}
			profile.ownedShips = profile.ownedShips or {}
			profile.settings = profile.settings or { musicEnabled = true }
			version = 1
			profile.schemaVersion = version
		elseif version == 1 then
			profile.identity = profile.identity or {}
			profile.progression = profile.progression or {}
			if profile.progression.factionId and profile.progression.factionId ~= "UNAFFILIATED"
				and profile.identity.selectedFactionId == nil then
				profile.identity.selectedFactionId = profile.progression.factionId
			end
			profile.progression.reputationByFaction = profile.progression.reputationByFaction or {}
			version = 2
			profile.schemaVersion = version
		elseif version == 2 then
			profile.identity = profile.identity or {}
			profile.identity.appearance = profile.identity.appearance or {
				bodyStyle = "STANDARD", colorPreset = "AZURE",
			}
			version = 3
			profile.schemaVersion = version
		else
			return nil, "No migration path for schema version " .. tostring(version)
		end
	end
	return profile
end

return ProfileSchema

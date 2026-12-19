-- Original Galactic MMO
-- Manual Studio test runner. Keep in ServerStorage and move into ServerScriptService only
-- in a private development test session. This does not contact or mutate DataStores.

local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local ProfileSchema = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("ProfileSchema"))
local services = ServerScriptService:WaitForChild("Services")
local ProfileSnapshot = require(services:WaitForChild("ProfileSnapshot"))
local SessionLease = require(services:WaitForChild("SessionLease"))

local passed = 0
local failed = 0

local function check(name, callback)
	local ok, result = pcall(callback)
	if ok and result == true then
		passed += 1
		print("[OGMM TEST PASS] " .. name)
	else
		failed += 1
		warn("[OGMM TEST FAIL] " .. name .. " :: " .. tostring(result))
	end
end

local function expectRejected(name, value)
	check(name, function()
		local snapshot, err = ProfileSnapshot.Create(value, HttpService)
		return snapshot == nil and err ~= nil
	end)
end


check("unexpired session lease blocks acquisition", function()
	local lease = SessionLease.Create("server-a", "job-a", "session-a", 100, 180)
	return SessionLease.CanAcquire(lease, 200) == false
end)

check("expired session lease can be acquired", function()
	local lease = SessionLease.Create("server-a", "job-a", "session-a", 100, 180)
	return SessionLease.CanAcquire(lease, 280) == true
end)

check("malformed session lease fails closed", function()
	return SessionLease.CanAcquire({ token = "server-a" }, 100) == false
end)


check("non-finite lease expiry fails closed", function()
	return SessionLease.CanAcquire({ leaseExpiresAt = math.huge }, 100) == false
		and not SessionLease.IsOwned({ token = "server-a", leaseExpiresAt = math.huge }, "server-a", 100)
end)

check("only matching unexpired token owns lease", function()
	local lease = SessionLease.Create("server-a", "job-a", "session-a", 100, 180)
	return SessionLease.IsOwned(lease, "server-a", 200)
		and not SessionLease.IsOwned(lease, "server-b", 200)
		and not SessionLease.IsOwned(lease, "server-a", 280)
end)

check("lease renewal extends expiry without mutating original", function()
	local lease = SessionLease.Create("server-a", "job-a", "session-a", 100, 180)
	local renewed = SessionLease.Renew(lease, "server-a", 120, 180)
	return renewed ~= nil and renewed.leaseExpiresAt == 300 and lease.leaseExpiresAt == 280
end)

check("default profile passes schema validation", function()
	local valid = ProfileSchema.Validate(ProfileSchema.CreateDefault())
	return valid == true
end)

check("snapshot is a deep copy", function()
	local source = { identity = { appearance = { bodyStyle = "STANDARD" } } }
	local copy = ProfileSnapshot.Create(source, HttpService)
	if not copy then return false end
	copy.identity.appearance.bodyStyle = "BROAD"
	return source.identity.appearance.bodyStyle == "STANDARD"
end)

check("valid snapshot encodes as JSON", function()
	local copy = ProfileSnapshot.Create(ProfileSchema.CreateDefault(), HttpService)
	return copy ~= nil
end)

expectRejected("cyclic table is rejected", (function()
	local value = {}
	value.self = value
	return value
end)())

expectRejected("Instance values are rejected", { unexpected = Instance.new("Folder") })
expectRejected("NaN values are rejected", { credits = 0 / 0 })

check("large primitive collections are bounded", function()
	local values = {}
	for index = 1, 20001 do
		values[index] = index
	end
	local snapshot, err = ProfileSnapshot.Create({ values = values }, HttpService)
	return snapshot == nil and err == "MAX_NODE_COUNT_EXCEEDED"
end)

check("unknown faction is rejected", function()
	local profile = ProfileSchema.CreateDefault()
	profile.progression.factionId = "UNKNOWN_FACTION"
	local valid = ProfileSchema.Validate(profile)
	return valid == false
end)

check("unknown career is rejected", function()
	local profile = ProfileSchema.CreateDefault()
	profile.progression.careerId = "UNKNOWN_CAREER"
	local valid = ProfileSchema.Validate(profile)
	return valid == false
end)

check("oversized inventory is rejected", function()
	local profile = ProfileSchema.CreateDefault()
	for index = 1, 501 do
		profile.inventory[index] = "TEST_ITEM"
	end
	local valid = ProfileSchema.Validate(profile)
	return valid == false
end)

check("unsupported future schema is rejected", function()
	local profile = ProfileSchema.CreateDefault()
	profile.schemaVersion = ProfileSchema.CURRENT_VERSION + 1
	local migrated = ProfileSchema.Migrate(profile)
	return migrated == nil
end)


check("malformed schema version is rejected", function()
	local profile = ProfileSchema.CreateDefault()
	profile.schemaVersion = "three"
	local migrated = ProfileSchema.Migrate(profile)
	return migrated == nil
end)

print(("[OGMM TEST SUMMARY] passed=%d failed=%d"):format(passed, failed))

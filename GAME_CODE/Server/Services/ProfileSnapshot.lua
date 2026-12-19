-- Original Galactic MMO
-- Bounded deep-copy utility for DataStore-safe profile snapshots.

local ProfileSnapshot = {}

local MAX_DEPTH = 20
local MAX_NODES = 20000
local MAX_STRING_LENGTH = 4096
local MAX_ENCODED_BYTES = 3_500_000

local function copyValue(value, state, depth)
	local valueType = typeof(value)
	if valueType == "nil" or valueType == "boolean" then
		return value
	elseif valueType == "number" then
		if value ~= value or value == math.huge or value == -math.huge then
			return nil, "NON_FINITE_NUMBER"
		end
		return value
	elseif valueType == "string" then
		if #value > MAX_STRING_LENGTH then
			return nil, "STRING_TOO_LONG"
		end
		state.bytes += #value
		return value
	elseif valueType ~= "table" then
		return nil, "UNSUPPORTED_VALUE_TYPE_" .. valueType
	end

	if depth > MAX_DEPTH then
		return nil, "MAX_DEPTH_EXCEEDED"
	end
	if getmetatable(value) ~= nil then
		return nil, "METATABLE_NOT_ALLOWED"
	end
	if state.visiting[value] then
		return nil, "CYCLIC_TABLE"
	end

	state.nodes += 1
	if state.nodes > MAX_NODES then
		return nil, "MAX_NODE_COUNT_EXCEEDED"
	end

	state.visiting[value] = true
	local result = {}
	for key, child in pairs(value) do
		local keyType = typeof(key)
		if keyType == "string" then
			if #key > 128 then
				state.visiting[value] = nil
				return nil, "TABLE_KEY_TOO_LONG"
			end
			state.bytes += #key
		elseif keyType == "number" then
			if key ~= key or key % 1 ~= 0 or key < 1 or key > MAX_NODES then
				state.visiting[value] = nil
				return nil, "INVALID_NUMERIC_TABLE_KEY"
			end
		else
			state.visiting[value] = nil
			return nil, "UNSUPPORTED_TABLE_KEY_TYPE"
		end

		local copied, copyError = copyValue(child, state, depth + 1)
		if copyError then
			state.visiting[value] = nil
			return nil, copyError
		end
		result[key] = copied
	end
	state.visiting[value] = nil
	return result
end

function ProfileSnapshot.Create(value, httpService)
	local state = { nodes = 0, bytes = 0, visiting = {} }
	local snapshot, copyError = copyValue(value, state, 0)
	if copyError then
		return nil, copyError
	end

	local encodeOk, encoded = pcall(function()
		return httpService:JSONEncode(snapshot)
	end)
	if not encodeOk then
		return nil, "JSON_ENCODING_FAILED: " .. tostring(encoded)
	end
	if #encoded > MAX_ENCODED_BYTES then
		return nil, "PROFILE_PAYLOAD_TOO_LARGE"
	end
	return snapshot
end

return ProfileSnapshot

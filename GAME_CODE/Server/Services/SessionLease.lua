-- Original Galactic MMO
-- Pure lease rules shared by persistence code and the Studio safety tests.

local SessionLease = {}

local function isFiniteNumber(value)
	return typeof(value) == "number" and value == value and value > -math.huge and value < math.huge
end

function SessionLease.Create(token, serverJobId, serverSessionId, now, durationSeconds)
	return {
		token = token,
		serverJobId = serverJobId,
		serverSessionId = serverSessionId,
		leaseExpiresAt = now + durationSeconds,
	}
end

function SessionLease.CanAcquire(existingSession, now)
	if existingSession == nil then
		return true
	end
	if typeof(existingSession) ~= "table" or not isFiniteNumber(existingSession.leaseExpiresAt) then
		return false
	end
	return existingSession.leaseExpiresAt <= now
end

function SessionLease.IsOwned(session, token, now)
	return typeof(session) == "table"
		and typeof(token) == "string"
		and session.token == token
		and isFiniteNumber(session.leaseExpiresAt)
		and session.leaseExpiresAt > now
end

function SessionLease.Renew(session, token, now, durationSeconds)
	if not SessionLease.IsOwned(session, token, now) then
		return nil, "SESSION_OWNERSHIP_MISMATCH"
	end
	local renewed = table.clone(session)
	renewed.leaseExpiresAt = now + durationSeconds
	return renewed
end

return SessionLease

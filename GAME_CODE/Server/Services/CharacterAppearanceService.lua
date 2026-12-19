-- Original Galactic MMO
-- Applies saved appearance on the server so all clients see the same character state.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local PlayerDataService = require(ServerScriptService:WaitForChild("Services"):WaitForChild("PlayerDataService"))
local AppearanceCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AppearanceCatalog"))

local CharacterAppearanceService = {}
local PROFILE_WAIT_SECONDS = 20
local SCALE_ATTRIBUTE_PREFIX = "OGMM_Base_"

local SCALE_CONFIG = {
	{ valueName = "BodyWidthScale", attribute = SCALE_ATTRIBUTE_PREFIX .. "Width", multiplier = "width" },
	{ valueName = "BodyDepthScale", attribute = SCALE_ATTRIBUTE_PREFIX .. "Depth", multiplier = "depth" },
	{ valueName = "BodyHeightScale", attribute = SCALE_ATTRIBUTE_PREFIX .. "Height", multiplier = "height" },
}

local function getProfileWhenReady(player, character)
	local deadline = os.clock() + PROFILE_WAIT_SECONDS
	while os.clock() < deadline do
		if player.Parent ~= Players or player.Character ~= character then
			return nil
		end
		local profile = PlayerDataService.GetProfile(player)
		if profile then
			return profile
		end
		task.wait(0.1)
	end
	return nil
end

local function applyBodyColor(character, color)
	local bodyColors = character:FindFirstChildOfClass("BodyColors")
	if not bodyColors then
		bodyColors = Instance.new("BodyColors")
		bodyColors.Name = "Body Colors"
		bodyColors.Parent = character
	end

	local brickColor = BrickColor.new(color)
	-- Preserve head color, face, hair, clothing, and accessories.
	bodyColors.TorsoColor = brickColor
	bodyColors.LeftArmColor = brickColor
	bodyColors.RightArmColor = brickColor
	bodyColors.LeftLegColor = brickColor
	bodyColors.RightLegColor = brickColor
end

local function applyR15Scale(humanoid, resolved)
	if humanoid.RigType ~= Enum.HumanoidRigType.R15 then
		return
	end

	for _, config in ipairs(SCALE_CONFIG) do
		local scaleValue = humanoid:FindFirstChild(config.valueName)
		if scaleValue and scaleValue:IsA("NumberValue") then
			local baseScale = humanoid:GetAttribute(config.attribute)
			if typeof(baseScale) ~= "number" then
				baseScale = scaleValue.Value
				humanoid:SetAttribute(config.attribute, baseScale)
			end
			local multiplier = resolved[config.multiplier]
			scaleValue.Value = math.clamp(baseScale * multiplier, 0.7, 1.25)
		end
	end
end

function CharacterAppearanceService.ApplyToCharacter(player, character)
	if typeof(player) ~= "Instance" or not player:IsA("Player")
		or typeof(character) ~= "Instance" or not character:IsA("Model") then
		return false, "INVALID_PLAYER_OR_CHARACTER"
	end
	if player.Parent ~= Players or player.Character ~= character then
		return false, "CHARACTER_NOT_CURRENT"
	end

	local profile = PlayerDataService.GetProfile(player) or getProfileWhenReady(player, character)
	if not profile or player.Character ~= character then
		return false, "PROFILE_NOT_READY"
	end

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if not humanoid then
		humanoid = character:WaitForChild("Humanoid", 8)
	end
	if not humanoid or not humanoid:IsA("Humanoid") then
		return false, "HUMANOID_NOT_FOUND"
	end

	local appearance = profile.identity and profile.identity.appearance or nil
	local resolved = AppearanceCatalog.Resolve(
		appearance and appearance.bodyStyle or nil,
		appearance and appearance.colorPreset or nil
	)
	applyBodyColor(character, resolved.color)
	applyR15Scale(humanoid, resolved)
	character:SetAttribute("OGMM_AppearanceApplied", true)
	return true
end

local function queueApply(player, character)
	task.spawn(function()
		local profile = getProfileWhenReady(player, character)
		if profile and player.Character == character then
			CharacterAppearanceService.ApplyToCharacter(player, character)
		end
	end)
end

local function connectPlayer(player)
	player.CharacterAdded:Connect(function(character)
		queueApply(player, character)
	end)

	player.CharacterAppearanceLoaded:Connect(function(character)
		-- Reapply after Roblox finishes loading the avatar so default avatar colors
		-- cannot overwrite the saved faction-neutral appearance preset.
		task.defer(CharacterAppearanceService.ApplyToCharacter, player, character)
	end)

	if player.Character then
		queueApply(player, player.Character)
	end
end

Players.PlayerAdded:Connect(connectPlayer)
for _, player in ipairs(Players:GetPlayers()) do
	connectPlayer(player)
end

return CharacterAppearanceService

-- Original Galactic MMO
-- Shared, original character appearance presets.

local AppearanceCatalog = {}

AppearanceCatalog.DEFAULT_BODY_STYLE = "STANDARD"
AppearanceCatalog.DEFAULT_COLOR_PRESET = "AZURE"

AppearanceCatalog.BodyStyles = {
	STANDARD = { id = "STANDARD", displayName = "Standard", width = 1, depth = 1, height = 1 },
	SLIM = { id = "SLIM", displayName = "Slim", width = 0.88, depth = 0.92, height = 1.02 },
	BROAD = { id = "BROAD", displayName = "Broad", width = 1.12, depth = 1.08, height = 0.98 },
}

AppearanceCatalog.ColorPresets = {
	AZURE = { id = "AZURE", displayName = "Azure", color = Color3.fromRGB(74, 153, 214) },
	CRIMSON = { id = "CRIMSON", displayName = "Crimson", color = Color3.fromRGB(190, 65, 75) },
	AMBER = { id = "AMBER", displayName = "Amber", color = Color3.fromRGB(218, 162, 67) },
	JADE = { id = "JADE", displayName = "Jade", color = Color3.fromRGB(68, 166, 132) },
	VIOLET = { id = "VIOLET", displayName = "Violet", color = Color3.fromRGB(143, 105, 194) },
	MONOCHROME = { id = "MONOCHROME", displayName = "Monochrome", color = Color3.fromRGB(174, 183, 194) },
}

local MIN_SCALE = 0.7
local MAX_SCALE = 1.25

function AppearanceCatalog.Resolve(bodyStyleId, colorPresetId)
	local bodyStyle = AppearanceCatalog.BodyStyles[bodyStyleId]
		or AppearanceCatalog.BodyStyles[AppearanceCatalog.DEFAULT_BODY_STYLE]
	local colorPreset = AppearanceCatalog.ColorPresets[colorPresetId]
		or AppearanceCatalog.ColorPresets[AppearanceCatalog.DEFAULT_COLOR_PRESET]

	return {
		bodyStyleId = bodyStyle.id,
		colorPresetId = colorPreset.id,
		width = math.clamp(bodyStyle.width, MIN_SCALE, MAX_SCALE),
		depth = math.clamp(bodyStyle.depth, MIN_SCALE, MAX_SCALE),
		height = math.clamp(bodyStyle.height, MIN_SCALE, MAX_SCALE),
		color = colorPreset.color,
	}
end

return AppearanceCatalog

-- ORIGINAL GALACTIC MMO — STARTER HUB WORLD GENERATOR
-- Run once from Roblox Studio's Command Bar in the separate development place.
-- This is a Studio edit-time builder, not a runtime game script.
-- It only replaces a previous folder carrying the OGMM_Generated attribute.

local Workspace = game:GetService("Workspace")
local Lighting = game:GetService("Lighting")

local OLD_NAME = "OGMM_StarterHub"
local previous = Workspace:FindFirstChild(OLD_NAME)
if previous then
	if previous:GetAttribute("OGMM_Generated") ~= true then
		error("A Workspace object named " .. OLD_NAME .. " exists but is not marked as generated. Rename it before running this builder.")
	end
	previous:Destroy()
end

local root = Instance.new("Folder")
root.Name = OLD_NAME
root:SetAttribute("OGMM_Generated", true)
root.Parent = Workspace

local function part(name, size, position, material, color, parent, shape)
	local p = Instance.new("Part")
	p.Name = name
	p.Size = size
	p.Position = position
	p.Anchored = true
	p.Material = material or Enum.Material.Metal
	p.Color = color or Color3.fromRGB(70, 82, 94)
	p.TopSurface = Enum.SurfaceType.Smooth
	p.BottomSurface = Enum.SurfaceType.Smooth
	if shape then p.Shape = shape end
	p.Parent = parent or root
	return p
end

local function neon(name, size, position, color, parent)
	local p = part(name, size, position, Enum.Material.Neon, color, parent)
	p.CanCollide = false
	return p
end

local function label(adornee, text, face, width, height)
	local gui = Instance.new("SurfaceGui")
	gui.Name = "WorldLabel"
	gui.Face = face or Enum.NormalId.Front
	gui.CanvasSize = Vector2.new(width or 600, height or 180)
	gui.LightInfluence = 0
	gui.Parent = adornee
	local t = Instance.new("TextLabel")
	t.Size = UDim2.fromScale(1, 1)
	t.BackgroundColor3 = Color3.fromRGB(12, 22, 31)
	t.BackgroundTransparency = 0.12
	t.BorderSizePixel = 0
	t.Text = text
	t.TextColor3 = Color3.fromRGB(155, 230, 255)
	t.Font = Enum.Font.GothamBold
	t.TextScaled = true
	t.Parent = gui
	return gui
end

local function building(name, center, footprint, height, accent)
	local model = Instance.new("Model")
	model.Name = name
	model.Parent = root
	local x, z = center.X, center.Z
	part("Foundation", Vector3.new(footprint.X, 2, footprint.Z), Vector3.new(x, 1, z), Enum.Material.Concrete, Color3.fromRGB(44, 55, 65), model)
	part("MainStructure", Vector3.new(footprint.X - 4, height, footprint.Z - 4), Vector3.new(x, height / 2 + 2, z), Enum.Material.Metal, Color3.fromRGB(76, 91, 104), model)
	part("Roof", Vector3.new(footprint.X + 2, 2, footprint.Z + 2), Vector3.new(x, height + 3, z), Enum.Material.DiamondPlate, Color3.fromRGB(34, 45, 55), model)
	neon("AccentBand", Vector3.new(footprint.X - 2, 0.5, 0.7), Vector3.new(x, height * 0.65, z - footprint.Z / 2 + 1), accent, model)
	local sign = part("BuildingSign", Vector3.new(footprint.X * 0.65, 5, 0.6), Vector3.new(x, height * 0.72, z - footprint.Z / 2 - 0.5), Enum.Material.Metal, Color3.fromRGB(13, 25, 36), model)
	label(sign, name:upper(), Enum.NormalId.Front)
	return model
end

-- Environment and landing terrain
part("HubGround", Vector3.new(520, 8, 520), Vector3.new(0, -5, 0), Enum.Material.Asphalt, Color3.fromRGB(38, 47, 56))
part("CentralPlaza", Vector3.new(150, 1, 120), Vector3.new(0, 0, 0), Enum.Material.Concrete, Color3.fromRGB(105, 113, 119))
part("PlazaInset", Vector3.new(90, 0.25, 72), Vector3.new(0, 0.65, 0), Enum.Material.Slate, Color3.fromRGB(54, 69, 82))

-- Geometric plaza markings
for i = -3, 3 do
	neon("PlazaGuide_" .. i, Vector3.new(1, 0.18, 70), Vector3.new(i * 13, 0.82, 0), Color3.fromRGB(35, 178, 210))
end
for _, x in ipairs({-70, 70}) do
	part("PlazaBoundary", Vector3.new(2, 1, 120), Vector3.new(x, 1, 0), Enum.Material.Metal, Color3.fromRGB(35, 48, 60))
end

-- Main civic / operations structures
building("Wayfarer Operations Hall", Vector3.new(0, 0, -112), Vector3.new(100, 58, 70), 28, Color3.fromRGB(35, 190, 220))
building("Trade and Fabrication Exchange", Vector3.new(-142, 0, -30), Vector3.new(74, 48, 64), 22, Color3.fromRGB(225, 166, 75))
building("Flight Services Terminal", Vector3.new(142, 0, -30), Vector3.new(74, 48, 64), 22, Color3.fromRGB(90, 210, 160))
building("Habitation Block", Vector3.new(-142, 0, 112), Vector3.new(76, 48, 64), 24, Color3.fromRGB(160, 135, 225))
building("Exploration Guild", Vector3.new(142, 0, 112), Vector3.new(76, 48, 64), 24, Color3.fromRGB(225, 120, 100))

-- Arrival plaza and spawn
local spawn = Instance.new("SpawnLocation")
spawn.Name = "NewArrivalSpawn"
spawn.Size = Vector3.new(12, 1, 12)
spawn.Position = Vector3.new(0, 1.2, 38)
spawn.Anchored = true
spawn.Neutral = true
spawn.Material = Enum.Material.Neon
spawn.Color = Color3.fromRGB(40, 175, 210)
spawn.Parent = root
label(spawn, "ARRIVAL", Enum.NormalId.Top, 400, 120)

-- Flight apron with two starter landing pads
part("FlightApron", Vector3.new(180, 1, 100), Vector3.new(0, 0, 190), Enum.Material.Concrete, Color3.fromRGB(67, 76, 83))
for index, x in ipairs({-48, 48}) do
	local pad = part("StarterLandingPad_" .. index, Vector3.new(62, 1, 62), Vector3.new(x, 0.8, 190), Enum.Material.Metal, Color3.fromRGB(31, 43, 54))
	neon("PadRing_" .. index, Vector3.new(58, 0.2, 2), Vector3.new(x, 1.45, 160), Color3.fromRGB(40, 190, 220))
	neon("PadCenter_" .. index, Vector3.new(2, 0.2, 42), Vector3.new(x, 1.45, 190), Color3.fromRGB(40, 190, 220))
	local padLabel = part("PadLabel_" .. index, Vector3.new(22, 1, 8), Vector3.new(x, 1.6, 220), Enum.Material.Metal, Color3.fromRGB(12, 23, 32))
	label(padLabel, "CRAFT PAD 0" .. index, Enum.NormalId.Top, 400, 150)
end

-- Mission terminal kiosk
local kiosk = Instance.new("Model")
kiosk.Name = "MissionTerminal"
kiosk.Parent = root
part("KioskBase", Vector3.new(12, 2, 8), Vector3.new(0, 2, -28), Enum.Material.Metal, Color3.fromRGB(27, 42, 54), kiosk)
local screen = part("KioskScreen", Vector3.new(10, 7, 0.8), Vector3.new(0, 6, -32), Enum.Material.Glass, Color3.fromRGB(18, 58, 75), kiosk)
screen.Transparency = 0.15
label(screen, "CONTRACT NETWORK\nMISSIONS INITIALIZING", Enum.NormalId.Front, 700, 420)
local prompt = Instance.new("ProximityPrompt")
prompt.ActionText = "Access"
prompt.ObjectText = "Contract Network"
prompt.KeyboardKeyCode = Enum.KeyCode.E
prompt.HoldDuration = 0.3
prompt.MaxActivationDistance = 12
prompt.Parent = screen

-- NPC placeholder stations (distinct silhouettes, no copied characters/assets)
local function npcStation(name, position, role, accent)
	local m = Instance.new("Model")
	m.Name = name
	m.Parent = root
	part("Stand", Vector3.new(8, 1, 8), position + Vector3.new(0, 0.5, 0), Enum.Material.Metal, Color3.fromRGB(35, 48, 60), m)
	part("Body", Vector3.new(3, 5, 2), position + Vector3.new(0, 4, 0), Enum.Material.SmoothPlastic, Color3.fromRGB(63, 82, 94), m)
	part("Head", Vector3.new(2.2, 2.2, 2.2), position + Vector3.new(0, 7.6, 0), Enum.Material.SmoothPlastic, Color3.fromRGB(133, 153, 161), m)
	neon("RoleMarker", Vector3.new(3.5, 0.35, 0.35), position + Vector3.new(0, 5.2, -1.2), accent, m)
	local plaque = part("RolePlaque", Vector3.new(10, 3, 0.6), position + Vector3.new(0, 10, -2), Enum.Material.Metal, Color3.fromRGB(13, 25, 36), m)
	label(plaque, role, Enum.NormalId.Front, 500, 150)
	local p = Instance.new("ProximityPrompt")
	p.ActionText = "Speak"
	p.ObjectText = role
	p.MaxActivationDistance = 10
	p.Parent = plaque
	return m
end

npcStation("QuartermasterStation", Vector3.new(-44, 0, -4), "QUARTERMASTER", Color3.fromRGB(225, 166, 75))
npcStation("FlightCoordinatorStation", Vector3.new(44, 0, -4), "FLIGHT COORDINATOR", Color3.fromRGB(90, 210, 160))
npcStation("ExplorationGuideStation", Vector3.new(42, 0, 72), "EXPLORATION GUIDE", Color3.fromRGB(225, 120, 100))

-- Perimeter lighting pylons
for x = -210, 210, 70 do
	for z = -210, 210, 70 do
		if math.abs(x) == 210 or math.abs(z) == 210 then
			local pole = part("BeaconPylon", Vector3.new(2, 18, 2), Vector3.new(x, 9, z), Enum.Material.Metal, Color3.fromRGB(31, 44, 57))
			neon("Beacon", Vector3.new(3, 1, 3), Vector3.new(x, 18.5, z), Color3.fromRGB(55, 190, 220))
			local light = Instance.new("PointLight")
			light.Color = Color3.fromRGB(75, 190, 225)
			light.Brightness = 1.5
			light.Range = 24
			light.Parent = pole
		end
	end
end

-- Simple navigation paths
part("NorthWalkway", Vector3.new(18, 0.5, 100), Vector3.new(0, 0.7, -72), Enum.Material.Concrete, Color3.fromRGB(77, 91, 101))
part("SouthWalkway", Vector3.new(18, 0.5, 100), Vector3.new(0, 0.7, 72), Enum.Material.Concrete, Color3.fromRGB(77, 91, 101))
part("EastWalkway", Vector3.new(100, 0.5, 18), Vector3.new(72, 0.7, 0), Enum.Material.Concrete, Color3.fromRGB(77, 91, 101))
part("WestWalkway", Vector3.new(100, 0.5, 18), Vector3.new(-72, 0.7, 0), Enum.Material.Concrete, Color3.fromRGB(77, 91, 101))

Lighting.ClockTime = 14
Lighting.Brightness = 2.2
Lighting.EnvironmentDiffuseScale = 0.45
Lighting.EnvironmentSpecularScale = 0.35
Lighting.Ambient = Color3.fromRGB(105, 116, 128)
Lighting.OutdoorAmbient = Color3.fromRGB(130, 145, 158)

local atmosphere = Lighting:FindFirstChild("OGMM_Atmosphere") or Instance.new("Atmosphere")
atmosphere.Name = "OGMM_Atmosphere"
atmosphere.Density = 0.22
atmosphere.Offset = 0.1
atmosphere.Color = Color3.fromRGB(190, 213, 225)
atmosphere.Decay = Color3.fromRGB(105, 130, 150)
atmosphere.Glare = 0.12
atmosphere.Haze = 1.1
atmosphere.Parent = Lighting

print("[OGMM] Starter hub generated. Review the Workspace/OGMM_StarterHub model, then save the place.")

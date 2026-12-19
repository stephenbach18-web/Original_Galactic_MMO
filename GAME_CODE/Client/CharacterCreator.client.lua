-- Original Galactic MMO
-- Runtime-built character creator UI. All choices are revalidated by the server.

local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local CharacterPreview = require(script.Parent:WaitForChild("CharacterPreview"))

local player = Players.LocalPlayer
local request = ReplicatedStorage:WaitForChild("Remotes"):WaitForChild("CharacterCreatorRequest")

local COLORS = {
	AZURE = Color3.fromRGB(54, 143, 220),
	CRIMSON = Color3.fromRGB(190, 58, 70),
	AMBER = Color3.fromRGB(218, 158, 55),
	JADE = Color3.fromRGB(58, 160, 125),
	VIOLET = Color3.fromRGB(133, 91, 190),
	MONOCHROME = Color3.fromRGB(170, 178, 188),
}

local selectedFaction = nil
local selectedCareer = nil
local selectedBody = "STANDARD"
local selectedColor = "AZURE"
local factionButtons = {}
local careerButtons = {}
local bodyButtons = {}
local colorButtons = {}

local gui = Instance.new("ScreenGui")
gui.Name = "OGMMCharacterCreator"
gui.ResetOnSpawn = false
gui.IgnoreGuiInset = true
gui.Parent = player:WaitForChild("PlayerGui")

local background = Instance.new("Frame")
background.Size = UDim2.fromScale(1, 1)
background.BackgroundColor3 = Color3.fromRGB(8, 14, 24)
background.Parent = gui

local panel = Instance.new("Frame")
panel.AnchorPoint = Vector2.new(0.5, 0.5)
panel.Position = UDim2.fromScale(0.5, 0.5)
panel.Size = UDim2.fromScale(0.82, 0.84)
panel.BackgroundColor3 = Color3.fromRGB(17, 28, 43)
panel.Parent = background
Instance.new("UICorner", panel).CornerRadius = UDim.new(0, 14)

local title = Instance.new("TextLabel")
title.Size = UDim2.new(1, -40, 0, 46)
title.Position = UDim2.fromOffset(20, 12)
title.BackgroundTransparency = 1
title.Text = "CREATE YOUR EXPLORER"
title.Font = Enum.Font.GothamBold
title.TextSize = 25
title.TextColor3 = Color3.fromRGB(235, 242, 250)
title.TextXAlignment = Enum.TextXAlignment.Left
title.Parent = panel

local subtitle = Instance.new("TextLabel")
subtitle.Size = UDim2.new(1, -40, 0, 28)
subtitle.Position = UDim2.fromOffset(20, 55)
subtitle.BackgroundTransparency = 1
subtitle.Text = "Choose your identity, allegiance, and first career."
subtitle.Font = Enum.Font.Gotham
subtitle.TextSize = 14
subtitle.TextColor3 = Color3.fromRGB(155, 174, 194)
subtitle.TextXAlignment = Enum.TextXAlignment.Left
subtitle.Parent = panel

local content = Instance.new("ScrollingFrame")
content.Position = UDim2.fromOffset(20, 94)
content.Size = UDim2.new(1, -40, 1, -164)
content.BackgroundTransparency = 1
content.BorderSizePixel = 0
content.ScrollBarThickness = 6
content.CanvasSize = UDim2.new(0, 0, 0, 850)
content.Parent = panel

local function label(text, y, height)
	local item = Instance.new("TextLabel")
	item.Position = UDim2.fromOffset(0, y)
	item.Size = UDim2.new(1, -8, 0, height or 25)
	item.BackgroundTransparency = 1
	item.Text = text
	item.Font = Enum.Font.GothamBold
	item.TextSize = 16
	item.TextColor3 = Color3.fromRGB(220, 230, 241)
	item.TextXAlignment = Enum.TextXAlignment.Left
	item.Parent = content
	return item
end

local function button(parent, text, position, size)
	local item = Instance.new("TextButton")
	item.Position = position
	item.Size = size
	item.BackgroundColor3 = Color3.fromRGB(32, 49, 69)
	item.Text = text
	item.TextWrapped = true
	item.Font = Enum.Font.GothamSemibold
	item.TextSize = 13
	item.TextColor3 = Color3.fromRGB(225, 234, 244)
	item.AutoButtonColor = true
	item.Parent = parent
	Instance.new("UICorner", item).CornerRadius = UDim.new(0, 8)
	return item
end

label("CHARACTER NAME", 0)
local nameBox = Instance.new("TextBox")
nameBox.Position = UDim2.fromOffset(0, 29)
nameBox.Size = UDim2.new(1, -8, 0, 38)
nameBox.BackgroundColor3 = Color3.fromRGB(27, 42, 60)
nameBox.PlaceholderText = "Enter a name (3–20 characters)"
nameBox.Text = ""
nameBox.ClearTextOnFocus = false
nameBox.Font = Enum.Font.Gotham
nameBox.TextSize = 14
nameBox.TextColor3 = Color3.fromRGB(245, 248, 252)
nameBox.Parent = content
Instance.new("UICorner", nameBox).CornerRadius = UDim.new(0, 7)

label("CHOOSE A FACTION", 82)
local factionFrame = Instance.new("Frame")
factionFrame.Position = UDim2.fromOffset(0, 111)
factionFrame.Size = UDim2.new(1, -8, 0, 126)
factionFrame.BackgroundTransparency = 1
factionFrame.Parent = content
local factionGrid = Instance.new("UIGridLayout")
factionGrid.CellSize = UDim2.new(1/3, -8, 0, 116)
factionGrid.CellPadding = UDim2.fromOffset(8, 8)
factionGrid.Parent = factionFrame

label("CHOOSE A CAREER", 245)
local careerFrame = Instance.new("Frame")
careerFrame.Position = UDim2.fromOffset(0, 274)
careerFrame.Size = UDim2.new(1, -8, 0, 132)
careerFrame.BackgroundTransparency = 1
careerFrame.Parent = content
local careerGrid = Instance.new("UIGridLayout")
careerGrid.CellSize = UDim2.new(1/3, -8, 0, 58)
careerGrid.CellPadding = UDim2.fromOffset(8, 8)
careerGrid.Parent = careerFrame

label("BODY FRAME", 420)
local bodyFrame = Instance.new("Frame")
bodyFrame.Position = UDim2.fromOffset(0, 449)
bodyFrame.Size = UDim2.new(1, -8, 0, 42)
bodyFrame.BackgroundTransparency = 1
bodyFrame.Parent = content
local bodyGrid = Instance.new("UIGridLayout")
bodyGrid.CellSize = UDim2.new(1/3, -8, 1, 0)
bodyGrid.CellPadding = UDim2.fromOffset(8, 0)
bodyGrid.Parent = bodyFrame

label("COLOR PRESET", 505)
local colorFrame = Instance.new("Frame")
colorFrame.Position = UDim2.fromOffset(0, 534)
colorFrame.Size = UDim2.new(1, -8, 0, 42)
colorFrame.BackgroundTransparency = 1
colorFrame.Parent = content
local colorGrid = Instance.new("UIGridLayout")
colorGrid.CellSize = UDim2.new(1/6, -8, 1, 0)
colorGrid.CellPadding = UDim2.fromOffset(8, 0)
colorGrid.Parent = colorFrame

local preview = CharacterPreview.Create(content, UDim2.fromOffset(0, 590), UDim2.fromOffset(170, 205))

local function refreshSelection(buttonMap, selectedId)
	for id, item in pairs(buttonMap) do
		if buttonMap == colorButtons and id ~= selectedId then
			item.BackgroundColor3 = COLORS[id] or Color3.fromRGB(90, 90, 90)
		else
			item.BackgroundColor3 = id == selectedId and Color3.fromRGB(43, 111, 145) or Color3.fromRGB(32, 49, 69)
		end
	end
end

local status = Instance.new("TextLabel")
status.Position = UDim2.new(0, 20, 1, -58)
status.Size = UDim2.new(1, -210, 0, 36)
status.BackgroundTransparency = 1
status.Text = "Loading character options..."
status.Font = Enum.Font.Gotham
status.TextSize = 13
status.TextColor3 = Color3.fromRGB(235, 190, 110)
status.TextXAlignment = Enum.TextXAlignment.Left
status.Parent = panel

local createButton = button(panel, "CREATE CHARACTER", UDim2.new(1, -190, 1, -62), UDim2.fromOffset(170, 42))
createButton.BackgroundColor3 = Color3.fromRGB(34, 119, 111)

local function invoke(action, payload)
	local ok, result = pcall(function()
		return request:InvokeServer(action, payload)
	end)
	if not ok then
		return { ok = false, error = "The server did not respond. Please try again." }
	end
	return result
end

local data = invoke("Get")
if not data or not data.ok then
	status.Text = data and data.error or "Could not load character options."
	createButton.Active = false
	createButton.AutoButtonColor = false
	return
end

if data.created then
	status.Text = "Character already created: " .. tostring(data.profile.characterName)
	createButton.Text = "CHARACTER READY"
	createButton.Active = false
	createButton.AutoButtonColor = false
	return
end

for id, faction in pairs(data.factions) do
	local item = button(factionFrame, faction.displayName .. "\n" .. faction.description,
		UDim2.new(), UDim2.new())
	item.Parent = factionFrame
	factionButtons[id] = item
	item.MouseButton1Click:Connect(function()
		selectedFaction = id
		refreshSelection(factionButtons, selectedFaction)
	end)
end

for id, career in pairs(data.careers) do
	local item = button(careerFrame, career.displayName, UDim2.new(), UDim2.new())
	item.Parent = careerFrame
	careerButtons[id] = item
	item.MouseButton1Click:Connect(function()
		selectedCareer = id
		refreshSelection(careerButtons, selectedCareer)
	end)
end

for _, bodyId in ipairs(data.appearanceOptions.bodyStyles) do
	local item = button(bodyFrame, bodyId, UDim2.new(), UDim2.new())
	bodyButtons[bodyId] = item
	item.MouseButton1Click:Connect(function()
		selectedBody = bodyId
		refreshSelection(bodyButtons, selectedBody)
		preview:SetAppearance(selectedBody, selectedColor)
	end)
end
for _, colorId in ipairs(data.appearanceOptions.colorPresets) do
	local item = button(colorFrame, colorId, UDim2.new(), UDim2.new())
	item.BackgroundColor3 = COLORS[colorId] or Color3.fromRGB(90, 90, 90)
	colorButtons[colorId] = item
	item.MouseButton1Click:Connect(function()
		selectedColor = colorId
		refreshSelection(colorButtons, selectedColor)
		preview:SetAppearance(selectedBody, selectedColor)
	end)
end
refreshSelection(bodyButtons, selectedBody)
refreshSelection(colorButtons, selectedColor)

createButton.MouseButton1Click:Connect(function()
	createButton.Active = false
	status.Text = "Verifying your character..."
	local result = invoke("Create", {
		characterName = nameBox.Text,
		factionId = selectedFaction,
		careerId = selectedCareer,
		appearance = { bodyStyle = selectedBody, colorPreset = selectedColor },
	})
	if result and result.ok then
		status.Text = result.message or "Character created."
		createButton.Text = "CHARACTER READY"
	else
		status.Text = result and result.error or "Character creation failed."
		createButton.Active = true
	end
end)

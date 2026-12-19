-- Original Galactic MMO
-- Lightweight local mannequin preview. This is a visual guide, not a clone of the live avatar.

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local AppearanceCatalog = require(ReplicatedStorage:WaitForChild("Shared"):WaitForChild("AppearanceCatalog"))

local CharacterPreview = {}

local function makePart(parent, name, size, position, color)
	local part = Instance.new("Part")
	part.Name = name
	part.Anchored = true
	part.CanCollide = false
	part.CastShadow = false
	part.Material = Enum.Material.SmoothPlastic
	part.Size = size
	part.Position = position
	part.Color = color
	part.Parent = parent
	return part
end

function CharacterPreview.Create(parent, position, size)
	local frame = Instance.new("Frame")
	frame.Name = "CharacterPreview"
	frame.Position = position or UDim2.fromOffset(0, 590)
	frame.Size = size or UDim2.fromOffset(170, 205)
	frame.BackgroundColor3 = Color3.fromRGB(21, 34, 49)
	frame.BorderSizePixel = 0
	frame.Parent = parent
	Instance.new("UICorner", frame).CornerRadius = UDim.new(0, 10)

	local heading = Instance.new("TextLabel")
	heading.Name = "Heading"
	heading.Position = UDim2.fromOffset(8, 5)
	heading.Size = UDim2.new(1, -16, 0, 20)
	heading.BackgroundTransparency = 1
	heading.Text = "LIVE PREVIEW"
	heading.Font = Enum.Font.GothamBold
	heading.TextSize = 11
	heading.TextColor3 = Color3.fromRGB(180, 199, 218)
	heading.Parent = frame

	local viewport = Instance.new("ViewportFrame")
	viewport.Name = "Viewport"
	viewport.Position = UDim2.fromOffset(6, 28)
	viewport.Size = UDim2.new(1, -12, 1, -34)
	viewport.BackgroundColor3 = Color3.fromRGB(10, 18, 29)
	viewport.BorderSizePixel = 0
	viewport.Ambient = Color3.fromRGB(190, 200, 215)
	viewport.LightColor = Color3.fromRGB(255, 245, 230)
	viewport.LightDirection = Vector3.new(-1, -1, -1)
	viewport.Parent = frame
	Instance.new("UICorner", viewport).CornerRadius = UDim.new(0, 8)

	local world = Instance.new("WorldModel")
	world.Parent = viewport

	local camera = Instance.new("Camera")
	camera.FieldOfView = 35
	camera.CFrame = CFrame.lookAt(Vector3.new(0, 2.45, 8.5), Vector3.new(0, 2.35, 0))
	camera.Parent = viewport
	viewport.CurrentCamera = camera

	local model = Instance.new("Model")
	model.Name = "PreviewMannequin"
	model.Parent = world

	local neutralHead = Color3.fromRGB(205, 194, 177)
	local neutralJoint = Color3.fromRGB(38, 49, 63)
	local parts = {
		head = makePart(model, "Head", Vector3.new(1.05, 1.05, 1.05), Vector3.new(0, 4.2, 0), neutralHead),
		torso = makePart(model, "Torso", Vector3.new(1.8, 2.2, 0.9), Vector3.new(0, 2.55, 0), Color3.fromRGB(74, 153, 214)),
		leftArm = makePart(model, "LeftArm", Vector3.new(0.62, 2.05, 0.62), Vector3.new(-1.25, 2.55, 0), Color3.fromRGB(74, 153, 214)),
		rightArm = makePart(model, "RightArm", Vector3.new(0.62, 2.05, 0.62), Vector3.new(1.25, 2.55, 0), Color3.fromRGB(74, 153, 214)),
		leftLeg = makePart(model, "LeftLeg", Vector3.new(0.72, 2.0, 0.72), Vector3.new(-0.43, 0.95, 0), neutralJoint),
		rightLeg = makePart(model, "RightLeg", Vector3.new(0.72, 2.0, 0.72), Vector3.new(0.43, 0.95, 0), neutralJoint),
	}

	local preview = {}
	function preview:SetAppearance(bodyStyleId, colorPresetId)
		local resolved = AppearanceCatalog.Resolve(bodyStyleId, colorPresetId)
		local width, depth, height = resolved.width, resolved.depth, resolved.height
		parts.torso.Size = Vector3.new(1.8 * width, 2.2 * height, 0.9 * depth)
		parts.torso.Position = Vector3.new(0, 2.55 * height, 0)
		for _, armName in ipairs({ "leftArm", "rightArm" }) do
			parts[armName].Size = Vector3.new(0.62 * width, 2.05 * height, 0.62 * depth)
		end
		parts.leftArm.Position = Vector3.new(-1.25 * width, 2.55 * height, 0)
		parts.rightArm.Position = Vector3.new(1.25 * width, 2.55 * height, 0)
		for _, legName in ipairs({ "leftLeg", "rightLeg" }) do
			parts[legName].Size = Vector3.new(0.72 * width, 2.0 * height, 0.72 * depth)
		end
		parts.leftLeg.Position = Vector3.new(-0.43 * width, 0.95 * height, 0)
		parts.rightLeg.Position = Vector3.new(0.43 * width, 0.95 * height, 0)
		parts.torso.Color = resolved.color
		parts.leftArm.Color = resolved.color
		parts.rightArm.Color = resolved.color
		parts.leftLeg.Color = resolved.color
		parts.rightLeg.Color = resolved.color
	end

	function preview:Destroy()
		frame:Destroy()
	end

	preview:SetAppearance(AppearanceCatalog.DEFAULT_BODY_STYLE, AppearanceCatalog.DEFAULT_COLOR_PRESET)
	return preview
end

return CharacterPreview
